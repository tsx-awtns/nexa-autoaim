local Shell = {}

function Shell.create(Context, Theme, Primitives)
	local Create = Primitives.Create
	local Corner = Primitives.Corner
	local Stroke = Primitives.Stroke
	local Gradient = Primitives.Gradient
	local Tween = Primitives.Tween
	local Scale = Primitives.Scale
	local PlayerGui = Context.PlayerGui

	local ScreenGui = Create("ScreenGui", {
		Name = "NexaESPLab",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 100,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = PlayerGui,
	})

	local Root = Create("CanvasGroup", {
		Name = "NexaWolfRoot",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
		Parent = ScreenGui,
	})

	local Backdrop = Create("Frame", {
		Name = "Atmosphere",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Ink,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = Root,
	})
	Gradient(Backdrop, Theme.Ink, Theme.Background2, 120)

	local function CreateAura(Name, Position, Size, ColorA, ColorB)
		local Aura = Create("Frame", {
			Name = Name,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = Position,
			Size = Size,
			BackgroundColor3 = ColorA,
			BackgroundTransparency = 0.88,
			BorderSizePixel = 0,
			Parent = Root,
		})
		Corner(Aura, 999)
		Gradient(Aura, ColorA, ColorB, 45)
		return Aura
	end

	local AuraLeft = CreateAura(
		"PeachAura",
		UDim2.new(0.13, 0, 0.2, 0),
		UDim2.fromOffset(420, 420),
		Theme.Peach,
		Theme.Purple
	)

	local AuraRight = CreateAura(
		"LavenderAura",
		UDim2.new(0.87, 0, 0.76, 0),
		UDim2.fromOffset(520, 520),
		Theme.Lavender,
		Theme.Pink
	)

	local AuraCenter = CreateAura(
		"PlumAura",
		UDim2.new(0.7, 0, 0.18, 0),
		UDim2.fromOffset(280, 280),
		Theme.Purple,
		Theme.Peach
	)

	local GlowPlate = Create("Frame", {
		Name = "WindowGlow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 8),
		Size = UDim2.fromOffset(994, 644),
		BackgroundColor3 = Theme.Purple,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = Root,
	})
	Corner(GlowPlate, 34)
	Gradient(GlowPlate, Theme.Peach, Theme.Lavender, 20, Theme.Purple)

	local ShadowFar = Create("Frame", {
		Name = "DepthShadowFar",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 20),
		Size = UDim2.fromOffset(962, 612),
		BackgroundColor3 = Theme.Shadow,
		BackgroundTransparency = 0.28,
		BorderSizePixel = 0,
		Parent = Root,
	})
	Corner(ShadowFar, 30)

	local ShadowNear = Create("Frame", {
		Name = "DepthShadowNear",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 11),
		Size = UDim2.fromOffset(956, 606),
		BackgroundColor3 = Theme.InkDeep,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		Parent = Root,
	})
	Corner(ShadowNear, 30)
	Stroke(ShadowNear, Theme.StrokeSoft, 1, 0.92)

	local Main = Create("Frame", {
		Name = "NexaWolfDeck",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 18),
		Size = UDim2.fromOffset(950, 600),
		BackgroundColor3 = Theme.Glass,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = Root,
	})
	Corner(Main, 30)
	Stroke(Main, Theme.Stroke, 1, 0.76)
	Gradient(Main, Theme.Glass, Theme.Background2, 142, Theme.Surface)

	Create("UISizeConstraint", {
		MinSize = Vector2.new(700, 460),
		MaxSize = Vector2.new(1040, 670),
		Parent = Main,
	})

	local MainScale = Scale(Main, 0.9)

	local EdgeLight = Create("Frame", {
		Name = "IridescentEdge",
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 0, 3),
		BackgroundColor3 = Theme.Peach,
		BackgroundTransparency = 0.18,
		BorderSizePixel = 0,
		Parent = Main,
	})
	Corner(EdgeLight, 30)
	Gradient(EdgeLight, Theme.Peach, Theme.Lavender, 0, Theme.Purple)

	local Header = Create("Frame", {
		Name = "Chrome",
		Size = UDim2.new(1, 0, 0, 76),
		BackgroundColor3 = Theme.Ink,
		BackgroundTransparency = 0.54,
		BorderSizePixel = 0,
		Active = true,
		Parent = Main,
	})

	local HeaderLine = Create("Frame", {
		Name = "ChromeDivider",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Theme.Stroke,
		BackgroundTransparency = 0.76,
		BorderSizePixel = 0,
		Parent = Header,
	})
	Gradient(HeaderLine, Theme.Peach, Theme.Lavender, 0, Theme.Purple)

	local Brand = Create("Frame", {
		Name = "WolfBrand",
		Position = UDim2.fromOffset(20, 15),
		Size = UDim2.fromOffset(210, 46),
		BackgroundTransparency = 1,
		Parent = Header,
	})

	local WolfMark = Create("Frame", {
		Name = "WolfMark",
		Size = UDim2.fromOffset(46, 46),
		BackgroundColor3 = Theme.Purple,
		BorderSizePixel = 0,
		Parent = Brand,
	})
	Corner(WolfMark, 15)
	Stroke(WolfMark, Theme.Stroke, 1, 0.7)
	Gradient(WolfMark, Theme.Peach, Theme.Lavender, 120, Theme.Purple)

	local EarLeft = Create("Frame", {
		Size = UDim2.fromOffset(11, 18),
		Position = UDim2.fromOffset(10, 7),
		Rotation = -27,
		BackgroundColor3 = Theme.Text,
		BorderSizePixel = 0,
		Parent = WolfMark,
	})
	Corner(EarLeft, 4)

	local EarRight = Create("Frame", {
		Size = UDim2.fromOffset(11, 18),
		Position = UDim2.fromOffset(25, 7),
		Rotation = 27,
		BackgroundColor3 = Theme.Text,
		BorderSizePixel = 0,
		Parent = WolfMark,
	})
	Corner(EarRight, 4)

	local WolfFace = Create("Frame", {
		Size = UDim2.fromOffset(24, 24),
		Position = UDim2.fromOffset(11, 15),
		Rotation = 45,
		BackgroundColor3 = Theme.Ink,
		BorderSizePixel = 0,
		Parent = WolfMark,
	})
	Corner(WolfFace, 6)

	local EyeLeft = Create("Frame", {
		Size = UDim2.fromOffset(3, 3),
		Position = UDim2.fromOffset(17, 24),
		BackgroundColor3 = Theme.Peach,
		BorderSizePixel = 0,
		Parent = WolfMark,
	})
	Corner(EyeLeft, 99)

	local EyeRight = Create("Frame", {
		Size = UDim2.fromOffset(3, 3),
		Position = UDim2.fromOffset(26, 24),
		BackgroundColor3 = Theme.Peach,
		BorderSizePixel = 0,
		Parent = WolfMark,
	})
	Corner(EyeRight, 99)

	local BrandTitle = Create("TextLabel", {
		Position = UDim2.fromOffset(58, 3),
		Size = UDim2.fromOffset(124, 24),
		BackgroundTransparency = 1,
		Text = "NEXA",
		TextColor3 = Theme.Text,
		TextSize = 20,
		Font = Enum.Font.GothamBlack,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = Brand,
	})

	local BrandSub = Create("TextLabel", {
		Position = UDim2.fromOffset(59, 27),
		Size = UDim2.fromOffset(142, 14),
		BackgroundTransparency = 1,
		Text = "WOLF SENTINEL",
		TextColor3 = Theme.PurpleLight,
		TextSize = 8,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = Brand,
	})

	local TabRail = Create("Frame", {
		Name = "TabRail",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.fromOffset(402, 40),
		BackgroundColor3 = Theme.InkDeep,
		BackgroundTransparency = 0.24,
		BorderSizePixel = 0,
		Parent = Header,
	})
	Corner(TabRail, 14)
	Stroke(TabRail, Theme.Stroke, 1, 0.84)

	local StatusPill = Create("Frame", {
		Name = "SystemStatus",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -64, 0.5, 0),
		Size = UDim2.fromOffset(138, 30),
		BackgroundColor3 = Theme.Surface,
		BorderSizePixel = 0,
		Parent = Header,
	})
	Corner(StatusPill, 99)
	Stroke(StatusPill, Theme.Stroke, 1, 0.82)

	local StatusHalo = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(20, 15),
		Size = UDim2.fromOffset(10, 10),
		BackgroundColor3 = Theme.Green,
		BackgroundTransparency = 0.74,
		BorderSizePixel = 0,
		Parent = StatusPill,
	})
	Corner(StatusHalo, 99)

	local StatusDot = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(20, 15),
		Size = UDim2.fromOffset(7, 7),
		BackgroundColor3 = Theme.Green,
		BorderSizePixel = 0,
		Parent = StatusPill,
	})
	Corner(StatusDot, 99)

	local StatusText = Create("TextLabel", {
		Position = UDim2.fromOffset(33, 0),
		Size = UDim2.new(1, -40, 1, 0),
		BackgroundTransparency = 1,
		Text = "SYSTEM IDLE",
		TextColor3 = Theme.SubText,
		TextSize = 9,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = StatusPill,
	})

	local CloseButton = Create("TextButton", {
		Name = "Close",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -20, 0.5, 0),
		Size = UDim2.fromOffset(32, 32),
		BackgroundColor3 = Theme.Surface,
		BorderSizePixel = 0,
		Text = "×",
		TextColor3 = Theme.Text,
		TextSize = 22,
		Font = Enum.Font.GothamMedium,
		AutoButtonColor = false,
		Parent = Header,
	})
	Corner(CloseButton, 11)
	Stroke(CloseButton, Theme.Stroke, 1, 0.82)

	local Body = Create("Frame", {
		Name = "Body",
		Position = UDim2.fromOffset(0, 76),
		Size = UDim2.new(1, 0, 1, -76),
		BackgroundTransparency = 1,
		Parent = Main,
	})

	local ContentHeader = Create("Frame", {
		Name = "PageHeader",
		Position = UDim2.fromOffset(26, 18),
		Size = UDim2.new(1, -52, 0, 62),
		BackgroundTransparency = 1,
		Parent = Body,
	})

	local HeaderKicker = Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundTransparency = 1,
		Text = "NEXA // WOLF COMMAND DECK",
		TextColor3 = Theme.Peach,
		TextSize = 8,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = ContentHeader,
	})

	local HeaderTitle = Create("TextLabel", {
		Position = UDim2.fromOffset(0, 13),
		Size = UDim2.new(1, 0, 0, 27),
		BackgroundTransparency = 1,
		Text = "Sentinel Core",
		TextColor3 = Theme.Text,
		TextSize = 22,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = ContentHeader,
	})

	local HeaderSub = Create("TextLabel", {
		Position = UDim2.fromOffset(0, 40),
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Text = "Precision visual intelligence, unified in one place.",
		TextColor3 = Theme.SubText,
		TextSize = 10,
		Font = Enum.Font.GothamMedium,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = ContentHeader,
	})

	local HeaderAccent = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(96, 30),
		BackgroundColor3 = Theme.Purple,
		BackgroundTransparency = 0.24,
		BorderSizePixel = 0,
		Parent = ContentHeader,
	})
	Corner(HeaderAccent, 12)
	Gradient(HeaderAccent, Theme.Peach, Theme.Lavender, 0, Theme.Purple)

	local HeaderAccentText = Create("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "WOLF // 01",
		TextColor3 = Theme.Text,
		TextSize = 8,
		Font = Enum.Font.GothamBold,
		Parent = HeaderAccent,
	})

	local BodyDivider = Create("Frame", {
		Position = UDim2.fromOffset(26, 88),
		Size = UDim2.new(1, -52, 0, 1),
		BackgroundColor3 = Theme.Stroke,
		BackgroundTransparency = 0.86,
		BorderSizePixel = 0,
		Parent = Body,
	})

	local PageHolder = Create("Frame", {
		Name = "PageHost",
		Position = UDim2.fromOffset(22, 102),
		Size = UDim2.new(1, -44, 1, -122),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = Body,
	})

	local OverlayLayer = Create("Frame", {
		Name = "OverlayLayer",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Active = false,
		Visible = true,
		Parent = Main,
	})

	local Destroyed = false

	local function SetSystemState(Enabled)
		local Color = Enabled and Theme.Green or Theme.Peach
		StatusDot.BackgroundColor3 = Color
		StatusHalo.BackgroundColor3 = Color
		StatusText.Text = Enabled and "SYSTEM ARMED" or "SYSTEM IDLE"
		StatusText.TextColor3 = Enabled and Theme.Text or Theme.SubText
		Tween(StatusPill, 0.2, {
			BackgroundColor3 = Enabled and Theme.Surface2 or Theme.Surface,
		})
	end

	local function Destroy()
		if Destroyed then
			return
		end

		Destroyed = true

		if ScreenGui.Parent then
			ScreenGui:Destroy()
		end
	end

	task.defer(function()
		if Destroyed then
			return
		end

		Tween(Backdrop, 0.28, {
			BackgroundTransparency = 0.34,
		}, Enum.EasingStyle.Quad)

		Tween(GlowPlate, 0.54, {
			BackgroundTransparency = 0.84,
		}, Enum.EasingStyle.Quint)

		Tween(AuraLeft, 0.52, {
			BackgroundTransparency = 0.74,
		}, Enum.EasingStyle.Quint)

		Tween(AuraRight, 0.58, {
			BackgroundTransparency = 0.76,
		}, Enum.EasingStyle.Quint)

		Tween(AuraCenter, 0.48, {
			BackgroundTransparency = 0.8,
		}, Enum.EasingStyle.Quint)

		Tween(Root, 0.34, {
			GroupTransparency = 0,
		}, Enum.EasingStyle.Quint)

		Tween(MainScale, 0.46, {
			Scale = 1,
		}, Enum.EasingStyle.Back)

		Tween(Main, 0.46, {
			Position = UDim2.new(0.5, 0, 0.5, 0),
		}, Enum.EasingStyle.Back)
	end)

	return {
		ScreenGui = ScreenGui,
		Root = Root,
		Backdrop = Backdrop,
		Main = Main,
		MainScale = MainScale,
		Header = Header,
		Body = Body,
		TabRail = TabRail,
		PageHolder = PageHolder,
		OverlayLayer = OverlayLayer,
		HeaderTitle = HeaderTitle,
		HeaderSub = HeaderSub,
		HeaderAccentText = HeaderAccentText,
		StatusPill = StatusPill,
		StatusText = StatusText,
		StatusDot = StatusDot,
		StatusHalo = StatusHalo,
		CloseButton = CloseButton,
		CloseIdleColor = Theme.Surface,
		AuraLeft = AuraLeft,
		AuraRight = AuraRight,
		AuraCenter = AuraCenter,
		SetSystemState = SetSystemState,
		Destroy = Destroy,
	}
end

return Shell
