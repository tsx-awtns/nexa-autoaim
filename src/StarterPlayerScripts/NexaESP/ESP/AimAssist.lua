--[[
	NEXA Aim Assist

	This client module deliberately only selects a target and rotates the local
	camera.  It never fires remotes, edits weapon state, or bypasses server-side
	damage validation. Auto shoot simulates the player's own firing input through
	the engine: mouse clicks (VirtualInputManager, then VirtualUser) on desktop
	and touch input (VirtualInputManager touch events) on phones, which is what
	most weapon scripts actually listen to (Mouse.Button1Down, UserInputService
	input, TouchInput, Tool.Activated). Tool:Activate()/Tool:Deactivate() remain
	as a fallback for executors where input simulation is unavailable.

	For games with an ally system beyond Roblox Teams, pass Options.IsAlly:
		function(LocalPlayer, OtherPlayer, OtherCharacter) return boolean end
	The callback is additive: same-team players and explicit NexaAlly attributes
	are always excluded as well.
]]

local AimAssist = {}

-- Initial acquisition is forced on the first render pass below; afterwards
-- target selection runs once per frame.  This keeps a newly visible target
-- from waiting for an arbitrary polling window before aiming/firing begins.
local ACQUISITION_INTERVAL = 1 / 60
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

local ServiceCache = {}

local function getService(Name)
	local Cached = ServiceCache[Name]
	if Cached ~= nil then
		return Cached == false and nil or Cached
	end

	local Ok, Service = pcall(function()
		return game:GetService(Name)
	end)
	ServiceCache[Name] = Ok and Service or false
	return Ok and Service or nil
end

local function getClickPosition(Camera)
	local ViewportSize = Camera and Camera.ViewportSize
	if ViewportSize then
		return ViewportSize.X * 0.5, ViewportSize.Y * 0.5
	end

	return 0, 0
end

local function isTouchDevice()
	local UserInputService = getService("UserInputService")
	if not UserInputService then
		return false
	end

	local Ok, TouchEnabled, MouseEnabled = pcall(function()
		return UserInputService.TouchEnabled, UserInputService.MouseEnabled
	end)
	if not Ok then
		return false
	end

	return TouchEnabled == true and MouseEnabled ~= true
end

-- Simulating the real M1 button is the only way to reach weapon scripts that
-- listen for mouse input instead of the Tool API.  VirtualInputManager is the
-- modern path; VirtualUser is the legacy fallback used by most executors.
local function mouseButtonDown(ClickX, ClickY)
	ClickX = ClickX or 0
	ClickY = ClickY or 0

	local Manager = getService("VirtualInputManager")
	if Manager and type(Manager.SendMouseButtonEvent) == "function" then
		local Ok = pcall(function()
			Manager:SendMouseButtonEvent(ClickX, ClickY, 0, true, game, 0)
		end)
		if Ok then
			return true
		end
	end

	local VirtualUser = getService("VirtualUser")
	if VirtualUser and type(VirtualUser.Button1Down) == "function" then
		local Ok = pcall(function()
			VirtualUser:Button1Down(Vector3.new(ClickX, ClickY, 0))
		end)
		if Ok then
			return true
		end
	end

	return false
end

local function mouseButtonUp()
	local Manager = getService("VirtualInputManager")
	if Manager and type(Manager.SendMouseButtonEvent) == "function" then
		local Ok = pcall(function()
			Manager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
		end)
		if Ok then
			return true
		end
	end

	local VirtualUser = getService("VirtualUser")
	if VirtualUser and type(VirtualUser.Button1Up) == "function" then
		local Ok = pcall(function()
			VirtualUser:Button1Up(Vector3.new(0, 0, 0))
		end)
		if Ok then
			return true
		end
	end

	return false
end

-- Phones have no mouse button.  Weapons on mobile listen for touch input, so
-- auto shoot simulates a real touch instead of a mouse click there.
local function touchButtonDown(ClickX, ClickY)
	local Manager = getService("VirtualInputManager")
	if Manager and type(Manager.SendTouchEvent) == "function" then
		local Ok = pcall(function()
			Manager:SendTouchEvent(ClickX, ClickY, 0, Enum.InputState.Begin, game, 0)
		end)
		if Ok then
			return true
		end
	end

	return false
