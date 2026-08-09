local Controller = {}

function Controller.start(Context, Settings, Primitives, ThirdEye, Refs)
	local Players = Context.Players
	local RunService = Context.RunService
	local LocalPlayer = Context.LocalPlayer
	local Create = Primitives.Create
	local ESPObjects = {}
	local PlayerConnections = {}
	local RootConnections = {}
	local Alive = true
	local UpdateAccumulator = 0
	local ThirdEyeHandle = nil

	if type(ThirdEye) == "table" and type(ThirdEye.start) == "function" then
		local Success, Result = pcall(ThirdEye.start, Context, Settings, Primitives, Refs)
		if Success and type(Result) == "table" then
			ThirdEyeHandle = Result
		elseif not Success then
			warn("[Nexa Wolf] Third Eye could not start: " .. tostring(Result))
		end
	end

	local function TrackRoot(Connection)
		table.insert(RootConnections, Connection)
		return Connection
	end

	local function ClearCharacter(Character)
		if not Character then
			return
		end

		for _, Object in ipairs(Character:GetDescendants()) do
			if Object.Name == "NexaESPHighlight" or Object.Name == "NexaESPBillboard" then
				Object:Destroy()
			end
		end
	end

	local function RemoveESP(Player)
		local Data = ESPObjects[Player]

		if not Data then
			return
		end

		if Data.Highlight then
			Data.Highlight:Destroy()
		end

		if Data.Billboard then
			Data.Billboard:Destroy()
		end

		ESPObjects[Player] = nil
	end

	local function IsAlly(Player)
		if not LocalPlayer.Team or not Player.Team then
			return false
		end

		return Player.Team == LocalPlayer.Team
	end

	local function GetESPColor(Player, Ally)
		if Settings.UseTeamColors and Player.Team then
			return Player.Team.TeamColor.Color
		end

		return Ally and Settings.AllyColor or Settings.EnemyColor
	end

	local function SetVisible(Data, Visible)
		if Data.Highlight then
			Data.Highlight.Enabled = Visible
		end

		if Data.Billboard then
			Data.Billboard.Enabled = Visible
		end
	end

	local function CreateESP(Player, Character)
		if not Alive or Player == LocalPlayer or Player.Character ~= Character then
			return
		end

		RemoveESP(Player)
		ClearCharacter(Character)

		local Head = Character:WaitForChild("Head", 5)
		local Humanoid = Character:WaitForChild("Humanoid", 5)

		if not Alive or Player.Character ~= Character or not Head or not Humanoid then
			return
		end

		local Highlight = Create("Highlight", {
			Name = "NexaESPHighlight",
			Adornee = Character,
			FillTransparency = Settings.FillTransparency,
			OutlineTransparency = Settings.OutlineTransparency,
			Enabled = false,
			Parent = Character,
		})

		local Billboard = Create("BillboardGui", {
			Name = "NexaESPBillboard",
			Adornee = Head,
			Size = UDim2.fromOffset(260, 68),
			StudsOffset = Vector3.new(0, 3.15, 0),
			AlwaysOnTop = true,
			Enabled = false,
			Parent = Head,
		})

		local Text = Create("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			TextColor3 = Color3.new(1, 1, 1),
			TextStrokeColor3 = Color3.new(0, 0, 0),
			TextStrokeTransparency = 0.2,
			TextSize = 13,
			Font = Enum.Font.GothamBold,
			TextWrapped = true,
			Parent = Billboard,
		})

		if not Alive or Player.Character ~= Character then
			Highlight:Destroy()
			Billboard:Destroy()
			return
		end

		ESPObjects[Player] = {
			Character = Character,
			Highlight = Highlight,
			Billboard = Billboard,
			Text = Text,
		}
	end

	local function DisconnectPlayer(Player)
		RemoveESP(Player)

		local Connections = PlayerConnections[Player]

		if Connections then
			for _, Connection in ipairs(Connections) do
				Connection:Disconnect()
			end
		end

		PlayerConnections[Player] = nil
	end

	local function RegisterPlayer(Player)
		if not Alive or Player == LocalPlayer or PlayerConnections[Player] then
			return
		end

		local Connections = {}
		PlayerConnections[Player] = Connections

		if Player.Character then
			local ExistingCharacter = Player.Character

			task.spawn(function()
				CreateESP(Player, ExistingCharacter)
			end)
		end

		table.insert(Connections, Player.CharacterAdded:Connect(function(Character)
			task.wait(0.15)

			if Alive then
				CreateESP(Player, Character)
			end
		end))

		table.insert(Connections, Player.CharacterRemoving:Connect(function()
			RemoveESP(Player)
		end))
	end

	for _, Player in ipairs(Players:GetPlayers()) do
		RegisterPlayer(Player)
	end

	TrackRoot(Players.PlayerAdded:Connect(RegisterPlayer))

	TrackRoot(Players.PlayerRemoving:Connect(function(Player)
		DisconnectPlayer(Player)
	end))

	TrackRoot(RunService.RenderStepped:Connect(function(DeltaTime)
		if not Alive then
			return
		end

		UpdateAccumulator += DeltaTime

		if UpdateAccumulator < 0.033 then
			return
		end

		UpdateAccumulator = 0

		local Character = LocalPlayer.Character

		if not Character then
			return
		end

		local LocalRoot = Character:FindFirstChild("HumanoidRootPart")

		if not LocalRoot then
			return
		end

		for Player, Data in pairs(ESPObjects) do
			local TargetCharacter = Player.Character

			if not TargetCharacter or TargetCharacter ~= Data.Character then
				SetVisible(Data, false)
				continue
			end

			local Root = TargetCharacter:FindFirstChild("HumanoidRootPart")
			local Humanoid = TargetCharacter:FindFirstChildOfClass("Humanoid")

			if not Root or not Humanoid or Humanoid.Health <= 0 then
				SetVisible(Data, false)
				continue
			end

			local Distance = (LocalRoot.Position - Root.Position).Magnitude
			local Ally = IsAlly(Player)
			-- Do not let the enemy fallback re-enable teammates when ShowAllies is
			-- disabled. Third Eye uses the same explicit filter behavior.
			local Allowed = (Ally and Settings.ShowAllies == true)
				or ((not Ally) and Settings.ShowEnemies == true)
			local Visible = Settings.Enabled and Allowed and Distance <= Settings.MaxDistance

			Data.Highlight.Enabled = Visible
			Data.Billboard.Enabled = Visible
				and (Settings.ShowNames or Settings.ShowDistance or Settings.ShowHealth)

			if not Visible then
				continue
			end

			local Color = GetESPColor(Player, Ally)
			Data.Highlight.FillColor = Color
			Data.Highlight.OutlineColor = Color
			Data.Text.TextColor3 = Color

			Data.Highlight.DepthMode = Settings.ThroughWalls
				and Enum.HighlightDepthMode.AlwaysOnTop
				or Enum.HighlightDepthMode.Occluded

			local FillTransparency = Settings.FillTransparency

			if Settings.Pulse then
				local Pulse = (math.sin(os.clock() * 3.5) + 1) / 2
				FillTransparency = math.clamp(Settings.FillTransparency + Pulse * 0.12, 0, 1)
			end

			Data.Highlight.FillTransparency = FillTransparency
			Data.Highlight.OutlineTransparency = Settings.OutlineTransparency

			local Lines = {}

			if Settings.ShowNames then
				if Player.DisplayName ~= Player.Name then
					table.insert(Lines, Player.DisplayName .. "  @" .. Player.Name)
				else
					table.insert(Lines, Player.Name)
				end
			end

			if Settings.ShowDistance then
				table.insert(Lines, tostring(math.floor(Distance)) .. " studs")
			end

			if Settings.ShowHealth then
				table.insert(
					Lines,
					tostring(math.floor(Humanoid.Health))
						.. " / "
						.. tostring(math.floor(Humanoid.MaxHealth))
						.. " HP"
				)
			end

			Data.Text.Text = table.concat(Lines, "\n")
		end
	end))

	local function Destroy()
		if not Alive then
			return
		end

		Alive = false

		if ThirdEyeHandle and type(ThirdEyeHandle.Destroy) == "function" then
			pcall(ThirdEyeHandle.Destroy)
		end
		ThirdEyeHandle = nil

		for _, Connection in ipairs(RootConnections) do
			Connection:Disconnect()
		end

		table.clear(RootConnections)

		local RegisteredPlayers = {}

		for Player in pairs(PlayerConnections) do
			table.insert(RegisteredPlayers, Player)
		end

		for _, Player in ipairs(RegisteredPlayers) do
			DisconnectPlayer(Player)
		end

		for _, Player in ipairs(Players:GetPlayers()) do
			ClearCharacter(Player.Character)
		end

		table.clear(ESPObjects)
	end

	return {
		Destroy = Destroy,
	}
end

return Controller
