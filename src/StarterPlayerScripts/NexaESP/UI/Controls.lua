local Controls = {}

function Controls.create(Context, Settings, Theme, Primitives, OnSettingChanged, I18n)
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
	local ProfileAvatarReady = true

	local function T(Key, Fallback, Parameters)
		if type(I18n) ~= "table" then
			return Fallback
		end

		local Translate = I18n.t or I18n.Translate
		if type(Translate) ~= "function" then
			return Fallback
		end

		local Success, Result = pcall(Translate, I18n, Key, Parameters)
		if Success and type(Result) == "string" and Result ~= "" and Result ~= ("[" .. Key .. "]") then
			return Result
		end

		return Fallback
	end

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

	local function CreateWelcome(Page, Greeting, Subtitle)
		local Card = CreateCard(Page, UDim2.new(1, -8, 0, 96), nil, "WelcomeCard", Theme.Purple)

		local Orb = Create("Frame", {
			Name = "WelcomeOrb",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -20, 0.5, 0),
			Size = UDim2.fromOffset(58, 58),
			BackgroundColor3 = Theme.Lavender,
			BackgroundTransparency = 0.38,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 2,
			Parent = Card,
		})
		Corner(Orb, 99)
		Gradient(Orb, Theme.Peach, Theme.Lavender, 125, Theme.Purple)

		local InnerOrb = Create("Frame", {
			Name = "WelcomeOrbCore",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(27, 27),
			BackgroundColor3 = Theme.Canvas,
			BackgroundTransparency = 0.16,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 3,
			Parent = Orb,
		})
		Corner(InnerOrb, 99)
		Stroke(InnerOrb, Theme.Canvas, 1, 0.24)

		local Pill = Create("Frame", {
			Name = "WelcomePill",
			Position = UDim2.fromOffset(18, 16),
			Size = UDim2.fromOffset(76, 18),
			BackgroundColor3 = Theme.Surface2,
			BackgroundTransparency = 0.08,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = Card,
		})
		Corner(Pill, 99)
		Stroke(Pill, Theme.PurpleLight, 1, 0.36)

		CreateText(Pill, {
			Size = UDim2.fromScale(1, 1),
			Text = "NEXA HOME",
			TextColor3 = Theme.Purple,
			TextSize = 7,
			Font = Enum.Font.GothamBold,
		})

		CreateText(Card, {
			Position = UDim2.fromOffset(18, 39),
			Size = UDim2.new(1, -108, 0, 22),
			Text = type(Greeting) == "string" and Greeting or "Welcome",
			TextColor3 = Theme.Text,
			TextSize = 17,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
		})

		CreateText(Card, {
			Position = UDim2.fromOffset(18, 62),
			Size = UDim2.new(1, -108, 0, 18),
			Text = type(Subtitle) == "string" and Subtitle or "Your personal NEXA workspace is ready.",
			TextColor3 = Theme.SubText,
			TextSize = 9,
			Font = Enum.Font.GothamMedium,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
		})

		return Card
	end

	local function GetProfileValue(Profile, Keys, Fallback)
		for _, Key in ipairs(Keys) do
			local Candidate = Profile[Key]

			if Candidate ~= nil and Candidate ~= "" then
				return Candidate
			end
		end

		return Fallback
	end

	local function CreateProfile(Page, Profile)
		Profile = type(Profile) == "table" and Profile or {}
		ProfileAvatarReady = false
		local AvatarSettled = false

		local function SettleAvatar()
			if AvatarSettled then
				return
			end

			AvatarSettled = true
			ProfileAvatarReady = true
		end

		local Name = tostring(GetProfileValue(Profile, { "DisplayName", "Name", "Username" }, "Player"))
		local Handle = tostring(GetProfileValue(Profile, { "Handle", "Username", "Name" }, "Local player"))
		local Status = tostring(GetProfileValue(Profile, { "Status", "Subtitle", "Description" }, "Local session"))
		local Avatar = GetProfileValue(Profile, { "Avatar", "Image", "Thumbnail" }, nil)
		local UserId = GetProfileValue(Profile, { "UserId", "Id" }, nil)

		local Card = CreateCard(Page, UDim2.new(1, -8, 0, 116), nil, "ProfileCard", Theme.Pink)

		local AvatarMask = Create("CanvasGroup", {
			Name = "ProfileAvatar",
			Position = UDim2.fromOffset(18, 20),
			Size = UDim2.fromOffset(58, 58),
			BackgroundColor3 = Theme.Purple,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 3,
			Parent = Card,
		})
		Corner(AvatarMask, 99)
		Stroke(AvatarMask, Theme.Canvas, 2, 0.2)
		Gradient(AvatarMask, Theme.Peach, Theme.Lavender, 125, Theme.Purple)

		-- A ViewportFrame is an immediate, network-independent fallback.  It is
		-- intentionally isolated in a WorldModel so the cloned character can never
		-- affect the live character or the experience workspace.
		local AvatarViewport = Create("ViewportFrame", {
			Name = "AvatarViewport",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Ambient = Color3.fromRGB(184, 156, 226),
			LightColor = Color3.fromRGB(255, 241, 250),
			LightDirection = Vector3.new(-0.7, -0.8, -1),
			ImageTransparency = 0,
			Visible = false,
			Active = false,
			ZIndex = 4,
			Parent = AvatarMask,
		})
		Corner(AvatarViewport, 99)

		local AvatarWorld = Instance.new("WorldModel")
		AvatarWorld.Name = "AvatarWorld"
		AvatarWorld.Parent = AvatarViewport

		local AvatarCamera = Instance.new("Camera")
		AvatarCamera.Name = "AvatarCamera"
		AvatarCamera.FieldOfView = 30
		AvatarCamera.Parent = AvatarViewport
		AvatarViewport.CurrentCamera = AvatarCamera

		local AvatarImage = Create("ImageLabel", {
			Name = "AvatarImage",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = "",
			ImageTransparency = 1,
			ScaleType = Enum.ScaleType.Crop,
			Active = false,
			ZIndex = 5,
			Parent = AvatarMask,
		})
		Corner(AvatarImage, 99)

		local Initial = Name:sub(1, 1):upper()
		local InitialLabel = CreateText(AvatarMask, {
			Size = UDim2.fromScale(1, 1),
			Text = Initial ~= "" and Initial or "P",
			TextColor3 = Theme.Canvas,
			TextSize = 23,
			Font = Enum.Font.GothamBlack,
			Visible = true,
			ZIndex = 6,
		})

		local function IsUsableContent(Value)
			if type(Value) == "string" then
				return Value ~= ""
			end

			local Success, ValueType = pcall(typeof, Value)
			return Success and ValueType == "Content"
		end

		local function ContentKey(Value)
			if not IsUsableContent(Value) then
				return nil
			end

			if type(Value) == "string" then
				return Value
			end

			local Success, Result = pcall(tostring, Value)
			if Success and type(Result) == "string" and Result ~= "" then
				return Result
			end

			return "<native-content>"
		end

		local function AssignImageContent(ImageLabel, Content)
			if not ImageLabel or not IsUsableContent(Content) then
				return false
			end

			local ValueType = type(Content)
			if ValueType ~= "string" then
				local TypeOk, RobloxType = pcall(typeof, Content)
				if TypeOk and RobloxType == "Content" then
					local Assigned = pcall(function()
						ImageLabel.ImageContent = Content
					end)
					if Assigned then
						return true
					end
				end
			end

			local Key = ContentKey(Content)
			return Key ~= nil and pcall(function()
				ImageLabel.Image = Key
			end)
		end

		local function IsImageLoaded(ImageLabel)
			local Success, Loaded = pcall(function()
				return ImageLabel.IsLoaded
			end)
			return Success and Loaded == true
		end

		local function WaitForImage(ImageLabel, Timeout)
			local Deadline = os.clock() + Timeout
			while Alive and ImageLabel and ImageLabel.Parent and os.clock() < Deadline do
				if IsImageLoaded(ImageLabel) then
					return true
				end
				task.wait(0.05)
			end
			return Alive and ImageLabel and ImageLabel.Parent and IsImageLoaded(ImageLabel) or false
		end

		local ViewportGeneration = 0
		local function BuildViewportAvatar(Character)
			if not Alive or not AvatarViewport.Parent or typeof(Character) ~= "Instance" then
				return
			end

			ViewportGeneration = ViewportGeneration + 1
			local Generation = ViewportGeneration
			task.spawn(function()
				local WasArchivable
				pcall(function()
					WasArchivable = Character.Archivable
					Character.Archivable = true
				end)

				local Cloned, CharacterClone = pcall(function()
					return Character:Clone()
				end)

				if WasArchivable ~= nil then
					pcall(function()
						Character.Archivable = WasArchivable
					end)
				end

				if not Cloned or typeof(CharacterClone) ~= "Instance" then
					return
				end

				for _, Descendant in ipairs(CharacterClone:GetDescendants()) do
					if Descendant:IsA("BaseScript") or Descendant:IsA("ModuleScript") or Descendant:IsA("Sound") then
						Descendant:Destroy()
					elseif Descendant:IsA("BasePart") then
						Descendant.Anchored = true
						Descendant.CanCollide = false
						Descendant.CanTouch = false
						Descendant.CanQuery = false
						Descendant.LocalTransparencyModifier = 0
					elseif Descendant:IsA("Humanoid") then
						Descendant.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
					end
				end

				local Focus = CharacterClone:FindFirstChild("Head", true)
					or CharacterClone:FindFirstChild("UpperTorso", true)
					or CharacterClone:FindFirstChild("Torso", true)
				local RootPart = CharacterClone:FindFirstChild("HumanoidRootPart", true)
					or CharacterClone:FindFirstChild("UpperTorso", true)
					or CharacterClone:FindFirstChild("Torso", true)

				if not Focus or not Focus:IsA("BasePart") or not RootPart or not RootPart:IsA("BasePart") then
					CharacterClone:Destroy()
					return
				end

				CharacterClone:PivotTo(CFrame.new())
				Focus = CharacterClone:FindFirstChild(Focus.Name, true)
				RootPart = CharacterClone:FindFirstChild(RootPart.Name, true)
				if not Alive or not AvatarViewport.Parent or Generation ~= ViewportGeneration then
					CharacterClone:Destroy()
					return
				end

				AvatarWorld:ClearAllChildren()
				CharacterClone.Name = "ProfileAvatarBust"
				CharacterClone.Parent = AvatarWorld

				local Target = Focus.Position - Vector3.new(0, math.max(0.18, Focus.Size.Y * 0.28), 0)
				local Facing = RootPart.CFrame.LookVector
				local Distance = math.max(3.8, Focus.Size.Magnitude * 2.3)
				AvatarCamera.CFrame = CFrame.lookAt(Target + Facing * Distance, Target)
				AvatarViewport.CurrentCamera = AvatarCamera
				AvatarViewport.Visible = true

				-- One rendered frame is enough for the local WorldModel to be a truthful
				-- visual fallback for the startup readiness gate.
				task.wait()
				if Alive and AvatarViewport.Parent and Generation == ViewportGeneration then
					SettleAvatar()
				end
			end)
		end

		local LocalPlayer = Context.LocalPlayer
		if LocalPlayer then
			if LocalPlayer.Character then
				BuildViewportAvatar(LocalPlayer.Character)
			end
			table.insert(Connections, LocalPlayer.CharacterAdded:Connect(BuildViewportAvatar))
			table.insert(Connections, LocalPlayer.CharacterAppearanceLoaded:Connect(BuildViewportAvatar))
		end

		local ContentProvider = Context.ContentProvider
		if not ContentProvider then
			pcall(function()
				ContentProvider = game:GetService("ContentProvider")
			end)
		end

		local AvatarShown = false
		local AvatarCommitInProgress = false

		local function ProbeImage(Content, Timeout)
			if not Alive or AvatarShown or not IsUsableContent(Content) then
				return false
			end

			local Probe = Instance.new("ImageLabel")
			Probe.Name = "AvatarLoadProbe"
			Probe.Position = UDim2.fromOffset(-4, -4)
			Probe.Size = UDim2.fromOffset(1, 1)
			Probe.BackgroundTransparency = 1
			Probe.ImageTransparency = 1
			Probe.Visible = true
			Probe.Parent = AvatarMask

			if not AssignImageContent(Probe, Content) then
				Probe:Destroy()
				return false
			end

			if ContentProvider and type(ContentProvider.PreloadAsync) == "function" then
				task.spawn(function()
					pcall(function()
						ContentProvider:PreloadAsync({ Probe })
					end)
				end)
			end

			local Loaded = WaitForImage(Probe, Timeout)
			if Probe.Parent then
				Probe:Destroy()
			end
			return Loaded
		end

		local function CommitThumbnail(Content)
			while Alive and AvatarCommitInProgress and not AvatarShown do
				task.wait(0.03)
			end
			if not Alive or AvatarShown or not AvatarImage.Parent then
				return AvatarShown
			end

			AvatarCommitInProgress = true
			AvatarImage.ImageTransparency = 1
			pcall(function()
				AvatarImage.Image = ""
			end)
			task.wait()

			local Assigned = Alive and AvatarImage.Parent and AssignImageContent(AvatarImage, Content)
			local Loaded = Assigned and WaitForImage(AvatarImage, 2.5)
			if Loaded and Alive and AvatarImage.Parent then
				AvatarShown = true
				Tween(AvatarImage, 0.18, {
					ImageTransparency = 0,
				})
				Tween(InitialLabel, 0.12, {
					TextTransparency = 1,
				})
				task.delay(0.12, function()
					if Alive and InitialLabel.Parent and AvatarShown then
						InitialLabel.Visible = false
					end
				end)
				SettleAvatar()
			end

			AvatarCommitInProgress = false
			return AvatarShown
		end

		local function TryThumbnail(Content, Timeout)
			if ProbeImage(Content, Timeout) then
				return CommitThumbnail(Content)
			end
			return false
		end

		if IsUsableContent(Avatar) then
			task.spawn(function()
				TryThumbnail(Avatar, 2.8)
			end)
		end

		local Players = Context.Players
		local NumericUserId = tonumber(UserId)
		if Players and NumericUserId and NumericUserId > 0 then
			local FallbackUri = string.format(
				"rbxthumb://type=AvatarHeadShot&id=%d&w=100&h=100",
				NumericUserId
			)
			task.spawn(function()
				TryThumbnail(FallbackUri, 3)
			end)

			task.spawn(function()
				local AttemptsByContent = {}
				for Attempt = 1, 12 do
					if not Alive or not AvatarImage.Parent or AvatarShown then
						return
					end

					local Success, Content = pcall(function()
						return Players:GetUserThumbnailAsync(
							NumericUserId,
							Enum.ThumbnailType.HeadShot,
							Enum.ThumbnailSize.Size150x150
						)
					end)

					local Key = Success and ContentKey(Content) or nil
					if Key then
						local Seen = AttemptsByContent[Key] or 0
						if Seen < 2 then
							AttemptsByContent[Key] = Seen + 1
							if TryThumbnail(Content, 3.2) then
								return
							end
						end
					end

					if Attempt < 12 then
						task.wait(math.min(1.2, 0.2 + Attempt * 0.12))
					end
				end
			end)
		end

		CreateText(Card, {
			Position = UDim2.fromOffset(90, 18),
			Size = UDim2.new(1, -204, 0, 19),
			Text = Name,
			TextColor3 = Theme.Text,
			TextSize = 14,
			Font = Enum.Font.GothamBold,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
		})

		CreateText(Card, {
			Position = UDim2.fromOffset(90, 38),
			Size = UDim2.new(1, -204, 0, 14),
			Text = "@" .. Handle,
			TextColor3 = Theme.Purple,
			TextSize = 8,
			Font = Enum.Font.GothamBold,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
		})

		CreateText(Card, {
			Position = UDim2.fromOffset(90, 58),
			Size = UDim2.new(1, -204, 0, 25),
			Text = Status,
			TextColor3 = Theme.SubText,
			TextSize = 8,
			Font = Enum.Font.GothamMedium,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
		})

		local Meta = Create("Frame", {
			Name = "ProfileMeta",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -17, 0.5, 0),
			Size = UDim2.fromOffset(90, 52),
			BackgroundColor3 = Theme.Surface2,
			BackgroundTransparency = 0.1,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = Card,
		})
		Corner(Meta, 14)
		Stroke(Meta, Theme.StrokeSoft, 1, 0.38)

		CreateText(Meta, {
			Position = UDim2.fromOffset(10, 9),
			Size = UDim2.new(1, -20, 0, 10),
			Text = T("home.profile", "PROFILE"),
			TextColor3 = Theme.Muted,
			TextSize = 7,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4,
		})

		CreateText(Meta, {
			Position = UDim2.fromOffset(10, 22),
			Size = UDim2.new(1, -20, 0, 18),
			Text = UserId and ("ID " .. tostring(UserId)) or T("common.ready", "CONNECTED"),
			TextColor3 = Theme.Text,
			TextSize = 8,
			Font = Enum.Font.GothamBold,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4,
		})

		return Card
	end

	local function CreateActionGrid(Page, Actions)
		Actions = type(Actions) == "table" and Actions or {}

		local Count = #Actions
		local Grid = Create("Frame", {
			Name = "ActionGrid",
			Size = UDim2.new(1, -8, 0, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = NextLayoutOrder(Page),
			Parent = Page,
		})

		if Count == 0 then
			return Grid
		end

		local Columns = Count <= 2 and Count or 3
		local Rows = math.ceil(Count / Columns)
		local Gap = 8
		local TileHeight = 82
		Grid.Size = UDim2.new(1, -8, 0, Rows * TileHeight + (Rows - 1) * Gap)

		for Index, Action in ipairs(Actions) do
			Action = type(Action) == "table" and Action or {}

			local Column = (Index - 1) % Columns
			local Row = math.floor((Index - 1) / Columns)
			local Accent = typeof(Action.Accent) == "Color3" and Action.Accent or Theme.Purple
			local Button = AddCardChrome(Create("TextButton", {
				Name = "Action" .. tostring(Index),
				Position = UDim2.new(
					Column / Columns,
					Column * Gap / Columns,
					0,
					Row * (TileHeight + Gap)
				),
				Size = UDim2.new(1 / Columns, -Gap * (Columns - 1) / Columns, 0, TileHeight),
				BackgroundColor3 = Theme.Surface,
				BackgroundTransparency = 0.055,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				Active = true,
				Parent = Grid,
			}), Accent)

			local Dot = Create("Frame", {
				Position = UDim2.fromOffset(15, 15),
				Size = UDim2.fromOffset(7, 7),
				BackgroundColor3 = Accent,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 3,
				Parent = Button,
			})
			Corner(Dot, 99)

			CreateText(Button, {
				Position = UDim2.fromOffset(28, 10),
				Size = UDim2.new(1, -47, 0, 20),
				Text = type(Action.Title) == "string" and Action.Title or "Action",
				TextColor3 = Theme.Text,
				TextSize = 11,
				Font = Enum.Font.GothamBold,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
			})

			CreateText(Button, {
				Position = UDim2.fromOffset(15, 35),
				Size = UDim2.new(1, -30, 0, 28),
				Text = type(Action.Description) == "string" and Action.Description or "Open this workspace.",
				TextColor3 = Theme.SubText,
				TextSize = 8,
				Font = Enum.Font.GothamMedium,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
			})

			local Arrow = CreateText(Button, {
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -13, 1, -8),
				Size = UDim2.fromOffset(14, 14),
				Text = ">",
				TextColor3 = Accent,
				TextSize = 13,
				Font = Enum.Font.GothamBold,
				TextXAlignment = Enum.TextXAlignment.Right,
			})

			local ButtonScale = Scale(Button, 1)
			Track(Button.InputBegan:Connect(function(Input)
				if not Alive then
					return
				end

				if Input.UserInputType == Enum.UserInputType.MouseButton1
					or Input.UserInputType == Enum.UserInputType.Touch then
					Tween(ButtonScale, 0.1, { Scale = 0.97 })
					Tween(Arrow, 0.1, { TextColor3 = Theme.Text })
				end
			end))

			Track(Button.InputEnded:Connect(function(Input)
				if Input.UserInputType == Enum.UserInputType.MouseButton1
					or Input.UserInputType == Enum.UserInputType.Touch then
					Tween(ButtonScale, 0.14, { Scale = 1 })
					Tween(Arrow, 0.14, { TextColor3 = Accent })
				end
			end))

			Track(Button.Activated:Connect(function()
				if Alive and type(Action.Callback) == "function" then
					Action.Callback(Action, Index)
				end
			end))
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
					if Alive and not IsOpen and TransitionId == CurrentTransition then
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
				if Alive then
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
				if Alive then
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
				if not Alive then
					return
				end

				SetValue(OptionValue)
				SetOpen(false)
			end))
		end

		Track(SelectedButton.Activated:Connect(function()
			if Alive then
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
		CreateWelcome = CreateWelcome,
		CreateProfile = CreateProfile,
		CreateActionGrid = CreateActionGrid,
		CreateSelect = CreateSelect,
		IsProfileAvatarReady = function()
			return ProfileAvatarReady
		end,
		Destroy = Destroy,
	}
end

return Controls