end

local function touchButtonUp()
	local Manager = getService("VirtualInputManager")
	if Manager and type(Manager.SendTouchEvent) == "function" then
		local Ok = pcall(function()
			Manager:SendTouchEvent(0, 0, 0, Enum.InputState.End, game, 0)
		end)
		if Ok then
			return true
		end
	end

	return false
end

local function fireButtonDown(ClickX, ClickY)
	if isTouchDevice() then
		if touchButtonDown(ClickX, ClickY) then
			return true
		end

		return mouseButtonDown(ClickX, ClickY)
	end

	return mouseButtonDown(ClickX, ClickY)
end

local function fireButtonUp()
	if isTouchDevice() then
		if touchButtonUp() then
			return true
		end

		return mouseButtonUp()
	end

	return mouseButtonUp()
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
	local HudRoot = Options.HudRoot
	local Alive = true
	local RenderConnection = nil
	local RenderBindingName = nil
	local RenderStepBound = false
	local InputChangedConnection = nil
	-- Scan on the first rendered frame, then keep the normal capped cadence.
	-- This prevents a visible startup delay before the first eligible target locks.
	local AcquisitionAccumulator = ACQUISITION_INTERVAL
	local LockedTarget = nil
	local LockedPlayer = nil
	local LockedAt = 0
	local ManualReleaseUntil = 0
	local LastShotAt = 0
	local FireTool = nil
	local FireTargetPlayer = nil
	local FireMode = nil
	local FireIsHeld = false
	local FireInputMode = nil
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

	local function canActivateTool(Tool)
		if not Tool then
			return false
		end

		local TypeOk, IsTool = pcall(function()
			return Tool:IsA("Tool")
		end)
		if not TypeOk or not IsTool then
			return false
		end

		local EnabledOk, IsEnabled = pcall(function()
			return Tool.Enabled
		end)
		return not EnabledOk or IsEnabled ~= false
	end

	local function isToolReady(Tool)
		if not Tool then
			return true
		end

		local EnabledOk, IsEnabled = pcall(function()
			return Tool.Enabled
		end)
		return not EnabledOk or IsEnabled ~= false
	end

	local function getEquippedTool()
		local Character = LocalPlayer and LocalPlayer.Character
		local Backpack = LocalPlayer and LocalPlayer:FindFirstChildOfClass("Backpack")

		local function isEquippedContainer(Tool)
			if not Tool then
				return false
			end

			local Ok, Parent = pcall(function()
				return Tool.Parent
			end)
			return Ok and (Parent == Character or Parent == Backpack)
		end

		-- Keep the currently held Tool when it is still equipped.  This avoids
		-- bouncing between Tools in games that temporarily parent more than one
		-- usable item to the character.
		if isEquippedContainer(FireTool) and canActivateTool(FireTool) then
			return FireTool
		end

		if Character then
			-- Standard Roblox weapons are direct Character children.  No name,
			-- model, Handle or weapon-specific object is required.
			for _, Child in ipairs(Character:GetChildren()) do
				if canActivateTool(Child) then
					return Child
				end
			end

			-- Some own-game controllers keep their equipped Tool in a holder
			-- beneath the Character. Treat that as a fallback without relying on
			-- its model name or a weapon-specific firing API.
			for _, Descendant in ipairs(Character:GetDescendants()) do
				if canActivateTool(Descendant) then
					return Descendant
				end
			end
		end

		-- Many games keep the weapon Tool in the Backpack and fire it from a
		-- separate client script.  Clicks work without it, but this supplies the
		-- fire-mode hints and the Tool API fallback for those games too.
		if Backpack then
			for _, Child in ipairs(Backpack:GetChildren()) do
				if canActivateTool(Child) then
					return Child
				end
			end
		end

		return nil
	end

	local FireButtonCandidate = nil
	local FireButtonCheckedAt = 0
	local FIRE_BUTTON_REFRESH_INTERVAL = 2.5
	local FIRE_BUTTON_NAME_PATTERNS = { "fire", "shoot", "attack", "m1", "btnfire", "fires", "shooting" }

	local function matchesFireButtonName(Name)
		if type(Name) ~= "string" then
			return false
		end

		local Lower = string.lower(Name)
		for _, Pattern in ipairs(FIRE_BUTTON_NAME_PATTERNS) do
			if Lower:find(Pattern, 1, true) then
				return true
			end
		end

		return false
	end

	local function findFireButton(Parent, Excluded, Depth)
		Depth = (Depth or 0) + 1
		if Depth > 5 then
			return nil
		end

		for _, Child in ipairs(Parent:GetChildren()) do
			if Child == Excluded or Excluded and Child:IsDescendantOf(Excluded) then
				continue
			end

			local GuiOk, IsGuiObject = pcall(function()
				return Child:IsA("GuiObject")
			end)
			if GuiOk and IsGuiObject then
				local VisibleOk, IsVisible = pcall(function()
					return Child.Visible
				end)
				if VisibleOk and IsVisible and Child:IsA("GuiButton") and matchesFireButtonName(Child.Name) then
					local SizeOk, AbsolutePosition, AbsoluteSize = pcall(function()
						return Child.AbsolutePosition, Child.AbsoluteSize
					end)
					if SizeOk and AbsoluteSize.X > 24 and AbsoluteSize.Y > 24 then
						return Child
					end
				end
			end

			local Found = findFireButton(Child, Excluded, Depth)
			if Found then
				return Found
			end
		end

		return nil
	end

	local function getFirePosition(Camera)
		if not isTouchDevice() then
			return getClickPosition(Camera)
		end

		-- Mobile weapons often use a dedicated fire button instead of firing
		-- anywhere on the screen.  Tapping that button's center is much more
		-- reliable than a blind screen-centre touch.
		if LocalPlayer then
			local Now = os.clock()
			if Now - FireButtonCheckedAt >= FIRE_BUTTON_REFRESH_INTERVAL then
				FireButtonCheckedAt = Now
				local Ok, PlayerGui = pcall(function()
					return LocalPlayer:FindFirstChildOfClass("PlayerGui")
				end)
				FireButtonCandidate = Ok and PlayerGui and findFireButton(PlayerGui, HudRoot, 0) or nil
			end

			if FireButtonCandidate and FireButtonCandidate.Parent then
				local Ok, Position, Size = pcall(function()
					return FireButtonCandidate.AbsolutePosition, FireButtonCandidate.AbsoluteSize
				end)
				if Ok then
					return Position.X + Size.X * 0.5, Position.Y + Size.Y * 0.5
				end
			end
		end

		return getClickPosition(Camera)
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

		local ToolMode = normalizeFireMode(getAttributeValue(Tool, "NexaFireMode"))
		if ToolMode and ToolMode ~= "Adaptive" then
			return ToolMode
		end

		if getAttributeValue(Tool, "NexaAutomatic") == true then
			return "Hold"
		end

		-- Without a Tool there is no weapon attribute to read.  Holding M1 is the
		-- most universal behavior for custom weapon systems; the UI can switch
		-- these games to Tap for semi-auto or sniper weapons.
		if not Tool then
			return "Hold"
		end

		-- Tapping is the conservative generic fallback for Tools.  Set the Tool
		-- attribute NexaFireMode="Hold" or choose Hold M1 in the UI for automatic
		-- weapons.
		return "Tap"
	end

	-- Press the input layer once.  Returns "Touch" or "Click" when the engine
	-- input was simulated, "Tool" when only the Tool API was available, or nil
	-- when neither path works.
	local function beginInput(Tool, ClickX, ClickY)
		if isTouchDevice() then
			if touchButtonDown(ClickX, ClickY) then
				-- On phones the engine fire button reaches Tools through Activate
				-- too, so a ready Tool is asserted as well for games that listen
				-- to the Tool API instead of raw touch input.
				if Tool then
					pcall(function()
						Tool:Activate()
					end)
				end
				return "Touch"
			end

			if Tool then
				local Accepted = pcall(function()
					Tool:Activate()
				end)
				if Accepted then
					return "Tool"
				end
			end

			return nil
		end

		if mouseButtonDown(ClickX, ClickY) then
			return "Click"
		end

		if Tool then
			local Accepted = pcall(function()
				Tool:Activate()
			end)
			if Accepted then
				return "Tool"
			end
		end

		return nil
	end

	stopAutoFire = function(Reason)
		if not FireIsHeld and not FireTool then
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

		if FireIsHeld then
			if FireInputMode ~= "Tool" then
				fireButtonUp()
			end
			if FireTool then
				pcall(function()
					FireTool:Deactivate()
				end)
			end
		end

		FireTool = nil
		FireTargetPlayer = nil
		FireMode = nil
		FireIsHeld = false
		FireInputMode = nil
		LastFireIntent = nil
	end

	local function beginHeldFire(Tool, Intent, Now)
		if FireIsHeld and FireTool == Tool and FireTargetPlayer == Intent.TargetPlayer and FireMode == "Hold" then
			return
		end

		stopAutoFire("restart")
		Intent.FireMode = "Hold"
		local ClickX, ClickY = getFirePosition(Intent.Camera)
		local InputMode = beginInput(Tool, ClickX, ClickY)
		if not InputMode then
			return
		end

		-- Auto shoot intentionally uses only the engine's own input pipeline.  It
		-- never waits for a weapon model, input emulator, Remote, or
		-- game-specific fire signal.
		FireTool = Tool
		FireTargetPlayer = Intent.TargetPlayer
		FireMode = "Hold"
		FireIsHeld = true
		FireInputMode = InputMode
		LastFireIntent = Intent
		LastShotAt = Now
	end

	local function fireTap(Tool, Intent, Now)
		if Now - LastShotAt < getAutoShootInterval(Tool) then
			return
		end

		if Tool and not isToolReady(Tool) then
			return
		end

		Intent.FireMode = "Tap"
		local ClickX, ClickY = getFirePosition(Intent.Camera)
		local InputMode = beginInput(Tool, ClickX, ClickY)
		if InputMode then
			-- Semi-auto controllers commonly need a short real press instead of a
			-- same-frame defer/release.  The delay remains short enough that the
			-- first valid target is fired immediately.
			task.spawn(function()
				task.wait(0.04)
				if InputMode ~= "Tool" and not (FireIsHeld and FireInputMode ~= "Tool") then
					fireButtonUp()
				end
				if Tool and not (FireIsHeld and FireTool == Tool) then
					pcall(function()
						Tool:Deactivate()
					end)
				end
			end)
			LastShotAt = Now
		end
	end

	local function hasFocusedTextBox()
		if UserInputService and type(UserInputService.GetFocusedTextBox) == "function" then
			local Success, FocusedTextBox = pcall(function()
				return UserInputService:GetFocusedTextBox()
			end)
			if Success and FocusedTextBox then
				return true
			end
		end

		return false
	end

	local function tryAutoShoot(Candidate, Camera, AimPoint)
		-- Fire in the same render pass in which a valid target is acquired. Camera
		-- smoothing continues independently, so a centre-pixel check must not hold
		-- back the equipped weapon from firing.
		if not Candidate or not boolSetting(Settings, "AimAutoShoot") then
			stopAutoFire("no-valid-target")
			return
		end

		-- Never fire while the player is typing in a text field.
		if hasFocusedTextBox() then
			stopAutoFire("text-input")
			return
		end

		local Tool = getEquippedTool()
		local Intent = makeFireIntent(Candidate, Camera, AimPoint, Tool)
		local Now = os.clock()

		if getFireStyle(Tool, Intent) == "Hold" then
			if not (FireIsHeld and FireTool == Tool and FireTargetPlayer == Intent.TargetPlayer and FireMode == "Hold") then
				beginHeldFire(Tool, Intent, Now)
			end

			-- The simulated M1 stays down so games that loop on the pressed state
			-- keep firing.  A ready Tool is also re-asserted on the fire interval
			-- so Activated-only weapon scripts keep shooting while held.
			if FireIsHeld
				and FireMode == "Hold"
				and Now - LastShotAt >= getAutoShootInterval(Tool)
				and Tool
				and isToolReady(Tool) then
				pcall(function()
					Tool:Activate()
				end)
				LastShotAt = Now
			end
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
