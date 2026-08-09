--[[
	NEXA Aim Assist

	This client module deliberately only selects a target and rotates the local
	camera.  It never fires remotes, edits weapon state, or bypasses server-side
	damage validation.  Auto shoot is limited to Tool:Activate(), so an equipped
	tool still owns its normal activation and the server remains authoritative.

	For games with an ally system beyond Roblox Teams, pass Options.IsAlly:
		function(LocalPlayer, OtherPlayer, OtherCharacter) return boolean end
	The callback is additive: same-team players and explicit NexaAlly attributes
	are always excluded as well.
]]

local AimAssist = {}

local ACQUISITION_INTERVAL = 1 / 30
local LOCK_RADIUS_PADDING = 1.18
local AUTO_SHOOT_INTERVAL = 0.13
local AIM_ZOOM_FOV = 50
local NextRenderBindingId = 0

local function numberSetting(Settings, Name, Default, Minimum, Maximum)
	local Value = tonumber(Settings[Name])

	if Value == nil then
		Value = Default
	end

	if Minimum ~= nil and Maximum ~= nil then
		Value = math.clamp(Value, Minimum, Maximum)
	end

	return Value
end

local function boolSetting(Settings, Name)
	return Settings[Name] == true
end

function AimAssist.start(Context, Settings, Options)
	assert(type(Context) == "table", "AimAssist.start requires a runtime context.")
	assert(type(Settings) == "table", "AimAssist.start requires a settings table.")

	Options = type(Options) == "table" and Options or {}

	local Players = Context.Players
	local RunService = Context.RunService
	local LocalPlayer = Context.LocalPlayer
	local IsAllyCallback = type(Options.IsAlly) == "function" and Options.IsAlly or nil
	local OnTargetChanged = type(Options.OnTargetChanged) == "function" and Options.OnTargetChanged or nil
	local Alive = true
	local RenderConnection = nil
	local RenderBindingName = nil
	local RenderStepBound = false
	local AcquisitionAccumulator = 0
	local LockedTarget = nil
	local LockedPlayer = nil
	local LastShotAt = 0
	local ZoomCamera = nil
	local OriginalFieldOfView = nil
	local AimJitter = Vector2.new(0, 0)
	local JitterTarget = nil
	local NextJitterAt = 0
	local Randomizer = Random.new()

	local function getCamera()
		return workspace.CurrentCamera
	end

	local function getLocalRoot()
		local Character = LocalPlayer and LocalPlayer.Character
		if not Character then
			return nil, nil
		end

		return Character, Character:FindFirstChild("HumanoidRootPart")
	end

	local function isExplicitAlly(Player, Character)
		if not Player or Player == LocalPlayer then
			return true
		end

		-- Same-team players are never candidates, even if a caller provides an
		-- additional game-specific ally callback.
		if LocalPlayer.Team and Player.Team and LocalPlayer.Team == Player.Team then
			return true
		end

		-- Own-game hook: mark a Player or Character with NexaAlly=true for
		-- non-Team allies (squads, parties, factions, etc.).
		if Player:GetAttribute("NexaAlly") == true
			or Character and Character:GetAttribute("NexaAlly") == true then
			return true
		end

		if IsAllyCallback then
			local Success, IsAlly = pcall(IsAllyCallback, LocalPlayer, Player, Character)
			if Success and IsAlly == true then
				return true
			end
		end

		return false
	end

	local function getTargetPart(Character)
		local PreferHead = Settings.AimTargetPart == "Head"

		if PreferHead then
			local Head = Character:FindFirstChild("Head")
			if Head and Head:IsA("BasePart") then
				return Head
			end
		end

		for _, Name in ipairs({ "UpperTorso", "Torso", "HumanoidRootPart", "Head" }) do
			local Part = Character:FindFirstChild(Name)
			if Part and Part:IsA("BasePart") then
				return Part
			end
		end

		return nil
	end

	local function isLineOfSightClear(Camera, LocalCharacter, Character, Part)
		-- This flag only changes client-side target selection.  It cannot make a
		-- server weapon damage through geometry; every weapon remote must validate
		-- line of sight and hits server-side.
		if boolSetting(Settings, "AimThroughWalls") then
			return true
		end

		local Direction = Part.Position - Camera.CFrame.Position
		if Direction.Magnitude <= 0.001 then
			return true
		end

		local RaycastParameters = RaycastParams.new()
		RaycastParameters.FilterType = Enum.RaycastFilterType.Exclude
		RaycastParameters.FilterDescendantsInstances = { LocalCharacter }
		RaycastParameters.IgnoreWater = true

		local Result = workspace:Raycast(Camera.CFrame.Position, Direction, RaycastParameters)
		return Result == nil or Result.Instance:IsDescendantOf(Character)
	end

	local function buildCandidate(Player, Camera, LocalCharacter, LocalRoot)
		if not Player or Player == LocalPlayer then
			return nil
		end

		local Character = Player.Character
		if not Character or isExplicitAlly(Player, Character) then
			return nil
		end

		local Humanoid = Character:FindFirstChildOfClass("Humanoid")
		local Root = Character:FindFirstChild("HumanoidRootPart")
		local Part = getTargetPart(Character)

		if not Humanoid or Humanoid.Health <= 0 or not Root or not Part then
			return nil
		end

		local Distance = (Root.Position - LocalRoot.Position).Magnitude
		if Distance > numberSetting(Settings, "AimMaxDistance", 1500, 25, 5000) then
			return nil
		end

		local Point, OnScreen = Camera:WorldToViewportPoint(Part.Position)
		if Point.Z <= 0 then
			return nil
		end

		local Viewport = Camera.ViewportSize
		local ScreenCenter = Viewport * 0.5
		local ScreenPosition = Vector2.new(Point.X, Point.Y)
		local ScreenDistance = (ScreenPosition - ScreenCenter).Magnitude
		local Visible = isLineOfSightClear(Camera, LocalCharacter, Character, Part)

		if not Visible then
			return nil
		end

		return {
			Player = Player,
			Character = Character,
			Part = Part,
			Distance = Distance,
			ScreenDistance = ScreenDistance,
			OnScreen = OnScreen,
		}
	end

	local function getAimMode()
		return Settings.AimMode == "Snap" and "Snap" or "Radius"
	end

	local function candidateFitsMode(Candidate, IsCurrentLock)
		if not Candidate then
			return false
		end

		if getAimMode() == "Snap" then
			-- Snap considers every living enemy in the forward camera hemisphere.
			return true
		end

		if not Candidate.OnScreen then
			return false
		end

		local Radius = numberSetting(Settings, "AimRadius", 180, 25, 700)
		if IsCurrentLock then
			Radius *= LOCK_RADIUS_PADDING
		end

		return Candidate.ScreenDistance <= Radius
	end

	local function setLockedTarget(Candidate)
		local NextPlayer = Candidate and Candidate.Player or nil
		if LockedPlayer == NextPlayer then
			LockedTarget = Candidate
			return
		end

		LockedTarget = Candidate
		LockedPlayer = NextPlayer
		JitterTarget = nil

		if Alive and OnTargetChanged then
			pcall(OnTargetChanged, NextPlayer, Candidate)
		end
	end

	local function chooseTarget(Camera, LocalCharacter, LocalRoot)
		local Current = LockedPlayer and buildCandidate(LockedPlayer, Camera, LocalCharacter, LocalRoot) or nil
		if candidateFitsMode(Current, true) then
			setLockedTarget(Current)
			return Current
		end

		local Best = nil
		for _, Player in ipairs(Players:GetPlayers()) do
			local Candidate = buildCandidate(Player, Camera, LocalCharacter, LocalRoot)
			if candidateFitsMode(Candidate, false)
				and (not Best
					or Candidate.ScreenDistance < Best.ScreenDistance
					or Candidate.ScreenDistance == Best.ScreenDistance and Candidate.Distance < Best.Distance) then
				Best = Candidate
			end
		end

		setLockedTarget(Best)
		return Best
	end

	local function restoreZoom()
		if ZoomCamera and OriginalFieldOfView then
			ZoomCamera.FieldOfView = OriginalFieldOfView
		end

		ZoomCamera = nil
		OriginalFieldOfView = nil
	end

	local function updateZoom(Camera, HasTarget)
		if not HasTarget or not boolSetting(Settings, "AimZoom") then
			restoreZoom()
			return
		end

		if ZoomCamera ~= Camera then
			restoreZoom()
			ZoomCamera = Camera
			OriginalFieldOfView = Camera.FieldOfView
		end

		Camera.FieldOfView = math.min(OriginalFieldOfView or Camera.FieldOfView, AIM_ZOOM_FOV)
	end

	local function getAimPoint(Camera, Candidate)
		local Accuracy = numberSetting(Settings, "AimAccuracy", 100, 0, 100)
		if Accuracy >= 100 then
			return Candidate.Part.Position
		end

		local Now = os.clock()
		if JitterTarget ~= Candidate.Player or Now >= NextJitterAt then
			JitterTarget = Candidate.Player
			NextJitterAt = Now + 0.18
			AimJitter = Vector2.new(Randomizer:NextNumber(-1, 1), Randomizer:NextNumber(-1, 1))
			if AimJitter.Magnitude > 1 then
				AimJitter = AimJitter.Unit
			end
		end

		local Inaccuracy = 1 - Accuracy / 100
		local Spread = 2.4 * Inaccuracy
		return Candidate.Part.Position
			+ Camera.CFrame.RightVector * AimJitter.X * Spread
			+ Camera.CFrame.UpVector * AimJitter.Y * Spread
	end

	local function applyAim(Camera, Candidate, DeltaTime)
		if not Candidate or not Candidate.Part or not Candidate.Part.Parent then
			return
		end

		local TargetCFrame = CFrame.lookAt(Camera.CFrame.Position, getAimPoint(Camera, Candidate))
		if getAimMode() == "Snap" then
			Camera.CFrame = TargetCFrame
			return
		end

		local Speed = numberSetting(Settings, "AimSpeed", 12, 1, 30)
		local Alpha = 1 - math.exp(-Speed * math.min(DeltaTime, 0.1))
		Camera.CFrame = Camera.CFrame:Lerp(TargetCFrame, Alpha)
	end

	local function tryAutoShoot(Candidate)
		if not Candidate or not boolSetting(Settings, "AimAutoShoot") then
			return
		end

		local Now = os.clock()
		if Now - LastShotAt < AUTO_SHOOT_INTERVAL then
			return
		end

		local Character = LocalPlayer.Character
		local Tool = Character and Character:FindFirstChildOfClass("Tool")
		if not Tool or Tool.Enabled == false then
			return
		end

		LastShotAt = Now
		-- Deliberately no VirtualInputManager, mouse_event, executor API, or
		-- RemoteEvent invocation.  The equipped Tool owns the action contract.
		pcall(function()
			Tool:Activate()
		end)
	end

	local function clearTarget()
		setLockedTarget(nil)
	end

	local function onRenderStep(DeltaTime)
		if not Alive then
			return
		end

		local Camera = getCamera()
		if not Camera or not boolSetting(Settings, "AimEnabled") then
			clearTarget()
			restoreZoom()
			return
		end

		local LocalCharacter, LocalRoot = getLocalRoot()
		if not LocalCharacter or not LocalRoot then
			clearTarget()
			updateZoom(Camera, false)
			return
		end

		AcquisitionAccumulator += DeltaTime
		if AcquisitionAccumulator >= ACQUISITION_INTERVAL then
			AcquisitionAccumulator = 0
			LockedTarget = chooseTarget(Camera, LocalCharacter, LocalRoot)
		end

		if not LockedTarget then
			updateZoom(Camera, false)
			return
		end

		updateZoom(Camera, true)
		applyAim(Camera, LockedTarget, DeltaTime)
		tryAutoShoot(LockedTarget)
	end

	-- Run after Roblox's default camera step so the aim result is not immediately
	-- overwritten by CameraModule.  A RenderStepped connection remains as a safe
	-- compatibility fallback for stripped test runtimes.
	NextRenderBindingId += 1
	RenderBindingName = "NexaWolfAimAssist_" .. tostring(NextRenderBindingId)
	if type(RunService.BindToRenderStep) == "function" then
		local Bound = pcall(function()
			RunService:BindToRenderStep(RenderBindingName, Enum.RenderPriority.Camera.Value + 1, onRenderStep)
		end)
		RenderStepBound = Bound
	end

	if not RenderStepBound then
		RenderConnection = RunService.RenderStepped:Connect(onRenderStep)
	end

	local function destroy()
		if not Alive then
			return
		end

		Alive = false
		if RenderConnection then
			RenderConnection:Disconnect()
			RenderConnection = nil
		end
		if RenderStepBound and RenderBindingName and type(RunService.UnbindFromRenderStep) == "function" then
			pcall(function()
				RunService:UnbindFromRenderStep(RenderBindingName)
			end)
			RenderStepBound = false
		end

		clearTarget()
		restoreZoom()
	end

	return {
		Destroy = destroy,
		ClearLock = clearTarget,
		GetTarget = function()
			return LockedPlayer, LockedTarget
		end,
		IsEnabled = function()
			return Alive and boolSetting(Settings, "AimEnabled")
		end,
	}
end

return AimAssist
