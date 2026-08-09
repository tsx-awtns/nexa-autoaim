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
	local Alive = true

	local function Track(Connection)
		table.insert(Connections, Connection)
		return Connection
	end

	local function Notify(SettingName, Value)
		if OnSettingChanged then
			OnSettingChanged(SettingName, Value)
		end
	end

	local function AddCardChrome(Card)
		Corner(Card, 20)
		Stroke(Card, Theme.Stroke, 1, 0.8)
		Gradient(Card, Theme.Surface, Theme.Surface2, 138, Theme.Glass)

		local Highlight = Create("Frame", {
			Name = "TopHighlight",
			Position = UDim2.fromOffset(1, 1),
			Size = UDim2.new(1, -2, 0, 2),
			BackgroundColor3 = Theme.Peach,
			BackgroundTransparency = 0.42,
			BorderSizePixel = 0,
			Parent = Card,
		})
		Corner(Highlight, 20)
		Gradient(Highlight, Theme.Peach, Theme.Lavender, 0, Theme.Purple)

		local CardScale = Scale(Card, 1)

		Track(Card.MouseEnter:Connect(function()
			if not Alive then
				return
			end

			Tween(Card, 0.18, {
				BackgroundColor3 = Theme.SurfaceHover,
			})

			Tween(CardScale, 0.18, {
				Scale = 1.012,
			})
		end))

		Track(Card.MouseLeave:Connect(function()
			if not Alive then
				return
			end

			Tween(Card, 0.18, {
				BackgroundColor3 = Theme.Surface,
			})

			Tween(CardScale, 0.18, {
				Scale = 1,
			})
		end))

		return Card
	end

	local function CreateCard(Parent, Size, Position)
		local Properties = {
			BackgroundColor3 = Theme.Surface,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Active = true,
			Size = Size,
			Parent = Parent,
		}

		if Position then
			Properties.Position = Position
		end

		return AddCardChrome(Create("Frame", Properties))
	end

	local function CreateText(Parent, Properties)
		Properties.BackgroundTransparency = 1
		Properties.Parent = Parent
		return Create("TextLabel", Properties)
	end

	local function CreateSection(Page, Title, Description)
		local Section = Create("Frame", {
			Size = UDim2.new(1, -10, 0, 42),
			BackgroundTransparency = 1,
			Parent = Page,
		})

		CreateText(Section, {
			Position = UDim2.fromOffset(4, 0),
			Size = UDim2.new(1, -8, 0, 19),
			Text = Title,
			TextColor3 = Theme.Text,
			TextSize = 14,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
		})

		CreateText(Section, {
			Position = UDim2.fromOffset(4, 21),
			Size = UDim2.new(1, -8, 0, 16),
			Text = Description,
			TextColor3 = Theme.SubText,
			TextSize = 9,
			Font = Enum.Font.GothamMedium,
			TextXAlignment = Enum.TextXAlignment.Left,
		})

		return Section
	end

	local function CreateHero(Page, Kicker, Title, Description, Badge)
		local Hero = CreateCard(Page, UDim2.new(1, -10, 0, 152))
		Hero.Name = "WolfHero"

		local Aura = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -26, 0, 20),
			Size = UDim2.fromOffset(154, 154),
			BackgroundColor3 = Theme.Purple,
			BackgroundTransparency = 0.6,
			BorderSizePixel = 0,
			Parent = Hero,
		})
		Corner(Aura, 999)
		Gradient(Aura, Theme.Peach, Theme.Lavender, 45, Theme.Purple)

		local Orbit = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -78, 0.5, 0),
			Size = UDim2.fromOffset(104, 104),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Parent = Hero,
		})
		Corner(Orbit, 999)
		Stroke(Orbit, Theme.Stroke, 1, 0.58)

		local WolfGlyph = CreateText(Hero, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -78, 0.5, 0),
			Size = UDim2.fromOffset(52, 52),
			Text = "◢",
			TextColor3 = Theme.Text,
			TextSize = 40,
			Font = Enum.Font.GothamBlack,
		})

		CreateText(Hero, {
			Position = UDim2.fromOffset(18, 18),
			Size = UDim2.new(1, -180, 0, 14),
			Text = Kicker,
			TextColor3 = Theme.Peach,
			TextSize = 8,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
		})

		CreateText(Hero, {
			Position = UDim2.fromOffset(18, 35),
			Size = UDim2.new(1, -180, 0, 30),
			Text = Title,
			TextColor3 = Theme.Text,
			TextSize = 22,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
		})

		CreateText(Hero, {
			Position = UDim2.fromOffset(18, 69),
			Size = UDim2.new(1, -195, 0, 34),
			Text = Description,
			TextColor3 = Theme.SubText,
			TextSize = 10,
			Font = Enum.Font.GothamMedium,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
		})

		local BadgeFrame = Create("Frame", {
			Position = UDim2.fromOffset(18, 116),
			Size = UDim2.fromOffset(132, 20),
			BackgroundColor3 = Theme.InkDeep,
			BackgroundTransparency = 0.2,
			BorderSizePixel = 0,
			Parent = Hero,
		})
		Corner(BadgeFrame, 9)
		Stroke(BadgeFrame, Theme.Stroke, 1, 0.84)

		CreateText(BadgeFrame, {
			Size = UDim2.fromScale(1, 1),
			Text = Badge,
			TextColor3 = Theme.PurpleLight,
			TextSize = 8,
			Font = Enum.Font.GothamBold,
		})

		return Hero
	end

	local function AddSwitch(Parent, SettingName, Position, AnchorPoint)
		local Toggle = Create("TextButton", {
			AnchorPoint = AnchorPoint or Vector2.new(1, 0.5),
			Position = Position,
			Size = UDim2.fromOffset(58, 30),
			BackgroundColor3 = Settings[SettingName] and Theme.Purple or Theme.ToggleOff,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			Parent = Parent,
		})
		Corner(Toggle, 99)
		Stroke(Toggle, Theme.Stroke, 1, 0.84)

		local ToggleGradient = Gradient(Toggle, Theme.Peach, Theme.Lavender, 0, Theme.Purple)
		ToggleGradient.Enabled = Settings[SettingName] == true

		local KnobShadow = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = Settings[SettingName] and UDim2.new(1, -15, 0.5, 2) or UDim2.new(0, 15, 0.5, 2),
			Size = UDim2.fromOffset(24, 24),
			BackgroundColor3 = Theme.InkDeep,
			BackgroundTransparency = 0.34,
			BorderSizePixel = 0,
			Parent = Toggle,
		})
		Corner(KnobShadow, 99)

		local Knob = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = Settings[SettingName] and UDim2.new(1, -15, 0.5, 0) or UDim2.new(0, 15, 0.5, 0),
			Size = UDim2.fromOffset(24, 24),
			BackgroundColor3 = Theme.Text,
			BorderSizePixel = 0,
			Parent = Toggle,
		})
		Corner(Knob, 99)
		Stroke(Knob, Theme.PurpleLight, 1, 0.62)

		local function Refresh()
			local Enabled = Settings[SettingName] == true
			local PositionValue = Enabled and UDim2.new(1, -15, 0.5, 0) or UDim2.new(0, 15, 0.5, 0)
			local ShadowPosition = Enabled and UDim2.new(1, -15, 0.5, 2) or UDim2.new(0, 15, 0.5, 2)

			ToggleGradient.Enabled = Enabled

			Tween(Toggle, 0.2, {
				BackgroundColor3 = Enabled and Theme.Purple or Theme.ToggleOff,
			})

			Tween(Knob, 0.2, {
				Position = PositionValue,
			})

			Tween(KnobShadow, 0.2, {
				Position = ShadowPosition,
			})
		end

		Track(Toggle.Activated:Connect(function()
			if not Alive then
				return
			end

			Settings[SettingName] = not Settings[SettingName]
			Refresh()
			Notify(SettingName, Settings[SettingName])
		end))

		return Toggle
	end

	local function CreateToggle(Page, Title, Description, SettingName)
		local Card = CreateCard(Page, UDim2.new(1, -10, 0, 90))

		CreateText(Card, {
			Position = UDim2.fromOffset(18, 16),
			Size = UDim2.new(1, -118, 0, 20),
			Text = Title,
			TextColor3 = Theme.Text,
			TextSize = 13,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
		})

		CreateText(Card, {
			Position = UDim2.fromOffset(18, 40),
			Size = UDim2.new(1, -118, 0, 30),
			Text = Description,
			TextColor3 = Theme.SubText,
			TextSize = 9,
			Font = Enum.Font.GothamMedium,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
		})

		AddSwitch(Card, SettingName, UDim2.new(1, -19, 0.5, 0))
		return Card
	end

	local function CreateToggleTile(Parent, Item, Index, Count)
		local Gap = 10
		local WidthOffset = -Gap * (Count - 1) / Count
		local PositionOffset = (Index - 1) * Gap / Count
		local Tile = CreateCard(
			Parent,
			UDim2.new(1 / Count, WidthOffset, 1, 0),
			UDim2.new((Index - 1) / Count, PositionOffset, 0, 0)
		)

		CreateText(Tile, {
			Position = UDim2.fromOffset(15, 15),
			Size = UDim2.new(1, -30, 0, 18),
			Text = Item.Title,
			TextColor3 = Theme.Text,
			TextSize = 12,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
		})

		CreateText(Tile, {
			Position = UDim2.fromOffset(15, 37),
			Size = UDim2.new(1, -30, 0, 32),
			Text = Item.Description,
			TextColor3 = Theme.SubText,
			TextSize = 8,
			Font = Enum.Font.GothamMedium,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
		})

		AddSwitch(Tile, Item.Setting, UDim2.new(0, 15, 1, -15), Vector2.new(0, 1))
		return Tile
	end

	local function CreateToggleGrid(Page, Items)
		local Grid = Create("Frame", {
			Name = "ToggleGrid",
			Size = UDim2.new(1, -10, 0, 120),
			BackgroundTransparency = 1,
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
		local Decimals = Config.Decimals
		local Suffix = Config.Suffix or ""

		CreateText(Card, {
			Position = UDim2.fromOffset(18, 15),
			Size = UDim2.new(1, -142, 0, 19),
			Text = Title,
			TextColor3 = Theme.Text,
			TextSize = 13,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
		})

		local ValuePill = Create("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -17, 0, 13),
			Size = UDim2.fromOffset(105, 24),
			BackgroundColor3 = Theme.InkDeep,
			BackgroundTransparency = 0.16,
			BorderSizePixel = 0,
			Parent = Card,
		})
		Corner(ValuePill, 9)
		Stroke(ValuePill, Theme.Stroke, 1, 0.84)

		local ValueLabel = CreateText(ValuePill, {
			Size = UDim2.fromScale(1, 1),
			TextColor3 = Theme.PurpleLight,
			TextSize = 10,
			Font = Enum.Font.GothamBold,
		})

		CreateText(Card, {
			Position = UDim2.fromOffset(18, 40),
			Size = UDim2.new(1, -36, 0, 26),
			Text = Description,
			TextColor3 = Theme.SubText,
			TextSize = 9,
			Font = Enum.Font.GothamMedium,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
		})

		local Bar = Create("TextButton", {
			Position = UDim2.fromOffset(18, 88),
			Size = UDim2.new(1, -36, 0, 10),
			BackgroundColor3 = Theme.InkDeep,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			Parent = Card,
		})
		Corner(Bar, 99)
		Stroke(Bar, Theme.Stroke, 1, 0.82)

		local Fill = Create("Frame", {
			Size = UDim2.fromScale(0, 1),
			BackgroundColor3 = Theme.Purple,
			BorderSizePixel = 0,
			Parent = Bar,
		})
		Corner(Fill, 99)
		Gradient(Fill, Theme.Peach, Theme.Lavender, 0, Theme.Purple)

		local KnobShadow = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(20, 20),
			BackgroundColor3 = Theme.InkDeep,
			BackgroundTransparency = 0.26,
			BorderSizePixel = 0,
			Parent = Bar,
		})
		Corner(KnobShadow, 99)

		local Knob = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(16, 16),
			BackgroundColor3 = Theme.Text,
			BorderSizePixel = 0,
			Parent = Bar,
		})
		Corner(Knob, 99)
		Stroke(Knob, Theme.PurpleLight, 2, 0.24)

		local Active = false

		local function Round(Value)
			if Decimals == 0 then
				return math.floor(Value + 0.5)
			end

			local Multiplier = 10 ^ Decimals
			return math.floor(Value * Multiplier + 0.5) / Multiplier
		end

		local function SetPercentage(Percentage, Silent)
			Percentage = math.clamp(Percentage, 0, 1)

			local Value = Round(MinValue + (MaxValue - MinValue) * Percentage)
			Settings[SettingName] = Value

			ValueLabel.Text = tostring(Value) .. Suffix
			Fill.Size = UDim2.fromScale(Percentage, 1)
			Knob.Position = UDim2.fromScale(Percentage, 0.5)
			KnobShadow.Position = UDim2.new(Percentage, 0, 0.5, 2)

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
				Active = true
				UpdateFromPosition(Input.Position)
			end
		end))

		Track(UserInputService.InputChanged:Connect(function(Input)
			if not Alive or not Active then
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
				Active = false
			end
		end))

		task.defer(function()
			if not Alive then
				return
			end

			SetPercentage((Settings[SettingName] - MinValue) / (MaxValue - MinValue), true)
		end)

		return Card
	end

	local function CreateSlider(Page, Title, Description, SettingName, MinValue, MaxValue, Decimals, Suffix)
		local Card = CreateCard(Page, UDim2.new(1, -10, 0, 118))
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
			Size = UDim2.new(1, -10, 0, 130),
			BackgroundTransparency = 1,
			Parent = Page,
		})

		local Count = #Items
		local Gap = 10
		local WidthOffset = -Gap * (Count - 1) / Count

		for Index, Item in ipairs(Items) do
			local PositionOffset = (Index - 1) * Gap / Count
			local Card = CreateCard(
				Grid,
				UDim2.new(1 / Count, WidthOffset, 1, 0),
				UDim2.new((Index - 1) / Count, PositionOffset, 0, 0)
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
	end

	return {
		CreateHero = CreateHero,
		CreateSection = CreateSection,
		CreateToggle = CreateToggle,
		CreateToggleGrid = CreateToggleGrid,
		CreateSlider = CreateSlider,
		CreateSliderGrid = CreateSliderGrid,
		Destroy = Destroy,
	}
end

return Controls
