--[[
	NEXA Aim Assist

	This client module deliberately only selects a target and rotates the local
	camera.  It never fires remotes, edits weapon state, or bypasses server-side
	damage validation.  Auto shoot uses the equipped Tool lifecycle or an
	explicit own-game weapon adapter, so the server remains authoritative.

	For games with an ally system beyond Roblox Teams, pass Options.IsAlly:
		function(LocalPlayer, OtherPlayer, OtherCharacter) return boolean end
	The callback is additive: same-team players and explicit NexaAlly attributes
	are always excluded as well.
]]

local AimAssist = {}

local ACQUISITION_INTERVAL = 1 / 45
local LOCK_RADIUS_PADDING = 1.08
local LOCK_SWITCH_PIXELS = 12
local LOCK_MIN_HOLD_SECONDS = 0.08
local AUTO_SHOOT_INTERVAL = 0.13
local AIM_ZOOM_FOV = 50
local MANUAL_MOUSE_DEADZONE = 2
local DEFAULT_MANUAL_RELEASE_SECONDS = 0.18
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

local function vectorMagnitude(Value)
	local ValueType = typeof(Value)
	if ValueType == "Vector2" or ValueType == "Vector3" then
		return Value.Magnitude
	end

	return 0
end

local function getAttributeNumber(Instance, Name)
	if not Instance or type(Name) ~= "string" then
		return nil
	end

	local Success, Value = pcall(function()
		return Instance:GetAttribute(Name)
	end)

	if Success then
		return tonumber(Value)
	end

	return nil
end

local function getAttributeValue(Instance, Name)
	if not Instance or type(Name) ~= "string" then
		return nil
	end

	local Success, Value = pcall(function()
		return Instance:GetAttribute(Name)
	end)

	if Success then
		return Value
	end

	return nil
end

local function normalizeFireMode(Value)
	if type(Value) ~= "string" then
		return nil
	end

	local Normalized = string.lower(Value):gsub("[%s_%-]", "")
	if Normalized == "hold" or Normalized == "automatic" or Normalized == "auto" or Normalized == "continuous" then
		return "Hold"
	end
	if Normalized == "tap" or Normalized == "semi" or Normalized == "semiauto" or Normalized == "single" or Normalized == "sniper" then
		return "Tap"
	end
	if Normalized == "adaptive" or Normalized == "default" or Normalized == "autodetect" then
		return "Adaptive"
	end

	return nil
end

