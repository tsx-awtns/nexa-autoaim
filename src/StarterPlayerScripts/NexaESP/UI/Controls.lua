local Controls = {}

function Controls.create(Context, Settings, Theme, Primitives, OnSettingChanged)
	local Create = Primitives.Create
	local Corner = Primitives.Corner
	local Stroke = Primitives.Stroke
	local Gradient = Primitives.Gradient
	local Tween = Primitives.Tween
	local Scale = Primitives.Scale
	local UserInputService = Context.UserInputService

	local Connections = {}
	local LayoutOrders = setmetatable({}, { __mode = "k" })
	local Alive = true

	local function Track(Connection)
		table.insert(Connections, Connection)
		return Connection
	end

	local function NextLayoutOrder(Parent)
		local Order = (LayoutOrders[Parent] or 0) + 1
		LayoutOrders[Parent] = Order
		return Order
	end

	local function Notify(SettingName, Value)
		if OnSettingChanged then
			OnSettingChanged(SettingName, Value)
		end
	end

	local function CreateText(Parent, Properties)
		Properties.BackgroundTransparency = 1
		Properties.BorderSizePixel = 0
		Properties.ZIndex = Properties.ZIndex or 3
		Properties.Parent = Parent
		return Create("TextLabel", Properties)
	end

	local function AddCardChrome(Card, AccentColor)
		Corner(Card, 16)
		local CardStroke = Stroke(Card, Theme.StrokeSoft, 1, 0.34)
		Gradient(Card, Theme.Glass, Theme.Surface, 110, Theme.Surface2)

		local Accent = Create("Frame", {
			Name = "AccentLine",
			Position = UDim2.fromOffset(14, 0),
			Size = UDim2.new(1, -28, 0, 2),
			BackgroundColor3 = AccentColor or Theme.Purple,
			BackgroundTransparency = 0.1,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = Card,
		})
		Corner(Accent, 99)
		Gradient(Accent, Theme.Peach, Theme.Lavender, 0, AccentColor or Theme.Purple)

		local CardScale = Scale(Card, 1)
		Track(Card.MouseEnter:Connect(function()
			if not Alive then
				return
			end

			Tween(Card, 0.16, {
				BackgroundColor3 = Theme.SurfaceHover,
				BackgroundTransparency = 0.015,
			})
			Tween(CardStroke, 0.16, {
				Color = Theme.PurpleLight,
				Transparency = 0.08,
			})
			Tween(CardScale, 0.16, {
				Scale = 1.008,
			})
		end))

		Track(Card.MouseLeave:Connect(function()
			if not Alive then
				return
			end

			Tween(Card, 0.16, {
				BackgroundColor3 = Theme.Surface,
				BackgroundTransparency = 0.055,
			})
			Tween(CardStroke, 0.16, {
				Color = Theme.StrokeSoft,
				Transparency = 0.34,
			})
			Tween(CardScale, 0.16, {
				Scale = 1,
			})
		end))

		return Card
	end

	local function CreateCard(Parent, Size, Position, Name, AccentColor)
		local Properties = {
			Name = Name or "ControlCard",
			BackgroundColor3 = Theme.Surface,
			BackgroundTransparency = 0.055,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Active = true,
			Size = Size,
			Parent = Parent,
		}

		if Position then
			Properties.Position = Position
		else
			Properties.LayoutOrder = NextLayoutOrder(Parent)
		end

		return AddCardChrome(Create("Frame", Properties), AccentColor)
	end

	local function AddHitArea(Card, Callback)
		local HitArea = Create("TextButton", {
			Name = "HitArea",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			Active = true,
			ZIndex = 1,
			Parent = Card,
		})

		Track(HitArea.Activated:Connect(function()
			if Alive then
				Callback()
			end
		end))

		return HitArea
	end

	local function CreateSection(Page, Title, Description)
		local Section = Create("Frame", {
			Name = "SectionHeader",
			Size = UDim2.new(1, -8, 0, 42),
			BackgroundTransparency = 1,
			LayoutOrder = NextLayoutOrder(Page),
			Parent = Page,
		})

		local Marker = Create("Frame", {
			Position = UDim2.fromOffset(2, 8),
			Size = UDim2.fromOffset(5, 24),
			BackgroundColor3 = Theme.Purple,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = Section,
		})
		Corner(Marker, 99)
		Gradient(Marker, Theme.Peach, Theme.Lavender, 90, Theme.Purple)

		CreateText(Section, {
			Position = UDim2.fromOffset(16, 3),
			Size = UDim2.new(1, -20, 0, 18),
			Text = Title,
			TextColor3 = Theme.Text,
			TextSize = 13,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
		})

		CreateText(Section, {
			Position = UDim2.fromOffset(16, 21),
			Size = UDim2.new(1, -20, 0, 14),
			Text = Description,
			TextColor3 = Theme.SubText,
			TextSize = 9,
			Font = Enum.Font.GothamMedium,
			TextXAlignment = Enum.TextXAlignment.Left,
		})

		return Section
	end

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
				StateLabel.Text = Value and "AN" or "AUS"
				Tween(StateLabel, 0.18, {
					TextColor3 = Value and Theme.Purple or Theme.Muted,
				})
			end

			if not Silent then
				Notify(SettingName, Value)
			end
		end

		Track(Switch.Activated:Connect(function()
			if Alive then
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
			if not Alive then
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
			if Alive and not Dragging then
				Tween(KnobScale, 0.12, { Scale = 1.08 })
			end
		end))

		Track(Bar.MouseLeave:Connect(function()
			if Alive and not Dragging then
				Tween(KnobScale, 0.12, { Scale = 1 })
			end
		end))

		Track(UserInputService.InputChanged:Connect(function(Input)
			if not Alive or not Dragging then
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
				if Alive then
					Tween(KnobScale, 0.12, { Scale = 1 })
				end
			end
		end))

		task.defer(function()
			if not Alive then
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

	local function Destroy()
		if not Alive then
			return
		end

		Alive = false
		for _, Connection in ipairs(Connections) do
			Connection:Disconnect()
		end
		table.clear(Connections)
		table.clear(LayoutOrders)
	end

	return {
		CreateSection = CreateSection,
		CreateToggle = CreateToggle,
		CreateToggleGrid = CreateToggleGrid,
		CreateSlider = CreateSlider,
		CreateSliderGrid = CreateSliderGrid,
		Destroy = Destroy,
	}
end

return Controls
