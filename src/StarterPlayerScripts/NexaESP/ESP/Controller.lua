local Controller = {}

function Controller.start(Context, Settings, Primitives)
	local Players = Context.Players
	local RunService = Context.RunService
	local LocalPlayer = Context.LocalPlayer
	local Create = Primitives.Create

	local ESPObjects = {}
	local Connections = {}
	
	--==================================================
	-- CLEAN CHARACTER
	--==================================================
	
	local function ClearCharacter(
		Character
	)
	
		if not Character then
			return
		end
	
		for _, Object in ipairs(
			Character:GetDescendants()
		) do
	
			if
				Object.Name
				==
				"NexaESPHighlight"
				or
				Object.Name
				==
				"NexaESPBillboard"
			then
	
				Object:Destroy()
			end
		end
	end
	
	--==================================================
	-- REMOVE ESP
	--==================================================
	
	local function RemoveESP(
		Player
	)
	
		local Data =
			ESPObjects[Player]
	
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
	
	--==================================================
	-- ALLY CHECK
	--==================================================
	
	local function IsAlly(
		Player
	)
	
		if
			not LocalPlayer.Team
			or
			not Player.Team
		then
			return false
		end
	
		return
			Player.Team
			==
			LocalPlayer.Team
	end
	
	--==================================================
	-- ESP COLOR
	--==================================================
	
	local function GetESPColor(
		Player,
		Ally
	)
	
		if
			Settings.UseTeamColors
			and
			Player.Team
		then
	
			return
				Player.Team.TeamColor.Color
		end
	
		if Ally then
			return Settings.AllyColor
		end
	
		return Settings.EnemyColor
	end
	
	--==================================================
	-- CREATE ESP
	--==================================================
	
	local function CreateESP(
		Player,
		Character
	)
	
		if Player == LocalPlayer then
			return
		end
	
		RemoveESP(
			Player
		)
	
		ClearCharacter(
			Character
		)
	
		local Head =
			Character:WaitForChild(
				"Head",
				5
			)
	
		local Humanoid =
			Character:WaitForChild(
				"Humanoid",
				5
			)
	
		if
			not Head
			or
			not Humanoid
		then
			return
		end
	
		-- Highlight
	
		local Highlight =
			Create("Highlight", {
	
				Name =
					"NexaESPHighlight",
	
				Adornee =
					Character,
	
				FillTransparency =
					Settings.FillTransparency,
	
				OutlineTransparency =
					Settings.OutlineTransparency,
	
				Enabled =
					false,
	
				Parent =
					Character,
			})
	
		-- Billboard
	
		local Billboard =
			Create("BillboardGui", {
	
				Name =
					"NexaESPBillboard",
	
				Adornee =
					Head,
	
				Size =
					UDim2.fromOffset(
						260,
						68
					),
	
				StudsOffset =
					Vector3.new(
						0,
						3.15,
						0
					),
	
				AlwaysOnTop =
					true,
	
				Enabled =
					false,
	
				Parent =
					Head,
			})
	
		local Text =
			Create("TextLabel", {
	
				Size =
					UDim2.fromScale(
						1,
						1
					),
	
				BackgroundTransparency =
					1,
	
				Text =
					"",
	
				TextColor3 =
					Color3.new(
						1,
						1,
						1
					),
	
				TextStrokeColor3 =
					Color3.new(
						0,
						0,
						0
					),
	
				TextStrokeTransparency =
					0.2,
	
				TextSize =
					13,
	
				Font =
					Enum.Font.GothamBold,
	
				TextWrapped =
					true,
	
				Parent =
					Billboard,
			})
	
		ESPObjects[Player] = {
			Character =
				Character,
	
			Highlight =
				Highlight,
	
			Billboard =
				Billboard,
	
			Text =
				Text,
		}
	end
	
	--==================================================
	-- REGISTER PLAYERS
	--==================================================
	
	local function RegisterPlayer(
		Player
	)
	
		if Player == LocalPlayer then
			return
		end
	
		if Connections[Player] then
			return
		end
	
		Connections[Player] = {}
	
		if Player.Character then
	
			task.spawn(
				CreateESP,
				Player,
				Player.Character
			)
	
		end
	
		table.insert(
			Connections[Player],
	
			Player.CharacterAdded:Connect(
				function(Character)
	
					task.wait(
						0.15
					)
	
					CreateESP(
						Player,
						Character
					)
	
				end
			)
		)
	
		table.insert(
			Connections[Player],
	
			Player.CharacterRemoving:Connect(
				function()
	
					RemoveESP(
						Player
					)
	
				end
			)
		)
	end
	
	for _, Player in ipairs(
		Players:GetPlayers()
	) do
	
		RegisterPlayer(
			Player
		)
	
	end
	
	Players.PlayerAdded:Connect(
		RegisterPlayer
	)
	
	Players.PlayerRemoving:Connect(
		function(Player)
	
			RemoveESP(
				Player
			)
	
			if Connections[Player] then
	
				for _, Connection in ipairs(
					Connections[Player]
				) do
	
					Connection:Disconnect()
	
				end
	
			end
	
			Connections[Player] =
				nil
		end
	)
	
	--==================================================
	-- ESP UPDATE LOOP
	--==================================================
	
	local UpdateAccumulator = 0
	
	RunService.RenderStepped:Connect(
		function(DeltaTime)
	
			UpdateAccumulator += DeltaTime
	
			if UpdateAccumulator < 0.033 then
				return
			end
	
			UpdateAccumulator = 0
	
			local Character =
				LocalPlayer.Character
	
			if not Character then
				return
			end
	
			local LocalRoot =
				Character:FindFirstChild(
					"HumanoidRootPart"
				)
	
			if not LocalRoot then
				return
			end
	
			for Player, Data in pairs(
				ESPObjects
			) do
	
				local TargetCharacter =
					Player.Character
	
				if
					not TargetCharacter
					or
					TargetCharacter
					~=
					Data.Character
				then
	
					Data.Highlight.Enabled =
						false
	
					Data.Billboard.Enabled =
						false
	
					continue
				end
	
				local Root =
					TargetCharacter:FindFirstChild(
						"HumanoidRootPart"
					)
	
				local Humanoid =
					TargetCharacter:FindFirstChildOfClass(
						"Humanoid"
					)
	
				if
					not Root
					or
					not Humanoid
				then
	
					Data.Highlight.Enabled =
						false
	
					Data.Billboard.Enabled =
						false
	
					continue
				end
	
				-- Distance
	
				local Distance =
					(
						LocalRoot.Position
						-
						Root.Position
					).Magnitude
	
				-- Team
	
				local Ally =
					IsAlly(
						Player
					)
	
				local Allowed
	
				if Ally then
	
					Allowed =
						Settings.ShowAllies
	
				else
	
					Allowed =
						Settings.ShowEnemies
	
				end
	
				-- Visibility
	
				local Visible =
					Settings.Enabled
					and
					Allowed
					and
					Humanoid.Health > 0
					and
					Distance
					<=
					Settings.MaxDistance
	
				Data.Highlight.Enabled =
					Visible
	
				Data.Billboard.Enabled =
					Visible
					and
					(
						Settings.ShowNames
						or
						Settings.ShowDistance
						or
						Settings.ShowHealth
					)
	
				if not Visible then
					continue
				end
	
				-- Color
	
				local Color =
					GetESPColor(
						Player,
						Ally
					)
	
				Data.Highlight.FillColor =
					Color
	
				Data.Highlight.OutlineColor =
					Color
	
				Data.Text.TextColor3 =
					Color
	
				-- Wall visibility
	
				if Settings.ThroughWalls then
	
					Data.Highlight.DepthMode =
						Enum.HighlightDepthMode.AlwaysOnTop
	
				else
	
					Data.Highlight.DepthMode =
						Enum.HighlightDepthMode.Occluded
	
				end
	
				-- Pulse
	
				local Transparency =
					Settings.FillTransparency
	
				if Settings.Pulse then
	
					local Pulse =
						(
							math.sin(
								os.clock()
								*
								3.5
							)
							+
							1
						)
						/
						2
	
					Transparency =
						math.clamp(
							Settings.FillTransparency
							+
							Pulse
							*
							0.12,
							0,
							1
						)
	
				end
	
				Data.Highlight.FillTransparency =
					Transparency
	
				Data.Highlight.OutlineTransparency =
					Settings.OutlineTransparency
	
				-- Text
	
				local Lines = {}
	
				if Settings.ShowNames then
	
					if
						Player.DisplayName
						~=
						Player.Name
					then
	
						table.insert(
							Lines,
	
							Player.DisplayName
							..
							"  @"
							..
							Player.Name
						)
	
					else
	
						table.insert(
							Lines,
							Player.Name
						)
	
					end
				end
	
				if Settings.ShowDistance then
	
					table.insert(
						Lines,
	
						tostring(
							math.floor(
								Distance
							)
						)
						..
						" studs"
					)
	
				end
	
				if Settings.ShowHealth then
	
					table.insert(
						Lines,
	
						tostring(
							math.floor(
								Humanoid.Health
							)
						)
						..
						" / "
						..
						tostring(
							math.floor(
								Humanoid.MaxHealth
							)
						)
						..
						" HP"
					)
	
				end
	
				Data.Text.Text =
					table.concat(
						Lines,
						"\n"
					)
			end
		end
	)
end

return Controller
