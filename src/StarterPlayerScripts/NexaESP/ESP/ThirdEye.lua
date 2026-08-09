-- Third Eye is a lightweight peripheral-awareness HUD for the owning experience.
-- It deliberately renders only off-screen targets and reuses the ESP target
-- filters, so it cannot silently introduce a second targeting policy.

local ThirdEye = {}

local MAX_INDICATORS = 3
local UPDATE_INTERVAL = 1 / 30
local EDGE_MARGIN = 34
local TAU = math.pi * 2

local function clamp(Value, Minimum, Maximum)
	return math.max(Minimum, math.min(Maximum, Value))
end

local function isAliveHumanoid(Humanoid)
	return Humanoid and Humanoid.Health > 0
end

function ThirdEye.start(Context, Settings, Primitives, Refs)
	Context = type(Context) == "table" and Context or {}
	Settings = type(Settings) == "table" and Settings or {}
	Primitives = type(Primitives) == "table" and Primitives or {}
	Refs = type(Refs) == "table" and Refs or {}

	local Players = Context.Players
	local RunService = Context.RunService
	local LocalPlayer = Context.LocalPlayer
	local Root = Refs.Root
	local Create = Primitives.Create
	local Corner = Primitives.Corner
	local Stroke = Primitives.Stroke

	if not (Players and RunService and LocalPlayer and Root and Create and Corner and Stroke) then
		return {
			Destroy = function() end,
		}
	end

	-- Third Eye belongs to the same ScreenGui/Root as the command deck.  This
	-- keeps close, rebuild and teardown atomic: no stray HUD can survive alone.
	local ExistingLayer = Root:FindFirstChild("NexaThirdEyeHud")
	if ExistingLayer then
		ExistingLayer:Destroy()
	end
	local Layer = Create("Frame", {
		Name = "NexaThirdEyeHud",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 0,
		Parent = Root,
	})

	local Indicators = {}
	local Connections = {}
	local Alive = true
	local UpdateAccumulator = 0

	local function track(Connection)
		table.insert(Connections, Connection)
		return Connection
	end

	local function isAlly(Player)
		return LocalPlayer.Team ~= nil and Player.Team ~= nil and LocalPlayer.Team == Player.Team
	end

	local function getColor(Player, Ally)
		if Settings.UseTeamColors and Player.Team and Player.Team.TeamColor then
			return Player.Team.TeamColor.Color
		end

		if Ally then
			return Settings.AllyColor or Color3.fromRGB(80, 225, 160)
		end

		return Settings.EnemyColor or Color3.fromRGB(255, 85, 115)
	end

	local function isAllowed(Player)
		local Ally = isAlly(Player)
		if Ally then
			return Settings.ShowAllies == true, Ally
		end

		return Settings.ShowEnemies == true, Ally
	end

	local function createIndicator(Player)
		local Cue = Create("Frame", {
			Name = "Cue_" .. tostring(Player.UserId),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(38, 38),
			BackgroundColor3 = Color3.fromRGB(255, 85, 115),
			BackgroundTransparency = 0.48,
			BorderSizePixel = 0,
			Visible = false,
			Active = false,
			ZIndex = 3,
			Parent = Layer,
		})
		Corner(Cue, 99)
		local CueStroke = Stroke(Cue, Color3.fromRGB(255, 255, 255), 1.25, 0.16)

		local Ring = Create("Frame", {
			Name = "PulseRing",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.72, 0.72),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 4,
			Parent = Cue,
		})
		Corner(Ring, 99)
		local RingStroke = Stroke(Ring, Color3.fromRGB(255, 255, 255), 1, 0.45)

		-- A chevron built from native Frames stays crisp in every executor/font
		-- configuration; it is rotated as one unit toward the off-screen target.
		local Arrow = Create("Frame", {
			Name = "Direction",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.48),
			Size = UDim2.fromOffset(22, 22),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 5,
			Parent = Cue,
		})
		local ArrowParts = {}
		local function addArrowPart(Position, Rotation)
			local Part = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = Position,
				Size = UDim2.fromOffset(3, 13),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BorderSizePixel = 0,
				Rotation = Rotation,
				Active = false,
				ZIndex = 6,
				Parent = Arrow,
			})
			Corner(Part, 3)
			table.insert(ArrowParts, Part)
		end
		addArrowPart(UDim2.fromOffset(7, 10), 45)
		addArrowPart(UDim2.fromOffset(15, 10), -45)

		local Label = Create("TextLabel", {
			Name = "TargetLabel",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 1, 4),
			Size = UDim2.fromOffset(124, 14),
			BackgroundTransparency = 1,
			Text = "",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextStrokeColor3 = Color3.fromRGB(55, 37, 84),
			TextStrokeTransparency = 0.25,
			TextSize = 8,
			Font = Enum.Font.GothamBold,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 5,
			Parent = Cue,
		})

		local Scale = Create("UIScale", {
			Scale = 1,
			Parent = Cue,
		})

		local Data = {
			Cue = Cue,
			CueStroke = CueStroke,
			Ring = Ring,
			RingStroke = RingStroke,
			Arrow = Arrow,
			ArrowParts = ArrowParts,
			Label = Label,
			Scale = Scale,
		}
		Indicators[Player] = Data
		return Data
	end

	local function hideIndicator(Player)
		local Data = Indicators[Player]
		if Data and Data.Cue then
			Data.Cue.Visible = false
		end
	end

	local function removeIndicator(Player)
		local Data = Indicators[Player]
		if not Data then
			return
		end

		if Data.Cue then
			Data.Cue:Destroy()
		end

		Indicators[Player] = nil
	end

	local function isOutsideView(Camera, WorldPosition, ViewportSize)
		local CameraSpace = Camera.CFrame:PointToObjectSpace(WorldPosition)
		local Projected, OnScreen = Camera:WorldToViewportPoint(WorldPosition)
		local InFront = CameraSpace.Z < 0
		local InsideBounds = Projected.X >= 0
			and Projected.X <= ViewportSize.X
			and Projected.Y >= 0
			and Projected.Y <= ViewportSize.Y

		return not (InFront and OnScreen and InsideBounds), CameraSpace
	end

	local function directionFor(CameraSpace)
		local Direction = Vector2.new(CameraSpace.X, -CameraSpace.Y)
		if Direction.Magnitude < 0.001 then
			-- A player directly behind the camera has no horizontal projection.
			-- A downward cue is stable and avoids random left/right flicker.
			return Vector2.new(0, 1)
		end
		return Direction.Unit
	end

	local function positionFor(Direction, ViewportSize)
		local HalfWidth = math.max(1, (ViewportSize.X - EDGE_MARGIN * 2) * 0.5)
		local HalfHeight = math.max(1, (ViewportSize.Y - EDGE_MARGIN * 2) * 0.5)
		local Scale = 1 / math.max(math.abs(Direction.X) / HalfWidth, math.abs(Direction.Y) / HalfHeight)
		return Vector2.new(ViewportSize.X * 0.5, ViewportSize.Y * 0.5) + Direction * Scale
	end

	local function collectCandidates(Camera, LocalRoot)
		local Candidates = {}
		local MaximumDistance = math.max(1, tonumber(Settings.ThirdEyeMaxDistance) or 650)
		local ViewportSize = Camera.ViewportSize

		for _, Player in ipairs(Players:GetPlayers()) do
			if Player ~= LocalPlayer then
				local Character = Player.Character
				local Root = Character and Character:FindFirstChild("HumanoidRootPart")
				local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
				local Allowed, Ally = isAllowed(Player)

				if Allowed and Root and isAliveHumanoid(Humanoid) then
					local Distance = (Root.Position - LocalRoot.Position).Magnitude
					if Distance <= MaximumDistance then
						local Outside, CameraSpace = isOutsideView(Camera, Root.Position, ViewportSize)
						if Outside then
							table.insert(Candidates, {
								Player = Player,
								Distance = Distance,
								Direction = directionFor(CameraSpace),
								Color = getColor(Player, Ally),
							})
						end
					end
				end
			end
		end

		table.sort(Candidates, function(Left, Right)
			return Left.Distance < Right.Distance
		end)
		return Candidates, MaximumDistance, ViewportSize
	end

	local function renderIndicator(Data, Candidate, MaximumDistance, ViewportSize, Now)
		local Proximity = 1 - clamp(Candidate.Distance / MaximumDistance, 0, 1)
		local Blink = 0.78
		if Settings.ThirdEyePulse ~= false then
			local Frequency = 1.15 + Proximity * 4.85
			Blink = 0.36 + (math.sin(Now * Frequency * TAU) + 1) * 0.32
		end

		local Color = Candidate.Color
		local EdgePosition = positionFor(Candidate.Direction, ViewportSize)
		Data.Cue.Position = UDim2.fromOffset(EdgePosition.X, EdgePosition.Y)
		Data.Cue.BackgroundColor3 = Color
		Data.Cue.BackgroundTransparency = clamp(0.74 - Proximity * 0.36 + Blink * 0.16, 0.16, 0.84)
		Data.CueStroke.Color = Color
		Data.CueStroke.Transparency = clamp(0.5 - Proximity * 0.32 + Blink * 0.18, 0.06, 0.76)
		Data.RingStroke.Color = Color
		Data.RingStroke.Transparency = clamp(0.7 - Proximity * 0.25 + Blink * 0.14, 0.08, 0.88)
		local ArrowTransparency = clamp(0.08 + Blink * 0.24 - Proximity * 0.1, 0, 0.58)
		for _, ArrowPart in ipairs(Data.ArrowParts) do
			ArrowPart.BackgroundColor3 = Color
			ArrowPart.BackgroundTransparency = ArrowTransparency
		end
		Data.Arrow.Rotation = math.deg(math.atan2(Candidate.Direction.Y, Candidate.Direction.X)) + 90
		Data.Scale.Scale = 0.92 + Proximity * 0.2 + (Settings.ThirdEyePulse ~= false and Blink * 0.045 or 0)
		Data.Label.Visible = Settings.ThirdEyeShowLabels ~= false
		Data.Label.TextColor3 = Color
		Data.Label.TextTransparency = clamp(0.1 + Blink * 0.28, 0.08, 0.62)
		local PlayerName = Candidate.Player.DisplayName or Candidate.Player.Name or "Player"
		Data.Label.Text = PlayerName .. "  •  " .. tostring(math.floor(Candidate.Distance)) .. " studs"
		Data.Cue.Visible = true
	end

	local function update(DeltaTime)
		if not Alive then
			return
		end

		UpdateAccumulator += DeltaTime
		if UpdateAccumulator < UPDATE_INTERVAL then
			return
		end
		UpdateAccumulator = 0

		if Settings.Enabled ~= true or Settings.ThirdEyeEnabled ~= true then
			for Player in pairs(Indicators) do
				hideIndicator(Player)
			end
			return
		end

		local Camera = workspace.CurrentCamera
		local Character = LocalPlayer.Character
		local LocalRoot = Character and Character:FindFirstChild("HumanoidRootPart")
		if not Camera or not LocalRoot or Camera.ViewportSize.X <= 0 or Camera.ViewportSize.Y <= 0 then
			for Player in pairs(Indicators) do
				hideIndicator(Player)
			end
			return
		end

		local Candidates, MaximumDistance, ViewportSize = collectCandidates(Camera, LocalRoot)
		local Active = {}
		for Index = 1, math.min(#Candidates, MAX_INDICATORS) do
			local Candidate = Candidates[Index]
			local Data = Indicators[Candidate.Player] or createIndicator(Candidate.Player)
			Active[Candidate.Player] = true
			renderIndicator(Data, Candidate, MaximumDistance, ViewportSize, os.clock())
		end

		for Player in pairs(Indicators) do
			if not Active[Player] then
				hideIndicator(Player)
			end
		end
	end

	track(Players.PlayerRemoving:Connect(removeIndicator))
	track(RunService.RenderStepped:Connect(update))

	local function destroy()
		if not Alive then
			return
		end
		Alive = false

		for _, Connection in ipairs(Connections) do
			Connection:Disconnect()
		end
		table.clear(Connections)

		for Player in pairs(Indicators) do
			removeIndicator(Player)
		end
		table.clear(Indicators)

		if Layer.Parent then
			Layer:Destroy()
		end
	end

	return {
		Destroy = destroy,
	}
end

return ThirdEye
