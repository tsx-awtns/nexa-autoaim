-- Toggle, slider and select controls.  The shared visual helpers and lifetime
-- are supplied by ControlsBase so every event is still owned by one deck.
local ControlsInteractive = {}

function ControlsInteractive.create(Base, Settings)
	local Create = Base.Create
	local Corner = Base.Corner
	local Stroke = Base.Stroke
	local Gradient = Base.Gradient
	local Tween = Base.Tween
	local Scale = Base.Scale
	local T = Base.T
	local Track = Base.Track
	local IsAlive = Base.IsAlive
	local Notify = Base.Notify
	local CreateText = Base.CreateText
	local CreateCard = Base.CreateCard
	local AddHitArea = Base.AddHitArea
	local NextLayoutOrder = Base.NextLayoutOrder
	local Theme = Base.Theme
	local UserInputService = Base.Context.UserInputService

	local function AddSwitch(Parent, SettingName, Position, AnchorPoint, StateLabel)
		local Switch = Create("TextButton", {
			Name = SettingName .. "Switch",
			AnchorPoint = AnchorPoint or Vector2.new(1, 0.5),
			Position = Position,
			Size = UDim2.fromOffset(52, 28),
			BackgroundColor3 = Theme.ToggleOff,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			Active = true,
			ZIndex = 5,
			Parent = Parent,
		})
		Corner(Switch, 99)
		local SwitchStroke = Stroke(Switch, Theme.StrokeSoft, 1, 0.16)
		local SwitchGradient = Gradient(Switch, Theme.Pink, Theme.Lavender, 0, Theme.Purple)

		local SwitchScale = Scale(Switch, 1)
		local KnobHalo = Create("Frame", {
			Name = "KnobHalo",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, 15, 0.5, 1),
			Size = UDim2.fromOffset(23, 23),
			BackgroundColor3 = Theme.PurpleLight,
			BackgroundTransparency = 0.56,
			BorderSizePixel = 0,
			ZIndex = 6,
			Parent = Switch,
		})
		Corner(KnobHalo, 99)

		local Knob = Create("Frame", {
			Name = "Knob",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, 15, 0.5, 0),
			Size = UDim2.fromOffset(22, 22),
			BackgroundColor3 = Theme.Canvas,
			BorderSizePixel = 0,
			ZIndex = 7,
			Parent = Switch,
		})
		Corner(Knob, 99)
		local KnobStroke = Stroke(Knob, Theme.StrokeSoft, 1, 0.25)

		local function SetState(Value, Silent)
			Value = Value == true
			Settings[SettingName] = Value
			SwitchGradient.Enabled = Value

			Tween(Switch, 0.18, {
				BackgroundColor3 = Value and Theme.Purple or Theme.ToggleOff,
			})
			Tween(SwitchStroke, 0.18, {
				Color = Value and Theme.PurpleLight or Theme.StrokeSoft,
				Transparency = Value and 0.02 or 0.16,
			})
			Tween(Knob, 0.18, {
				Position = UDim2.new(Value and 1 or 0, Value and -15 or 15, 0.5, 0),
				BackgroundColor3 = Theme.Canvas,
			})
			Tween(KnobHalo, 0.18, {
				Position = UDim2.new(Value and 1 or 0, Value and -15 or 15, 0.5, 1),
				BackgroundTransparency = Value and 0.3 or 0.56,
			})
			Tween(KnobStroke, 0.18, {
				Color = Value and Theme.PurpleLight or Theme.StrokeSoft,
			})

			if StateLabel then
				StateLabel.Text = Value and T("common.enabled", "ON") or T("common.disabled", "OFF")
				Tween(StateLabel, 0.18, {
					TextColor3 = Value and Theme.Purple or Theme.Muted,
				})
			end

			if not Silent then
				Notify(SettingName, Value)
			end
		end

		Track(Switch.Activated:Connect(function()
			if IsAlive() then
				SetState(not Settings[SettingName])
			end
		end))

		Track(Switch.InputBegan:Connect(function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1
				or Input.UserInputType == Enum.UserInputType.Touch then
				Tween(SwitchScale, 0.1, { Scale = 0.92 })
			end
		end))

		Track(Switch.InputEnded:Connect(function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1
				or Input.UserInputType == Enum.UserInputType.Touch then
				Tween(SwitchScale, 0.14, { Scale = 1 })
			end
		end))

		SetState(Settings[SettingName], true)
		return Switch, SetState
	end

	local function CreateToggle(Page, Title, Description, SettingName)
		local Card = CreateCard(Page, UDim2.new(1, -8, 0, 84), nil, "PrimaryToggle", Theme.Purple)

		CreateText(Card, {
			Position = UDim2.fromOffset(18, 14),
			Size = UDim2.new(1, -164, 0, 19),
			Text = Title,
			TextColor3 = Theme.Text,
			TextSize = 14,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
		})

		CreateText(Card, {
			Position = UDim2.fromOffset(18, 36),
			Size = UDim2.new(1, -164, 0, 30),
			Text = Description,
			TextColor3 = Theme.SubText,
			TextSize = 9,
			Font = Enum.Font.GothamMedium,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
		})

		local StateLabel = CreateText(Card, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -80, 0.5, 0),
			Size = UDim2.fromOffset(34, 16),
			Text = "",
			TextColor3 = Theme.Muted,
			TextSize = 8,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 5,
		})

		local _, SetState = AddSwitch(Card, SettingName, UDim2.new(1, -18, 0.5, 0), nil, StateLabel)
		AddHitArea(Card, function()
			SetState(not Settings[SettingName])
		end)

		return Card
	end

	local function CreateToggleTile(Parent, Item, Index, Count)
		local Gap = 8
		local WidthOffset = -Gap * (Count - 1) / Count
		local PositionOffset = (Index - 1) * Gap / Count
		local AccentColor = Index % 2 == 0 and Theme.Pink or Theme.Purple
		local Tile = CreateCard(
			Parent,
			UDim2.new(1 / Count, WidthOffset, 1, 0),
			UDim2.new((Index - 1) / Count, PositionOffset, 0, 0),
			"ToggleTile",
			AccentColor
		)

		local Marker = Create("Frame", {
			Position = UDim2.fromOffset(16, 15),
			Size = UDim2.fromOffset(7, 7),
			BackgroundColor3 = AccentColor,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = Tile,
		})
		Corner(Marker, 99)

		CreateText(Tile, {
			Position = UDim2.fromOffset(29, 10),
			Size = UDim2.new(1, -42, 0, 23),
			Text = Item.Title,
			TextColor3 = Theme.Text,
			TextSize = 12,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
		})

		CreateText(Tile, {
			Position = UDim2.fromOffset(16, 35),
			Size = UDim2.new(1, -32, 0, 29),
			Text = Item.Description,
			TextColor3 = Theme.SubText,
			TextSize = 8,
			Font = Enum.Font.GothamMedium,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
		})

		local StateLabel = CreateText(Tile, {
			Position = UDim2.fromOffset(16, 78),
			Size = UDim2.fromOffset(28, 14),
			Text = "",
			TextColor3 = Theme.Muted,
			TextSize = 8,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 5,
		})

		local _, SetState = AddSwitch(Tile, Item.Setting, UDim2.new(1, -15, 1, -14), Vector2.new(1, 1), StateLabel)
		AddHitArea(Tile, function()
			SetState(not Settings[Item.Setting])
		end)

		return Tile
	end

	local function CreateToggleGrid(Page, Items)
		local Grid = Create("Frame", {
			Name = "ToggleGrid",
			Size = UDim2.new(1, -8, 0, 106),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = NextLayoutOrder(Page),
			Parent = Page,
		})

		for Index, Item in ipairs(Items) do
			CreateToggleTile(Grid, Item, Index, #Items)
		end

		return Grid
	end

	local function AddSlider(Card, Config)
		local Title = Config.Title
		local Description = Config.Description
		local SettingName = Config.Setting
		local MinValue = Config.Min
		local MaxValue = Config.Max
		local Decimals = Config.Decimals or 0
		local Suffix = Config.Suffix or ""

		CreateText(Card, {
			Position = UDim2.fromOffset(18, 14),
			Size = UDim2.new(1, -138, 0, 19),
			Text = Title,
			TextColor3 = Theme.Text,
			TextSize = 13,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
		})

		local ValuePill = Create("Frame", {
			Name = "ValuePill",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -16, 0, 12),
			Size = UDim2.fromOffset(96, 25),
			BackgroundColor3 = Theme.Surface2,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = Card,
		})
		Corner(ValuePill, 9)
		Stroke(ValuePill, Theme.PurpleLight, 1, 0.28)
		Gradient(ValuePill, Theme.Glass, Theme.Surface2, 0, Theme.Lavender)

		local ValueLabel = CreateText(ValuePill, {
			Size = UDim2.fromScale(1, 1),
			TextColor3 = Theme.Purple,
			TextSize = 9,
			Font = Enum.Font.GothamBold,
			ZIndex = 4,
		})

		CreateText(Card, {
			Position = UDim2.fromOffset(18, 38),
			Size = UDim2.new(1, -36, 0, 24),
			Text = Description,
			TextColor3 = Theme.SubText,
			TextSize = 8,
			Font = Enum.Font.GothamMedium,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
		})

		local Bar = Create("TextButton", {
			Name = "SliderTrack",
			Position = UDim2.fromOffset(18, 78),
			Size = UDim2.new(1, -36, 0, 10),
			BackgroundColor3 = Theme.ToggleOff,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			Active = true,
			ZIndex = 4,
			Parent = Card,
		})
		Corner(Bar, 99)
		Stroke(Bar, Theme.StrokeSoft, 1, 0.16)

		local Fill = Create("Frame", {
			Name = "SliderFill",
			Size = UDim2.fromScale(0, 1),
			BackgroundColor3 = Theme.Purple,
			BorderSizePixel = 0,
			ZIndex = 5,
			Parent = Bar,
		})
		Corner(Fill, 99)
		Gradient(Fill, Theme.Pink, Theme.Lavender, 0, Theme.Purple)

		local KnobHalo = Create("Frame", {
			Name = "SliderHalo",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(23, 23),
			BackgroundColor3 = Theme.PurpleLight,
			BackgroundTransparency = 0.48,
			BorderSizePixel = 0,
			ZIndex = 6,
			Parent = Bar,
		})
		Corner(KnobHalo, 99)

		local Knob = Create("Frame", {
			Name = "SliderKnob",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(17, 17),
			BackgroundColor3 = Theme.Canvas,
			BorderSizePixel = 0,
			ZIndex = 7,
			Parent = Bar,
		})
		Corner(Knob, 99)
		Stroke(Knob, Theme.Purple, 2, 0.1)
		local KnobScale = Scale(Knob, 1)

		CreateText(Card, {
			Position = UDim2.fromOffset(18, 93),
			Size = UDim2.fromOffset(70, 12),
			Text = tostring(MinValue),
			TextColor3 = Theme.Muted,
			TextSize = 7,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
		})

		CreateText(Card, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -18, 0, 93),
			Size = UDim2.fromOffset(70, 12),
			Text = tostring(MaxValue),
			TextColor3 = Theme.Muted,
			TextSize = 7,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Right,
		})

		local Dragging = false

		local function Round(Value)
			if Decimals == 0 then
				return math.floor(Value + 0.5)
			end

			local Multiplier = 10 ^ Decimals
			return math.floor(Value * Multiplier + 0.5) / Multiplier
		end

		local function FormatValue(Value)
			if Decimals > 0 then
				return string.format("%." .. tostring(Decimals) .. "f", Value) .. Suffix
			end

			return tostring(Value) .. Suffix
		end

		local function SetPercentage(Percentage, Silent)
			Percentage = math.clamp(Percentage, 0, 1)
			local Value = Round(MinValue + (MaxValue - MinValue) * Percentage)
			local AppliedPercentage = MaxValue == MinValue and 0 or (Value - MinValue) / (MaxValue - MinValue)

			Settings[SettingName] = Value
			ValueLabel.Text = FormatValue(Value)
			Fill.Size = UDim2.fromScale(AppliedPercentage, 1)
			Knob.Position = UDim2.fromScale(AppliedPercentage, 0.5)
			KnobHalo.Position = UDim2.new(AppliedPercentage, 0, 0.5, 1)

			if not Silent then
				Notify(SettingName, Value)
			end
		end

		local function UpdateFromPosition(Position)
			if Bar.AbsoluteSize.X <= 0 then
				return
			end

			local Percentage = (Position.X - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X
			SetPercentage(Percentage)
		end

		Track(Bar.InputBegan:Connect(function(Input)
			if not IsAlive() then
				return
			end

			if Input.UserInputType == Enum.UserInputType.MouseButton1
				or Input.UserInputType == Enum.UserInputType.Touch then
				Dragging = true
				Tween(KnobScale, 0.12, { Scale = 1.12 })
				UpdateFromPosition(Input.Position)
			end
		end))

		Track(Bar.MouseEnter:Connect(function()
			if IsAlive() and not Dragging then
				Tween(KnobScale, 0.12, { Scale = 1.08 })
			end
		end))

		Track(Bar.MouseLeave:Connect(function()
			if IsAlive() and not Dragging then
				Tween(KnobScale, 0.12, { Scale = 1 })
			end
		end))

		Track(UserInputService.InputChanged:Connect(function(Input)
			if not IsAlive() or not Dragging then
				return
			end

			if Input.UserInputType == Enum.UserInputType.MouseMovement
				or Input.UserInputType == Enum.UserInputType.Touch then
				UpdateFromPosition(Input.Position)
			end
		end))

		Track(UserInputService.InputEnded:Connect(function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1
				or Input.UserInputType == Enum.UserInputType.Touch then
				Dragging = false
				if IsAlive() then
					Tween(KnobScale, 0.12, { Scale = 1 })
				end
			end
		end))

		task.defer(function()
			if not IsAlive() then
				return
			end

			local InitialValue = tonumber(Settings[SettingName]) or MinValue
			local InitialPercentage = MaxValue == MinValue and 0 or (InitialValue - MinValue) / (MaxValue - MinValue)
			SetPercentage(InitialPercentage, true)
		end)

		return Card
	end

	local function CreateSlider(Page, Title, Description, SettingName, MinValue, MaxValue, Decimals, Suffix)
		local Card = CreateCard(Page, UDim2.new(1, -8, 0, 112), nil, "SliderCard", Theme.Pink)
		return AddSlider(Card, {
			Title = Title,
			Description = Description,
			Setting = SettingName,
			Min = MinValue,
			Max = MaxValue,
			Decimals = Decimals,
			Suffix = Suffix,
		})
	end

	local function CreateSliderGrid(Page, Items)
		local Grid = Create("Frame", {
			Name = "SliderGrid",
			Size = UDim2.new(1, -8, 0, 112),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = NextLayoutOrder(Page),
			Parent = Page,
		})

		local Count = #Items
		local Gap = 8
		local WidthOffset = -Gap * (Count - 1) / Count

		for Index, Item in ipairs(Items) do
			local PositionOffset = (Index - 1) * Gap / Count
			local Card = CreateCard(
				Grid,
				UDim2.new(1 / Count, WidthOffset, 1, 0),
				UDim2.new((Index - 1) / Count, PositionOffset, 0, 0),
				"SliderTile",
				Index % 2 == 0 and Theme.Pink or Theme.Purple
			)
			AddSlider(Card, Item)
		end

		return Grid
	end

	local function CreateSelect(Page, Title, Description, Value, Options, Callback)
		Options = type(Options) == "table" and Options or {}

		local BaseHeight = 88
		local OptionHeight = 32
		local Gap = 5
		local Card = CreateCard(Page, UDim2.new(1, -8, 0, BaseHeight), nil, "SelectCard", Theme.Blue)
		local SelectedValue = Value
		local IsOpen = false
		local TransitionId = 0

		CreateText(Card, {
			Position = UDim2.fromOffset(18, 13),
			Size = UDim2.new(1, -36, 0, 18),
			Text = type(Title) == "string" and Title or "Select",
			TextColor3 = Theme.Text,
			TextSize = 13,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
		})

		CreateText(Card, {
			Position = UDim2.fromOffset(18, 33),
			Size = UDim2.new(1, -36, 0, 16),
			Text = type(Description) == "string" and Description or "Choose an option.",
			TextColor3 = Theme.SubText,
			TextSize = 8,
			Font = Enum.Font.GothamMedium,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
		})

		local SelectedButton = Create("TextButton", {
			Name = "SelectedValue",
			Position = UDim2.fromOffset(18, 55),
			Size = UDim2.new(1, -36, 0, 24),
			BackgroundColor3 = Theme.Surface2,
			BackgroundTransparency = 0.04,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			Active = true,
			ZIndex = 5,
			Parent = Card,
		})
		Corner(SelectedButton, 9)
		local SelectedStroke = Stroke(SelectedButton, Theme.StrokeSoft, 1, 0.28)

		local ValueLabel = CreateText(SelectedButton, {
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -31, 1, 0),
			Text = "",
			TextColor3 = Theme.Purple,
			TextSize = 9,
			Font = Enum.Font.GothamBold,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 6,
		})

		local Chevron = CreateText(SelectedButton, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -10, 0.5, 0),
			Size = UDim2.fromOffset(14, 14),
			Text = "v",
			TextColor3 = Theme.Purple,
			TextSize = 11,
			Font = Enum.Font.GothamBold,
			ZIndex = 6,
		})

		local OptionList = Create("Frame", {
			Name = "Options",
			Position = UDim2.fromOffset(18, 84),
			Size = UDim2.new(1, -36, 0, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 7,
			Parent = Card,
		})

		local function GetOptionValue(Option)
			if type(Option) == "table" then
				return Option.Value ~= nil and Option.Value or (Option.Key ~= nil and Option.Key or Option.Label)
			end

			return Option
		end

		local function GetOptionLabel(Option)
			if type(Option) == "table" then
				return tostring(Option.Label or Option.Text or Option.Value or Option.Key or "Option")
			end

			return tostring(Option or "Option")
		end

		local function GetLabelForValue(Candidate)
			for _, Option in ipairs(Options) do
				if GetOptionValue(Option) == Candidate then
					return GetOptionLabel(Option)
				end
			end

			return tostring(Candidate or "Select")
		end

		local function SetOpen(Open)
			Open = Open == true and #Options > 0

			if IsOpen == Open then
				return
			end

			IsOpen = Open
			TransitionId = TransitionId + 1
			local CurrentTransition = TransitionId
			local OptionsHeight = #Options * OptionHeight + math.max(#Options - 1, 0) * Gap
			Chevron.Text = Open and "^" or "v"

			if Open then
				OptionList.Visible = true
			end

			Tween(Card, 0.18, {
				Size = UDim2.new(1, -8, 0, Open and (BaseHeight + 6 + OptionsHeight) or BaseHeight),
			})
			Tween(SelectedStroke, 0.18, {
				Color = Open and Theme.PurpleLight or Theme.StrokeSoft,
				Transparency = Open and 0.04 or 0.28,
			})

			if not Open then
				task.delay(0.19, function()
					if IsAlive() and not IsOpen and TransitionId == CurrentTransition then
						OptionList.Visible = false
					end
				end)
			end
		end

		local function SetValue(NewValue, Silent)
			SelectedValue = NewValue
			ValueLabel.Text = GetLabelForValue(NewValue)

			if not Silent and type(Callback) == "function" then
				Callback(NewValue)
			end
		end

		for Index, Option in ipairs(Options) do
			local OptionValue = GetOptionValue(Option)
			local Button = Create("TextButton", {
				Name = "Option" .. tostring(Index),
				Position = UDim2.fromOffset(0, (Index - 1) * (OptionHeight + Gap)),
				Size = UDim2.new(1, 0, 0, OptionHeight),
				BackgroundColor3 = Theme.Glass,
				BackgroundTransparency = 0.02,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				Active = true,
				ZIndex = 8,
				Parent = OptionList,
			})
			Corner(Button, 9)
			local OptionStroke = Stroke(Button, Theme.StrokeSoft, 1, 0.42)

			local Dot = Create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 10, 0.5, 0),
				Size = UDim2.fromOffset(6, 6),
				BackgroundColor3 = Theme.Purple,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 9,
				Parent = Button,
			})
			Corner(Dot, 99)

			CreateText(Button, {
				Position = UDim2.fromOffset(24, 0),
				Size = UDim2.new(1, -34, 1, 0),
				Text = GetOptionLabel(Option),
				TextColor3 = Theme.Text,
				TextSize = 9,
				Font = Enum.Font.GothamBold,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 9,
			})

			Track(Button.MouseEnter:Connect(function()
				if IsAlive() then
					Tween(Button, 0.12, {
						BackgroundColor3 = Theme.SurfaceHover,
						BackgroundTransparency = 0,
					})
					Tween(OptionStroke, 0.12, {
						Color = Theme.PurpleLight,
						Transparency = 0.1,
					})
				end
			end))

			Track(Button.MouseLeave:Connect(function()
				if IsAlive() then
					Tween(Button, 0.12, {
						BackgroundColor3 = Theme.Glass,
						BackgroundTransparency = 0.02,
					})
					Tween(OptionStroke, 0.12, {
						Color = Theme.StrokeSoft,
						Transparency = 0.42,
					})
				end
			end))

			Track(Button.Activated:Connect(function()
				if not IsAlive() then
					return
				end

				SetValue(OptionValue)
				SetOpen(false)
			end))
		end

		Track(SelectedButton.Activated:Connect(function()
			if IsAlive() then
				SetOpen(not IsOpen)
			end
		end))

		SetValue(SelectedValue, true)

		return {
			Card = Card,
			GetValue = function()
				return SelectedValue
			end,
			SetValue = SetValue,
			Open = function()
				SetOpen(true)
			end,
			Close = function()
				SetOpen(false)
			end,
		}
	end

	return {
		CreateToggle = CreateToggle,
		CreateToggleGrid = CreateToggleGrid,
		CreateSlider = CreateSlider,
		CreateSliderGrid = CreateSliderGrid,
		CreateSelect = CreateSelect,
	}
end

return ControlsInteractive
