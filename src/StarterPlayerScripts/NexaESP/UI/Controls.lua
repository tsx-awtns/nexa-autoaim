local Controls = {}

function Controls.create(Context, Settings, Theme, Primitives)
	local UserInputService = Context.UserInputService
	local Create = Primitives.Create
	local Corner = Primitives.Corner
	local Stroke = Primitives.Stroke
	local Gradient = Primitives.Gradient
	local Tween = Primitives.Tween

	local function CreateSection(
		Page,
		Title,
		Description
	)
	
		local Container = Create("Frame", {
			Size =
				UDim2.new(
					1,
					-4,
					0,
					48
				),
	
			BackgroundTransparency = 1,
	
			Parent = Page,
		})
	
		local SectionTitle = Create("TextLabel", {
			Position =
				UDim2.fromOffset(
					3,
					1
				),
	
			Size =
				UDim2.new(
					1,
					-6,
					0,
					20
				),
	
			BackgroundTransparency = 1,
	
			Text = Title,
	
			TextColor3 =
				Theme.Text,
	
			TextSize = 15,
	
			Font =
				Enum.Font.GothamBold,
	
			TextXAlignment =
				Enum.TextXAlignment.Left,
	
			Parent = Container,
		})
	
		local SectionSub = Create("TextLabel", {
			Position =
				UDim2.fromOffset(
					3,
					23
				),
	
			Size =
				UDim2.new(
					1,
					-6,
					0,
					17
				),
	
			BackgroundTransparency = 1,
	
			Text = Description,
	
			TextColor3 =
				Theme.SubText,
	
			TextSize = 9,
	
			Font =
				Enum.Font.GothamMedium,
	
			TextXAlignment =
				Enum.TextXAlignment.Left,
	
			Parent = Container,
		})
	
		return Container
	end
	
	--==================================================
	-- CARD
	--==================================================
	
	local function CreateCard(
		Page,
		Height
	)
	
		local Card = Create("Frame", {
			Size =
				UDim2.new(
					1,
					-4,
					0,
					Height
				),
	
			BackgroundColor3 =
				Theme.Surface,
	
			BorderSizePixel = 0,
	
			Parent = Page,
		})
	
		Corner(
			Card,
			16
		)
	
		Stroke(
			Card,
			Theme.Stroke,
			1,
			0.48
		)
	
		return Card
	end
	
	--==================================================
	-- TOGGLE
	--==================================================
	
	local function CreateToggle(
		Page,
		Title,
		Description,
		SettingName
	)
	
		local Card =
			CreateCard(
				Page,
				72
			)
	
		local TitleLabel =
			Create("TextLabel", {
				Position =
					UDim2.fromOffset(
						17,
						12
					),
	
				Size =
					UDim2.new(
						1,
						-110,
						0,
						21
					),
	
				BackgroundTransparency = 1,
	
				Text = Title,
	
				TextColor3 =
					Theme.Text,
	
				TextSize = 13,
	
				Font =
					Enum.Font.GothamBold,
	
				TextXAlignment =
					Enum.TextXAlignment.Left,
	
				Parent = Card,
			})
	
		local DescLabel =
			Create("TextLabel", {
				Position =
					UDim2.fromOffset(
						17,
						35
					),
	
				Size =
					UDim2.new(
						1,
						-110,
						0,
						17
					),
	
				BackgroundTransparency = 1,
	
				Text = Description,
	
				TextColor3 =
					Theme.SubText,
	
				TextSize = 9,
	
				Font =
					Enum.Font.GothamMedium,
	
				TextXAlignment =
					Enum.TextXAlignment.Left,
	
				Parent = Card,
			})
	
		local Toggle =
			Create("TextButton", {
				AnchorPoint =
					Vector2.new(
						1,
						0.5
					),
	
				Position =
					UDim2.new(
						1,
						-18,
						0.5,
						0
					),
	
				Size =
					UDim2.fromOffset(
						50,
						27
					),
	
				BackgroundColor3 =
					Settings[SettingName]
						and Theme.Purple
						or Theme.ToggleOff,
	
				Text = "",
	
				AutoButtonColor = false,
	
				Parent = Card,
			})
	
		Corner(
			Toggle,
			99
		)
	
		local ToggleGradient =
			Gradient(
				Toggle,
				Theme.Pink,
				Theme.Purple,
				0
			)
	
		ToggleGradient.Enabled =
			Settings[SettingName]
	
		local Knob =
			Create("Frame", {
				Size =
					UDim2.fromOffset(
						21,
						21
					),
	
				Position =
					Settings[SettingName]
						and UDim2.new(
							1,
							-24,
							0.5,
							-10.5
						)
						or UDim2.new(
							0,
							3,
							0.5,
							-10.5
						),
	
				BackgroundColor3 =
					Color3.new(
						1,
						1,
						1
					),
	
				BorderSizePixel = 0,
	
				Parent = Toggle,
			})
	
		Corner(
			Knob,
			99
		)
	
		local function Update()
			local Enabled =
				Settings[SettingName]
	
			ToggleGradient.Enabled =
				Enabled
	
			Tween(
				Toggle,
				0.18,
				{
					BackgroundColor3 =
						Enabled
							and Theme.Purple
							or Theme.ToggleOff
				}
			)
	
			Tween(
				Knob,
				0.18,
				{
					Position =
						Enabled
							and UDim2.new(
								1,
								-24,
								0.5,
								-10.5
							)
							or UDim2.new(
								0,
								3,
								0.5,
								-10.5
							)
				}
			)
		end
	
		Toggle.MouseButton1Click:Connect(
			function()
				Settings[SettingName] =
					not Settings[SettingName]
	
				Update()
			end
		)
	
		Card.MouseEnter:Connect(
			function()
				Tween(
					Card,
					0.15,
					{
						BackgroundColor3 =
							Theme.SurfaceHover
					}
				)
			end
		)
	
		Card.MouseLeave:Connect(
			function()
				Tween(
					Card,
					0.15,
					{
						BackgroundColor3 =
							Theme.Surface
					}
				)
			end
		)
	
		return Card
	end
	
	--==================================================
	-- SLIDER
	--==================================================
	
	local function CreateSlider(
		Page,
		Title,
		Description,
		SettingName,
		MinValue,
		MaxValue,
		Decimals,
		Suffix
	)
	
		local Card =
			CreateCard(
				Page,
				91
			)
	
		local TitleLabel =
			Create("TextLabel", {
				Position =
					UDim2.fromOffset(
						17,
						11
					),
	
				Size =
					UDim2.new(
						1,
						-110,
						0,
						21
					),
	
				BackgroundTransparency = 1,
	
				Text = Title,
	
				TextColor3 =
					Theme.Text,
	
				TextSize = 13,
	
				Font =
					Enum.Font.GothamBold,
	
				TextXAlignment =
					Enum.TextXAlignment.Left,
	
				Parent = Card,
			})
	
		local ValueLabel =
			Create("TextLabel", {
				AnchorPoint =
					Vector2.new(
						1,
						0
					),
	
				Position =
					UDim2.new(
						1,
						-17,
						0,
						11
					),
	
				Size =
					UDim2.fromOffset(
						95,
						21
					),
	
				BackgroundTransparency = 1,
	
				TextColor3 =
					Theme.PurpleLight,
	
				TextSize = 11,
	
				Font =
					Enum.Font.GothamBold,
	
				TextXAlignment =
					Enum.TextXAlignment.Right,
	
				Parent = Card,
			})
	
		local Desc =
			Create("TextLabel", {
				Position =
					UDim2.fromOffset(
						17,
						34
					),
	
				Size =
					UDim2.new(
						1,
						-34,
						0,
						16
					),
	
				BackgroundTransparency = 1,
	
				Text = Description,
	
				TextColor3 =
					Theme.SubText,
	
				TextSize = 9,
	
				Font =
					Enum.Font.GothamMedium,
	
				TextXAlignment =
					Enum.TextXAlignment.Left,
	
				Parent = Card,
			})
	
		local Bar =
			Create("Frame", {
				Position =
					UDim2.fromOffset(
						17,
						64
					),
	
				Size =
					UDim2.new(
						1,
						-34,
						0,
						7
					),
	
				BackgroundColor3 =
					Theme.ToggleOff,
	
				BorderSizePixel = 0,
	
				Parent = Card,
			})
	
		Corner(
			Bar,
			99
		)
	
		local Fill =
			Create("Frame", {
				Size =
					UDim2.fromScale(
						0,
						1
					),
	
				BackgroundColor3 =
					Theme.Purple,
	
				BorderSizePixel = 0,
	
				Parent = Bar,
			})
	
		Corner(
			Fill,
			99
		)
	
		Gradient(
			Fill,
			Theme.Pink,
			Theme.Purple,
			0
		)
	
		local Knob =
			Create("Frame", {
				AnchorPoint =
					Vector2.new(
						0.5,
						0.5
					),
	
				Position =
					UDim2.fromScale(
						0,
						0.5
					),
	
				Size =
					UDim2.fromOffset(
						17,
						17
					),
	
				BackgroundColor3 =
					Color3.new(
						1,
						1,
						1
					),
	
				BorderSizePixel = 0,
	
				Parent = Bar,
			})
	
		Corner(
			Knob,
			99
		)
	
		Stroke(
			Knob,
			Theme.Purple,
			2,
			0.2
		)
	
		local Active = false
	
		local function Round(Value)
			if Decimals == 0 then
				return math.floor(
					Value + 0.5
				)
			end
	
			local Multiplier =
				10 ^ Decimals
	
			return math.floor(
				Value
					* Multiplier
					+ 0.5
			) / Multiplier
		end
	
		local function SetPercentage(
			Percentage
		)
	
			Percentage =
				math.clamp(
					Percentage,
					0,
					1
				)
	
			local Value =
				MinValue
				+
				(
					MaxValue
					- MinValue
				)
				* Percentage
	
			Value =
				Round(
					Value
				)
	
			Settings[SettingName] =
				Value
	
			ValueLabel.Text =
				tostring(
					Value
				)
				..
				(
					Suffix
					or ""
				)
	
			Fill.Size =
				UDim2.fromScale(
					Percentage,
					1
				)
	
			Knob.Position =
				UDim2.fromScale(
					Percentage,
					0.5
				)
		end
	
		local function UpdateFromMouse()
			if Bar.AbsoluteSize.X <= 0 then
				return
			end
	
			local Mouse =
				UserInputService:GetMouseLocation()
	
			local Percentage =
				(
					Mouse.X
					-
					Bar.AbsolutePosition.X
				)
				/
				Bar.AbsoluteSize.X
	
			SetPercentage(
				Percentage
			)
		end
	
		Bar.InputBegan:Connect(
			function(Input)
				if
					Input.UserInputType
					==
					Enum.UserInputType.MouseButton1
				then
					Active = true
	
					UpdateFromMouse()
				end
			end
		)
	
		UserInputService.InputChanged:Connect(
			function(Input)
				if not Active then
					return
				end
	
				if
					Input.UserInputType
					==
					Enum.UserInputType.MouseMovement
				then
					UpdateFromMouse()
				end
			end
		)
	
		UserInputService.InputEnded:Connect(
			function(Input)
				if
					Input.UserInputType
					==
					Enum.UserInputType.MouseButton1
				then
					Active = false
				end
			end
		)
	
		task.defer(
			function()
				SetPercentage(
					(
						Settings[SettingName]
						-
						MinValue
					)
					/
					(
						MaxValue
						-
						MinValue
					)
				)
			end
		)
	
		return Card
	end

	return {
		CreateSection = CreateSection,
		CreateToggle = CreateToggle,
		CreateSlider = CreateSlider,
	}
end

return Controls