function AimAssist.start(Context, Settings, Options)
	assert(type(Context) == "table", "AimAssist.start requires a runtime context.")
	assert(type(Settings) == "table", "AimAssist.start requires a settings table.")

	Options = type(Options) == "table" and Options or {}

	local Players = Context.Players
	local RunService = Context.RunService
	local UserInputService = Context.UserInputService
	local LocalPlayer = Context.LocalPlayer
	local IsAllyCallback = type(Options.IsAlly) == "function" and Options.IsAlly or nil
	local OnTargetChanged = type(Options.OnTargetChanged) == "function" and Options.OnTargetChanged or nil
	-- Own-game extension points. TryFire receives an intent with Action set to
	-- "Begin" or "Pulse" and must return truthy only when it accepted that
	-- action. StopFire, when supplied, receives the matching "End" intent.
	-- CanUsePenetration only allows an already-equipped Tool to be activated;
	-- it never performs a remote call or bypasses server hit/line-of-sight
	-- validation.
	local TryFire = type(Options.TryFire) == "function" and Options.TryFire or nil
	local StopFire = type(Options.StopFire) == "function" and Options.StopFire or nil
	local GetFireMode = type(Options.GetFireMode) == "function" and Options.GetFireMode or nil
	local TryFireLifecycle = Options.TryFireLifecycle == true
	local CanUsePenetration = type(Options.CanUsePenetration) == "function" and Options.CanUsePenetration or nil
	local HudRoot = Options.HudRoot
	local Alive = true
	local RenderConnection = nil
	local RenderBindingName = nil
	local RenderStepBound = false
	local InputChangedConnection = nil
	local AcquisitionAccumulator = 0
	local LockedTarget = nil
	local LockedPlayer = nil
	local LockedAt = 0
	local ManualReleaseUntil = 0
	local LastShotAt = 0
	local FireTool = nil
	local FireTargetPlayer = nil
	local FireMode = nil
	local FireUsesAdapter = false
	local FireAdapterHandlesEnd = false
	local FireIsHeld = false
	local LastFireIntent = nil
	local ZoomCamera = nil
	local OriginalFieldOfView = nil
	local AimJitter = Vector2.new(0, 0)
	local AimJitterGoal = Vector2.new(0, 0)
	local JitterTarget = nil
	local NextJitterAt = 0
	local Randomizer = Random.new()
	local RadiusIndicator = nil
	local RadiusStroke = nil
	local RadiusCenter = nil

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

	local function hasLineOfSight(Camera, LocalCharacter, Character, Part)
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
		local ViewportMinimum = math.min(Viewport.X, Viewport.Y)

		-- Filter by the active screen-space cone before issuing a world raycast.
		-- This keeps acquisition responsive in games with many players.
		if not OnScreen then
			return nil
		end
		local IsCurrentLock = Player == LockedPlayer
		local Radius
		if Settings.AimMode == "Snap" then
			Radius = numberSetting(Settings, "AimSnapRadius", math.clamp(ViewportMinimum * 0.28, 130, 240), 100, 2500)
		else
			Radius = numberSetting(Settings, "AimRadius", 180, 25, 700)
		end
		if IsCurrentLock then
			Radius *= LOCK_RADIUS_PADDING
		end
		if ScreenDistance > Radius then
			return nil
		end

		local HasLineOfSight = hasLineOfSight(Camera, LocalCharacter, Character, Part)
		-- "Through walls" only keeps this client-side candidate eligible.  It
		-- never changes the weapon, damage or server hit validation contract.
		if not HasLineOfSight and not boolSetting(Settings, "AimThroughWalls") then
			return nil
		end

		return {
			Player = Player,
			Character = Character,
			Part = Part,
			Distance = Distance,
			ScreenDistance = ScreenDistance,
			OnScreen = OnScreen,
			ViewportMinimum = ViewportMinimum,
			HasLineOfSight = HasLineOfSight,
			RequiresPenetration = not HasLineOfSight,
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
			-- Snap remains immediate, but never grabs an arbitrary target from the
			-- forward hemisphere.  It is bounded to a generous on-screen cone.
		local DefaultRadius = math.clamp((Candidate.ViewportMinimum or 720) * 0.28, 130, 240)
			local SnapRadius = numberSetting(Settings, "AimSnapRadius", DefaultRadius, 100, 2500)
			if IsCurrentLock then
				SnapRadius *= LOCK_RADIUS_PADDING
			end
			return Candidate.OnScreen and Candidate.ScreenDistance <= SnapRadius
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

	local stopAutoFire

	local function setLockedTarget(Candidate)
		local NextPlayer = Candidate and Candidate.Player or nil
		if LockedPlayer == NextPlayer then
			LockedTarget = Candidate
			return
		end

		if stopAutoFire then
			stopAutoFire("target-changed")
		end

		LockedTarget = Candidate
		LockedPlayer = NextPlayer
		LockedAt = NextPlayer and os.clock() or 0
		JitterTarget = nil
		AimJitter = Vector2.new(0, 0)
		AimJitterGoal = Vector2.new(0, 0)

		if Alive and OnTargetChanged then
			pcall(OnTargetChanged, NextPlayer, Candidate)
		end
	end

	local function candidateScore(Candidate)
		if not Candidate then
			return math.huge
		end

		-- Reticle proximity is the decision. World distance is only a tiny
		-- tie-breaker, so a closer player cannot steal a well-centered lock.
		return Candidate.ScreenDistance * 100 + math.min(Candidate.Distance, 5000) * 0.01
	end

	local function chooseTarget(Camera, LocalCharacter, LocalRoot)
		local Current = LockedPlayer and buildCandidate(LockedPlayer, Camera, LocalCharacter, LocalRoot) or nil
		local Best = nil
		for _, Player in ipairs(Players:GetPlayers()) do
			local Candidate = buildCandidate(Player, Camera, LocalCharacter, LocalRoot)
			if Candidate
				and Candidate.Player ~= LockedPlayer
				and candidateFitsMode(Candidate, false)
				and (not Best
					or candidateScore(Candidate) < candidateScore(Best)) then
				Best = Candidate
			end
		end

		if candidateFitsMode(Current, true) then
			-- Retain a valid lock unless a challenger is meaningfully better.  This
			-- hysteresis stops target hopping while players cross the reticle.
			if not Best
				or os.clock() - LockedAt < LOCK_MIN_HOLD_SECONDS
			or Current.HasLineOfSight and not Best.HasLineOfSight
			or Best.ScreenDistance + LOCK_SWITCH_PIXELS >= Current.ScreenDistance then
				setLockedTarget(Current)
				return Current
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

	local function getAimPoint(Camera, Candidate, DeltaTime)
		local Accuracy = numberSetting(Settings, "AimAccuracy", 100, 0, 100)
		if Accuracy >= 100 then
			AimJitter = Vector2.new(0, 0)
			AimJitterGoal = Vector2.new(0, 0)
			return Candidate.Part.Position
		end

		local Now = os.clock()
		if JitterTarget ~= Candidate.Player or Now >= NextJitterAt then
			JitterTarget = Candidate.Player
			NextJitterAt = Now + 0.42
			AimJitterGoal = Vector2.new(Randomizer:NextNumber(-1, 1), Randomizer:NextNumber(-1, 1))
			if AimJitterGoal.Magnitude > 1 then
				AimJitterGoal = AimJitterGoal.Unit
			end
		end

		-- A continuously blended inaccuracy is much less jittery than choosing a
		-- completely new aim offset every few frames.
		local JitterAlpha = 1 - math.exp(-8 * math.min(DeltaTime, 0.1))
		AimJitter = AimJitter:Lerp(AimJitterGoal, JitterAlpha)

		local Inaccuracy = 1 - Accuracy / 100
		local Spread = 1.8 * Inaccuracy
		return Candidate.Part.Position
			+ Camera.CFrame.RightVector * AimJitter.X * Spread
			+ Camera.CFrame.UpVector * AimJitter.Y * Spread
	end

	local function applyAim(Camera, Candidate, DeltaTime)
		if not Candidate or not Candidate.Part or not Candidate.Part.Parent then
			return
		end

		local AimPoint = getAimPoint(Camera, Candidate, DeltaTime)
		local TargetCFrame = CFrame.lookAt(Camera.CFrame.Position, AimPoint)
		if getAimMode() == "Snap" then
			Camera.CFrame = TargetCFrame
			return AimPoint
		end

		local Speed = numberSetting(Settings, "AimSpeed", 16, 1, 40)
		local Alpha = 1 - math.exp(-Speed * math.min(DeltaTime, 0.05))
		Alpha = math.min(Alpha, 0.55)
		Camera.CFrame = Camera.CFrame:Lerp(TargetCFrame, Alpha)
		return AimPoint
	end

	local function getEquippedTool()
		local Character = LocalPlayer and LocalPlayer.Character
		local Tool = Character and Character:FindFirstChildOfClass("Tool")
		return Tool and Tool.Parent == Character and Tool or nil
	end

	local function isAimAligned(Camera, AimPoint)
		if not AimPoint then
			return false
		end

		local Point, OnScreen = Camera:WorldToViewportPoint(AimPoint)
		if not OnScreen or Point.Z <= 0 then
			return false
		end

		local Center = Camera.ViewportSize * 0.5
		local PixelDistance = (Vector2.new(Point.X, Point.Y) - Center).Magnitude
		local Tolerance = numberSetting(Settings, "AimFireTolerance", 14, 4, 64)
		return PixelDistance <= Tolerance
	end

	local function getAutoShootInterval(Tool)
		local Configured = tonumber(Settings.AimAutoShootInterval)
		if Configured == nil then
			Configured = getAttributeNumber(Tool, "NexaAutoShootInterval")
		end

		return math.clamp(Configured or AUTO_SHOOT_INTERVAL, 0.05, 1)
	end

	local function makeFireIntent(Candidate, Camera, AimPoint, Tool)
		return {
			LocalPlayer = LocalPlayer,
			Tool = Tool,
			TargetPlayer = Candidate.Player,
			TargetCharacter = Candidate.Character,
			TargetPart = Candidate.Part,
			TargetPosition = AimPoint,
			Camera = Camera,
			HasLineOfSight = Candidate.HasLineOfSight,
			RequiresPenetration = Candidate.RequiresPenetration,
			RequestedPenetration = Candidate.RequiresPenetration,
		}
	end

	local function getFireStyle(Tool, Intent)
		local Requested = normalizeFireMode(Settings.AimFireStyle)
		if Requested and Requested ~= "Adaptive" then
			return Requested
		end

		if GetFireMode then
			local Success, Value = pcall(GetFireMode, Intent)
			local Mode = Success and normalizeFireMode(Value) or nil
			if Mode and Mode ~= "Adaptive" then
				return Mode
			end
		end

		local ToolMode = normalizeFireMode(getAttributeValue(Tool, "NexaFireMode"))
		if ToolMode and ToolMode ~= "Adaptive" then
			return ToolMode
		end

		if getAttributeValue(Tool, "NexaAutomatic") == true then
			return "Hold"
		end

		-- Tapping is the conservative generic fallback.  Set the Tool attribute
		-- NexaFireMode="Hold" or choose Hold M1 in the UI for automatic weapons.
		return "Tap"
	end

	local function invokeTryFire(Intent, Action)
		if not TryFire then
			return false
		end

		Intent.Action = Action
		local Success, Accepted = pcall(TryFire, Intent)
		return Success and Accepted and true or false
	end

	stopAutoFire = function(Reason)
		if not FireTool then
			return
		end

		local Intent = LastFireIntent or {
			LocalPlayer = LocalPlayer,
			Tool = FireTool,
			TargetPlayer = FireTargetPlayer,
		}
		Intent.Action = "End"
		Intent.Reason = Reason or "stopped"
		Intent.FireMode = FireMode

		if FireUsesAdapter then
			if StopFire then
				pcall(StopFire, Intent)
			elseif FireAdapterHandlesEnd then
				pcall(TryFire, Intent)
			end
		elseif FireIsHeld then
			pcall(function()
				FireTool:Deactivate()
			end)
		end

		FireTool = nil
		FireTargetPlayer = nil
		FireMode = nil
		FireUsesAdapter = false
		FireAdapterHandlesEnd = false
		FireIsHeld = false
		LastFireIntent = nil
	end

	local function beginHeldFire(Tool, Intent, Now)
		if FireIsHeld and FireTool == Tool and FireTargetPlayer == Intent.TargetPlayer and FireMode == "Hold" then
			return
		end

		stopAutoFire("restart")
		Intent.FireMode = "Hold"
		local AcceptedByAdapter = invokeTryFire(Intent, "Begin")
		local Accepted = AcceptedByAdapter

		if not Accepted then
			-- No executor input or RemoteEvent call: Roblox's Tool lifecycle is
			-- the safe fallback for games using standard automatic Tools.
			Accepted = pcall(function()
				Tool:Activate()
			end)
		end

		if Accepted then
			FireTool = Tool
			FireTargetPlayer = Intent.TargetPlayer
			FireMode = "Hold"
			FireUsesAdapter = AcceptedByAdapter
			FireAdapterHandlesEnd = FireUsesAdapter and (StopFire ~= nil or TryFireLifecycle)
			FireIsHeld = true
			LastFireIntent = Intent
			LastShotAt = Now
		end
	end

	local function fireTap(Tool, Intent, Now)
		if Now - LastShotAt < getAutoShootInterval(Tool) then
			return
		end

		Intent.FireMode = "Tap"
		local Accepted = invokeTryFire(Intent, "Pulse")
		if not Accepted then
			Accepted = pcall(function()
				Tool:Activate()
			end)
			if Accepted then
				-- Semi-auto Tools observe an actual press/release pair.  The deferred
				-- release keeps the activation valid for the current frame.
				task.defer(function()
					if Tool.Parent and not FireIsHeld then
						pcall(function()
							Tool:Deactivate()
						end)
					end
				end)
			end
		end

		if Accepted then
			LastShotAt = Now
		end
	end

	local function tryAutoShoot(Candidate, Camera, AimPoint)
		if not Candidate or not boolSetting(Settings, "AimAutoShoot") or not isAimAligned(Camera, AimPoint) then
			stopAutoFire("not-aligned")
			return
		end

		local Tool = getEquippedTool()
		if not Tool then
			stopAutoFire("no-tool")
			return
		end

		local EnabledOk, IsEnabled = pcall(function()
			return Tool.Enabled
		end)
		if EnabledOk and IsEnabled == false then
			stopAutoFire("tool-disabled")
			return
		end

		local Intent = makeFireIntent(Candidate, Camera, AimPoint, Tool)
		if Candidate.RequiresPenetration then
			-- The game may mark an equipped weapon as penetration-capable.  This
			-- only enables the local request; its server must still decide material,
			-- thickness, damage and line-of-sight rules for every shot.
			local Allowed = getAttributeValue(Tool, "NexaCanPenetrate") == true
			if CanUsePenetration then
				local Success, Result = pcall(CanUsePenetration, Intent)
				Allowed = Allowed or Success and Result == true
			end
			if not Allowed then
				stopAutoFire("penetration-denied")
				return
			end
		end

		local Now = os.clock()
		if getFireStyle(Tool, Intent) == "Hold" then
			beginHeldFire(Tool, Intent, Now)
			return
		end

		if FireIsHeld then
			stopAutoFire("tap-mode")
		end
		fireTap(Tool, Intent, Now)
	end

	local function clearTarget()
		if LockedPlayer then
			setLockedTarget(nil)
		else
			stopAutoFire("lock-cleared")
		end
	end

	local function getManualReleaseSeconds()
		return numberSetting(Settings, "AimManualReleaseSeconds", DEFAULT_MANUAL_RELEASE_SECONDS, 0.05, 2)
	end

	local function releaseManualLock()
		ManualReleaseUntil = math.max(ManualReleaseUntil, os.clock() + getManualReleaseSeconds())
		clearTarget()
		restoreZoom()
	end

	local function isManualCameraInput(Input, GameProcessed)
		if not Input then
			return false
		end
		-- CameraModule may mark look input as processed.  Only ignore input that
		-- belongs to an actual focused text field, not normal player camera input.
		if GameProcessed and UserInputService and type(UserInputService.GetFocusedTextBox) == "function" then
			local FocusedOk, FocusedTextBox = pcall(function()
				return UserInputService:GetFocusedTextBox()
			end)
			if FocusedOk and FocusedTextBox then
				return false
			end
		end

		local InputType = Input.UserInputType
		local Delta = vectorMagnitude(Input.Delta)
		if InputType == Enum.UserInputType.MouseMovement then
			return Delta >= MANUAL_MOUSE_DEADZONE
		end

		if InputType == Enum.UserInputType.Touch then
			return Delta >= 3
		end

		if InputType == Enum.UserInputType.Gamepad1
			or InputType == Enum.UserInputType.Gamepad2
			or InputType == Enum.UserInputType.Gamepad3
			or InputType == Enum.UserInputType.Gamepad4 then
			return Input.KeyCode == Enum.KeyCode.Thumbstick2 and vectorMagnitude(Input.Position) >= 0.18
		end

		return false
	end

	local function hasManualMouseMovement()
		if not UserInputService or type(UserInputService.GetMouseDelta) ~= "function" then
			return false
		end

		local Success, Delta = pcall(function()
			return UserInputService:GetMouseDelta()
		end)
		return Success and vectorMagnitude(Delta) > MANUAL_MOUSE_DEADZONE
	end

	local function createRadiusIndicator()
		if typeof(HudRoot) ~= "Instance" or not HudRoot.Parent then
			return nil
		end

		local Ring = Instance.new("Frame")
		Ring.Name = "NexaAimRadius"
		Ring.AnchorPoint = Vector2.new(0.5, 0.5)
		Ring.Position = UDim2.fromScale(0.5, 0.5)
		Ring.BackgroundTransparency = 1
		Ring.BorderSizePixel = 0
		Ring.Active = false
		Ring.Visible = false
		Ring.ZIndex = math.clamp(tonumber(Options.RadiusZIndex) or 1, 1, 50)
		Ring.Parent = HudRoot

		local Corner = Instance.new("UICorner")
		Corner.CornerRadius = UDim.new(1, 0)
		Corner.Parent = Ring

		local Stroke = Instance.new("UIStroke")
		Stroke.Color = Color3.fromRGB(117, 69, 218)
		Stroke.Thickness = 1.5
		Stroke.Transparency = 0.22
		Stroke.Parent = Ring

		local Center = Instance.new("Frame")
		Center.Name = "Center"
		Center.AnchorPoint = Vector2.new(0.5, 0.5)
		Center.Position = UDim2.fromScale(0.5, 0.5)
		Center.Size = UDim2.fromOffset(4, 4)
		Center.BackgroundColor3 = Stroke.Color
		Center.BackgroundTransparency = 0.16
		Center.BorderSizePixel = 0
		Center.Active = false
		Center.ZIndex = Ring.ZIndex
		Center.Parent = Ring

		local CenterCorner = Instance.new("UICorner")
		CenterCorner.CornerRadius = UDim.new(1, 0)
		CenterCorner.Parent = Center

		RadiusIndicator = Ring
		RadiusStroke = Stroke
		RadiusCenter = Center
		return Ring
	end

	local function updateRadiusIndicator()
		local ShouldShow = boolSetting(Settings, "AimShowRadius") and getAimMode() == "Radius"
		if not ShouldShow then
			if RadiusIndicator then
				RadiusIndicator.Visible = false
			end
			return
		end

		if not RadiusIndicator or not RadiusIndicator.Parent then
			createRadiusIndicator()
		end
		if not RadiusIndicator then
			return
		end

		local Radius = numberSetting(Settings, "AimRadius", 180, 25, 700)
		local Diameter = math.floor(Radius * 2 + 0.5)
		RadiusIndicator.Size = UDim2.fromOffset(Diameter, Diameter)
		RadiusIndicator.Visible = true

		if RadiusStroke then
			RadiusStroke.Color = LockedTarget and Color3.fromRGB(239, 119, 177) or Color3.fromRGB(117, 69, 218)
			RadiusStroke.Transparency = boolSetting(Settings, "AimEnabled") and 0.18 or 0.52
		end
		if RadiusCenter and RadiusStroke then
			RadiusCenter.BackgroundColor3 = RadiusStroke.Color
			RadiusCenter.BackgroundTransparency = RadiusStroke.Transparency
		end
	end

	local function onRenderStep(DeltaTime)
		if not Alive then
			return
		end

		updateRadiusIndicator()

		local Camera = getCamera()
		if not Camera or not boolSetting(Settings, "AimEnabled") then
			clearTarget()
			restoreZoom()
			return
		end

		if LockedTarget and hasManualMouseMovement() then
			releaseManualLock()
		end
		if os.clock() < ManualReleaseUntil then
			clearTarget()
			updateZoom(Camera, false)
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
		local AimPoint = applyAim(Camera, LockedTarget, DeltaTime)
		tryAutoShoot(LockedTarget, Camera, AimPoint)
	end

	-- InputChanged catches mouse, touch and right-stick camera control before
	-- the next render pass.  A deliberate camera movement always drops the
	-- lock and briefly suppresses reacquisition instead of fighting the player.
	if UserInputService and UserInputService.InputChanged then
		InputChangedConnection = UserInputService.InputChanged:Connect(function(Input, GameProcessed)
			if Alive and LockedTarget and isManualCameraInput(Input, GameProcessed) then
				releaseManualLock()
			end
		end)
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
		if InputChangedConnection then
			InputChangedConnection:Disconnect()
			InputChangedConnection = nil
		end
		if RenderStepBound and RenderBindingName and type(RunService.UnbindFromRenderStep) == "function" then
			pcall(function()
				RunService:UnbindFromRenderStep(RenderBindingName)
			end)
			RenderStepBound = false
		end

		clearTarget()
		restoreZoom()
		if RadiusIndicator then
			RadiusIndicator:Destroy()
			RadiusIndicator = nil
			RadiusStroke = nil
			RadiusCenter = nil
		end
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
