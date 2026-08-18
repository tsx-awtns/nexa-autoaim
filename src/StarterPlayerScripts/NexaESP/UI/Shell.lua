local Shell = {}

function Shell.create(Context, Theme, Primitives, LoadAsset, I18n)
	local Create = Primitives.Create
	local Corner = Primitives.Corner
	local Stroke = Primitives.Stroke
	local Gradient = Primitives.Gradient
	local Tween = Primitives.Tween
	local Scale = Primitives.Scale
	local RunService = Context.RunService
	local UserInputService = Context.UserInputService
	local ContentProvider = game:GetService("ContentProvider")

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

	local ScreenGui = Create("ScreenGui", {
		Name = "NexaESPLab",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 100,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = Context.PlayerGui,
	})

	-- Root intentionally stays transparent.  The game is never tinted or covered:
	-- the supplied wolf artwork belongs to the NEXA card only.
	local Root = Create("CanvasGroup", {
		Name = "NexaWolfRoot",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		GroupTransparency = 0,
		Parent = ScreenGui,
	})

	local WindowStack = Create("CanvasGroup", {
		Name = "WindowStack",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 16),
		Size = UDim2.fromOffset(804, 494),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
		Parent = Root,
	})
	local MainScale = Scale(WindowStack, 0.93)

	local Main = Create("CanvasGroup", {
		Name = "NexaWolfDeck",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(780, 470),
		BackgroundColor3 = Theme.Background,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = WindowStack,
	})
	Corner(Main, 28)
	Stroke(Main, Theme.Stroke, 1, 0.2)
	Gradient(Main, Theme.Background, Theme.Background2, 126, Theme.Peach)

	Create("UISizeConstraint", {
		MinSize = Vector2.new(620, 400),
		MaxSize = Vector2.new(780, 470),
		Parent = Main,
	})

	-- Touch screens get the whole deck auto-scaled to fit the viewport.  The
	-- entrance animation keeps its own scale on WindowStack, so both multiply.
	local FitScale = Scale(Main, 1)

	local PanelImage = Create("ImageLabel", {
		Name = "WolfPanelArtwork",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
		Active = false,
		Parent = Main,
	})
	Corner(PanelImage, 28)

	-- This translucent veil preserves readability while keeping the artwork clearly
	-- visible behind the whole script layout.
	local Backdrop = Create("Frame", {
		Name = "ArtworkVeil",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = 0.44,
		BorderSizePixel = 0,
		Active = false,
		Parent = Main,
	})
	Corner(Backdrop, 28)
	Gradient(Backdrop, Theme.Background, Theme.Background2, 110, Theme.Peach)

	local EdgeLight = Create("Frame", {
		Name = "IridescentEdge",
		Position = UDim2.fromOffset(26, 2),
		Size = UDim2.new(1, -52, 0, 3),
		BackgroundColor3 = Theme.Peach,
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		Active = false,
		Parent = Main,
	})
	Corner(EdgeLight, 28)
	Gradient(EdgeLight, Theme.Peach, Theme.Lavender, 0, Theme.Purple)

	-- Main owns the outer rounded mask.  Keeping the chrome rectangular avoids
	-- a second pair of lower header corners cutting into the panel artwork.
	local Header = Create("Frame", {
		Name = "Chrome",
		Size = UDim2.new(1, 0, 0, 66),
		BackgroundColor3 = Theme.Canvas,
		BackgroundTransparency = 0.16,
		BorderSizePixel = 0,
		Active = true,
		Parent = Main,
	})

	local HeaderGlow = Create("Frame", {
		Name = "HeaderGlow",
		Position = UDim2.fromOffset(26, 2),
		Size = UDim2.new(1, -52, 0, 2),
		BackgroundColor3 = Theme.Peach,
		BackgroundTransparency = 0.34,
		BorderSizePixel = 0,
		Active = false,
		Parent = Header,
	})
	Corner(HeaderGlow, 99)
	Gradient(HeaderGlow, Theme.Peach, Theme.Lavender, 0, Theme.Purple)

	local HeaderLine = Create("Frame", {
		Name = "ChromeDivider",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Theme.Stroke,
		BackgroundTransparency = 0.34,
		BorderSizePixel = 0,
		Active = false,
		Parent = Header,
	})
	Gradient(HeaderLine, Theme.Peach, Theme.Lavender, 0, Theme.Purple)

	local Brand = Create("Frame", {
		Name = "WolfBrand",
		Position = UDim2.fromOffset(18, 12),
		Size = UDim2.fromOffset(176, 42),
		BackgroundTransparency = 1,
		Parent = Header,
	})

	local WolfMark = Create("CanvasGroup", {
		Name = "WolfMark",
		Size = UDim2.fromOffset(42, 42),
		BackgroundColor3 = Theme.Purple,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = Brand,
	})
	Corner(WolfMark, 14)
	Stroke(WolfMark, Theme.Canvas, 1, 0.36)
	Gradient(WolfMark, Theme.Peach, Theme.Lavender, 125, Theme.Purple)

	local WolfMarkImage = Create("ImageLabel", {
		Name = "WolfPortrait",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
		Active = false,
		Parent = WolfMark,
	})
	Corner(WolfMarkImage, 14)

	local WolfFallback = Create("TextLabel", {
		Name = "WolfFallback",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "N",
		TextColor3 = Theme.Canvas,
		TextSize = 21,
		Font = Enum.Font.GothamBlack,
		Parent = WolfMark,
	})

	Create("TextLabel", {
		Position = UDim2.fromOffset(53, 1),
		Size = UDim2.fromOffset(104, 23),
		BackgroundTransparency = 1,
		Text = T("app.title", "NEXA"),
		TextColor3 = Theme.Text,
		TextSize = 18,
		Font = Enum.Font.GothamBlack,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = Brand,
	})

	Create("TextLabel", {
		Position = UDim2.fromOffset(54, 24),
		Size = UDim2.fromOffset(112, 13),
		BackgroundTransparency = 1,
		Text = T("app.tagline", "WOLF VISUALS"),
		TextColor3 = Theme.Purple,
		TextSize = 7,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = Brand,
	})

	Create("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 20, 0.5, 0),
		Size = UDim2.fromOffset(190, 20),
		BackgroundTransparency = 1,
		Text = T("app.console", "PERSONAL VISUAL CONSOLE"),
		TextColor3 = Theme.SubText,
		TextSize = 8,
		Font = Enum.Font.GothamBold,
		Parent = Header,
	})

	local StatusPill = Create("Frame", {
		Name = "SystemStatus",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -96, 0.5, 0),
		Size = UDim2.fromOffset(84, 29),
		BackgroundColor3 = Theme.Glass,
		BackgroundTransparency = 0.18,
		BorderSizePixel = 0,
		Parent = Header,
	})
	Corner(StatusPill, 99)
	Stroke(StatusPill, Theme.Stroke, 1, 0.42)

	local StatusHalo = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(15, 14),
		Size = UDim2.fromOffset(9, 9),
		BackgroundColor3 = Theme.Purple,
		BackgroundTransparency = 0.72,
		BorderSizePixel = 0,
		Active = false,
		Parent = StatusPill,
	})
	Corner(StatusHalo, 99)

	local StatusDot = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(15, 14),
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = Theme.Purple,
		BorderSizePixel = 0,
		Active = false,
		Parent = StatusPill,
	})
	Corner(StatusDot, 99)

	local StatusText = Create("TextLabel", {
		Position = UDim2.fromOffset(26, 0),
		Size = UDim2.new(1, -30, 1, 0),
		BackgroundTransparency = 1,
		Text = T("common.ready", "READY"),
		TextColor3 = Theme.SubText,
		TextSize = 8,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = StatusPill,
	})

	local MinimizeButton = Create("TextButton", {
		Name = "Minimize",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -54, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = Theme.Glass,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		Text = "-",
		TextColor3 = Theme.Text,
		TextSize = 18,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = false,
		Active = true,
		Parent = Header,
	})
	Corner(MinimizeButton, 10)
	Stroke(MinimizeButton, Theme.Stroke, 1, 0.42)

	local CloseButton = Create("TextButton", {
		Name = "Close",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -18, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = Theme.Glass,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		Text = "×",
		TextColor3 = Theme.Text,
		TextSize = 19,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = false,
		Active = true,
		Parent = Header,
	})
	Corner(CloseButton, 10)
	Stroke(CloseButton, Theme.Stroke, 1, 0.42)

	local NavigationSurface = Create("CanvasGroup", {
		Name = "NavigationSurface",
		Position = UDim2.fromOffset(18, 84),
		Size = UDim2.new(0, 138, 1, -102),
		BackgroundColor3 = Theme.Glass,
		BackgroundTransparency = 0.18,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	})

	local NavigationShadow = Create("Frame", {
		Name = "NavigationDepth",
		Position = UDim2.fromOffset(20, 89),
		Size = UDim2.new(0, 138, 1, -102),
		BackgroundColor3 = Theme.Shadow,
		BackgroundTransparency = 0.86,
		BorderSizePixel = 0,
		Active = false,
		Parent = Main,
	})
	Corner(NavigationShadow, 20)
	NavigationSurface.Parent = Main
	Corner(NavigationSurface, 20)
	Stroke(NavigationSurface, Theme.Stroke, 1, 0.45)
	Gradient(NavigationSurface, Theme.Glass, Theme.Surface2, 126)

	Create("TextLabel", {
		Position = UDim2.fromOffset(15, 15),
		Size = UDim2.new(1, -30, 0, 13),
		BackgroundTransparency = 1,
		Text = T("ui.navigation", "NAVIGATION"),
		TextColor3 = Theme.Purple,
		TextSize = 7,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = NavigationSurface,
	})

	local TabRail = Create("Frame", {
		Name = "TabRail",
		Position = UDim2.fromOffset(8, 37),
		Size = UDim2.new(1, -16, 0, 186),
		BackgroundTransparency = 1,
		Parent = NavigationSurface,
	})

	local RailDivider = Create("Frame", {
		Position = UDim2.fromOffset(14, 235),
		Size = UDim2.new(1, -28, 0, 1),
		BackgroundColor3 = Theme.Stroke,
		BackgroundTransparency = 0.58,
		BorderSizePixel = 0,
		Active = false,
		Parent = NavigationSurface,
	})

	local WolfStage = Create("CanvasGroup", {
		Name = "EspStatusCard",
		Position = UDim2.fromOffset(10, 248),
		Size = UDim2.new(1, -20, 0, 110),
		BackgroundColor3 = Theme.Purple,
		BackgroundTransparency = 0.22,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = NavigationSurface,
	})
	Corner(WolfStage, 15)
	Stroke(WolfStage, Theme.Canvas, 1, 0.52)
	Gradient(WolfStage, Theme.Peach, Theme.Lavender, 125, Theme.Purple)

	-- This used to be a heavily cropped duplicate of the wide background image.
	-- It is now a real, always-visible ESP status card, so the sidebar stays
	-- useful even when a local image API is unavailable.
	local SidebarStatusButton = Create("TextButton", {
		Name = "OpenEspStatus",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Active = true,
		ZIndex = 2,
		Parent = WolfStage,
	})

	local SidebarStatusDot = Create("Frame", {
		Position = UDim2.fromOffset(12, 27),
		Size = UDim2.fromOffset(7, 7),
		BackgroundColor3 = Theme.Purple,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 4,
		Parent = SidebarStatusButton,
	})
	Corner(SidebarStatusDot, 99)

	Create("TextLabel", {
		Position = UDim2.fromOffset(12, 10),
		Size = UDim2.new(1, -24, 0, 10),
		BackgroundTransparency = 1,
		Text = T("ui.sidebarTitle", "ESP STATUS"),
		TextColor3 = Theme.Canvas,
		TextSize = 7,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
		Parent = SidebarStatusButton,
	})

	local SidebarStatusTitle = Create("TextLabel", {
		Position = UDim2.fromOffset(24, 22),
		Size = UDim2.new(1, -34, 0, 17),
		BackgroundTransparency = 1,
		Text = T("ui.sidebarIdle", "STANDBY"),
		TextColor3 = Theme.Canvas,
		TextSize = 10,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
		Parent = SidebarStatusButton,
	})

	local StageDivider = Create("Frame", {
		Position = UDim2.fromOffset(12, 46),
		Size = UDim2.new(1, -24, 0, 1),
		BackgroundColor3 = Theme.Canvas,
		BackgroundTransparency = 0.62,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 4,
		Parent = SidebarStatusButton,
	})

	Create("TextLabel", {
		Position = UDim2.fromOffset(12, 54),
		Size = UDim2.fromOffset(48, 9),
		BackgroundTransparency = 1,
		Text = T("ui.sidebarRange", "RANGE"),
		TextColor3 = Theme.Lavender,
		TextSize = 6,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
		Parent = SidebarStatusButton,
	})

	local SidebarRangeValue = Create("TextLabel", {
		Position = UDim2.fromOffset(12, 64),
		Size = UDim2.fromOffset(50, 13),
		BackgroundTransparency = 1,
		Text = "1.5K",
		TextColor3 = Theme.Canvas,
		TextSize = 9,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
		Parent = SidebarStatusButton,
	})

	Create("TextLabel", {
		Position = UDim2.fromOffset(67, 54),
		Size = UDim2.fromOffset(42, 9),
		BackgroundTransparency = 1,
		Text = T("ui.sidebarCues", "CUES"),
		TextColor3 = Theme.Lavender,
		TextSize = 6,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
		Parent = SidebarStatusButton,
	})

	local SidebarCuesValue = Create("TextLabel", {
		Position = UDim2.fromOffset(67, 64),
		Size = UDim2.fromOffset(42, 13),
		BackgroundTransparency = 1,
		Text = "3 / 3",
		TextColor3 = Theme.Canvas,
		TextSize = 9,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
		Parent = SidebarStatusButton,
	})

	local SidebarAction = Create("Frame", {
		Position = UDim2.fromOffset(8, 85),
		Size = UDim2.new(1, -16, 0, 17),
		BackgroundColor3 = Theme.Canvas,
		BackgroundTransparency = 0.72,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 3,
		Parent = SidebarStatusButton,
	})
	Corner(SidebarAction, 7)

	Create("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = T("ui.sidebarOpen", "OPEN ESP >"),
		TextColor3 = Theme.Canvas,
		TextSize = 6,
		Font = Enum.Font.GothamBold,
		ZIndex = 4,
		Parent = SidebarAction,
	})

	local ContentShadow = Create("Frame", {
		Name = "ContentDepth",
		Position = UDim2.fromOffset(178, 90),
		Size = UDim2.new(1, -192, 1, -102),
		BackgroundColor3 = Theme.Shadow,
		BackgroundTransparency = 0.88,
		BorderSizePixel = 0,
		Active = false,
		Parent = Main,
	})
	Corner(ContentShadow, 22)

	local ContentSurface = Create("CanvasGroup", {
		Name = "ContentSurface",
		Position = UDim2.fromOffset(174, 84),
		Size = UDim2.new(1, -192, 1, -102),
		BackgroundColor3 = Theme.Glass,
		BackgroundTransparency = 0.16,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = Main,
	})
	Corner(ContentSurface, 22)
	Stroke(ContentSurface, Theme.Stroke, 1, 0.42)
	Gradient(ContentSurface, Theme.Glass, Theme.Surface, 138, Theme.Surface2)

	local HeaderKicker = Create("TextLabel", {
		Position = UDim2.fromOffset(20, 17),
		Size = UDim2.new(1, -120, 0, 12),
		BackgroundTransparency = 1,
		Text = T("home.eyebrow", "NEXA / COMMAND CENTER"),
		TextColor3 = Theme.Purple,
		TextSize = 7,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = ContentSurface,
	})

	local HeaderTitle = Create("TextLabel", {
		Position = UDim2.fromOffset(20, 29),
		Size = UDim2.new(1, -120, 0, 22),
		BackgroundTransparency = 1,
		Text = T("nav.home", "Home"),
		TextColor3 = Theme.Text,
		TextSize = 19,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = ContentSurface,
	})

	local HeaderSub = Create("TextLabel", {
		Position = UDim2.fromOffset(20, 51),
		Size = UDim2.new(1, -120, 0, 13),
		BackgroundTransparency = 1,
		Text = T("home.returning", "Your workspace is ready."),
		TextColor3 = Theme.SubText,
		TextSize = 8,
		Font = Enum.Font.GothamMedium,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = ContentSurface,
	})

	local HeaderAccent = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -18, 0, 41),
		Size = UDim2.fromOffset(80, 27),
		BackgroundColor3 = Theme.Purple,
		BorderSizePixel = 0,
		Parent = ContentSurface,
	})
	Corner(HeaderAccent, 10)
	Gradient(HeaderAccent, Theme.Peach, Theme.Lavender, 0, Theme.Purple)

	local HeaderAccentText = Create("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "HOME",
		TextColor3 = Theme.Canvas,
		TextSize = 7,
		Font = Enum.Font.GothamBold,
		Parent = HeaderAccent,
	})

	local SubTabRail = Create("CanvasGroup", {
		Name = "EspSubNavigation",
		Position = UDim2.fromOffset(18, 78),
		Size = UDim2.new(1, -36, 0, 28),
		BackgroundColor3 = Theme.Surface2,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = false,
		Parent = ContentSurface,
	})
	Corner(SubTabRail, 10)
	Stroke(SubTabRail, Theme.StrokeSoft, 1, 0.42)

	local BodyDivider = Create("Frame", {
		Position = UDim2.fromOffset(20, 76),
		Size = UDim2.new(1, -40, 0, 1),
		BackgroundColor3 = Theme.Stroke,
		BackgroundTransparency = 0.52,
		BorderSizePixel = 0,
		Active = false,
		Parent = ContentSurface,
	})

	local PageHolder = Create("Frame", {
		Name = "PageHost",
		Position = UDim2.fromOffset(18, 89),
		Size = UDim2.new(1, -36, 1, -105),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = ContentSurface,
	})

	local function SetSubNavigationVisible(Visible)
		SubTabRail.Visible = Visible

		if Visible then
			BodyDivider.Position = UDim2.fromOffset(20, 116)
			PageHolder.Position = UDim2.fromOffset(18, 129)
			PageHolder.Size = UDim2.new(1, -36, 1, -145)
		else
			BodyDivider.Position = UDim2.fromOffset(20, 76)
			PageHolder.Position = UDim2.fromOffset(18, 89)
			PageHolder.Size = UDim2.new(1, -36, 1, -105)
		end
	end

	local RestorePill = Create("Frame", {
		Name = "RestorePill",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -22, 0, 22),
		Size = UDim2.fromOffset(202, 42),
		BackgroundColor3 = Theme.Glass,
		BorderSizePixel = 0,
		Visible = false,
		Parent = Root,
	})
	Corner(RestorePill, 14)
	Stroke(RestorePill, Theme.Stroke, 1, 0.25)
	Gradient(RestorePill, Theme.Glass, Theme.Surface2, 0)

	local RestoreButton = Create("TextButton", {
		Name = "Restore",
		Size = UDim2.new(1, -39, 1, 0),
		BackgroundTransparency = 1,
		Text = "NEXA  •  " .. T("common.restore", "RESTORE"),
		TextColor3 = Theme.Text,
		TextSize = 9,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = false,
		Active = true,
		Parent = RestorePill,
	})

	local RestoreCloseButton = Create("TextButton", {
		Name = "Close",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -7, 0.5, 0),
		Size = UDim2.fromOffset(27, 27),
		BackgroundColor3 = Theme.Surface2,
		BorderSizePixel = 0,
		Text = "×",
		TextColor3 = Theme.Text,
		TextSize = 16,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = false,
		Active = true,
		Parent = RestorePill,
	})
	Corner(RestoreCloseButton, 9)

	-- Startup stays in the same ScreenGui and the game scene is left untouched.
	-- The frosted image treatment is scoped to this card; no Lighting blur effect
	-- is created, so the experience itself never becomes blurry.
	local LoadingOverlay = Create("CanvasGroup", {
		Name = "StartupOverlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		GroupTransparency = 0,
		ZIndex = 50,
		Parent = Root,
	})

	local LoadingBlocker = Create("TextButton", {
		Name = "InputBlocker",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Active = true,
		ZIndex = 50,
		Parent = LoadingOverlay,
	})

	local LoadingCard = Create("CanvasGroup", {
		Name = "WolfStartupCard",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(500, 312),
		BackgroundColor3 = Theme.Glass,
		BackgroundTransparency = 0.04,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 51,
		Parent = LoadingOverlay,
	})
	Corner(LoadingCard, 26)
	Stroke(LoadingCard, Theme.Stroke, 1, 0.18)
	Gradient(LoadingCard, Theme.Canvas, Theme.Surface, 128, Theme.Surface2)
	local LoadingScale = Scale(LoadingCard, 0.96)

	local LoadingArtMask = Create("CanvasGroup", {
		Name = "WolfLoadingArtworkMask",
		Position = UDim2.fromOffset(14, 14),
		Size = UDim2.new(1, -28, 0, 142),
		BackgroundColor3 = Theme.PurpleLight,
		BackgroundTransparency = 0.18,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 52,
		Parent = LoadingCard,
	})
	Corner(LoadingArtMask, 19)
	Gradient(LoadingArtMask, Theme.Peach, Theme.Lavender, 120, Theme.Purple)

	-- The background PNG is the dependable first frame.  The frame atlas stays on
	-- a separate layer so an unavailable animation can never leave an empty box.
	local LoadingArtwork = Create("ImageLabel", {
		Name = "LoadingScreenWolfFallback",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = "",
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
		Active = false,
		ZIndex = 53,
		Parent = LoadingArtMask,
	})

	local LoadingAnimatedArtwork = Create("ImageLabel", {
		Name = "LoadingScreenWolfAnimated",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = "",
		ImageTransparency = 1,
		ImageRectOffset = Vector2.new(0, 0),
		ImageRectSize = Vector2.new(320, 170),
		ScaleType = Enum.ScaleType.Crop,
		Active = false,
		ZIndex = 54,
		Parent = LoadingArtMask,
	})

	local LoadingFrost = Create("Frame", {
		Name = "SoftFrostVeil",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Canvas,
		BackgroundTransparency = 0.38,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 55,
		Parent = LoadingArtMask,
	})
	Gradient(LoadingFrost, Theme.Canvas, Theme.Lavender, 118, Theme.Peach)

	local LoadingShine = Create("Frame", {
		Name = "LoadingShine",
		Position = UDim2.fromOffset(20, 18),
		Size = UDim2.new(1, -40, 0, 2),
		BackgroundColor3 = Theme.Canvas,
		BackgroundTransparency = 0.24,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 56,
		Parent = LoadingArtMask,
	})
	Corner(LoadingShine, 99)

	local LoadingKicker = Create("TextLabel", {
		Position = UDim2.fromOffset(22, 171),
		Size = UDim2.new(1, -44, 0, 12),
		BackgroundTransparency = 1,
		Text = T("loader.kicker", "NEXA / WOLF STARTUP"),
		TextColor3 = Theme.Purple,
		TextSize = 8,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 55,
		Parent = LoadingCard,
	})

	local LoadingPhase = Create("TextLabel", {
		Position = UDim2.fromOffset(22, 185),
		Size = UDim2.new(1, -44, 0, 22),
		BackgroundTransparency = 1,
		Text = T("loader.phase", "PREPARING YOUR WORKSPACE"),
		TextColor3 = Theme.Text,
		TextSize = 16,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 55,
		Parent = LoadingCard,
	})

	local LoadingDetail = Create("TextLabel", {
		Position = UDim2.fromOffset(22, 209),
		Size = UDim2.new(1, -44, 0, 15),
		BackgroundTransparency = 1,
		Text = T("loader.detail", "Setting up your local visual session."),
		TextColor3 = Theme.SubText,
		TextSize = 9,
		Font = Enum.Font.GothamMedium,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 55,
		Parent = LoadingCard,
	})

	local LoadingHint = Create("TextLabel", {
		Position = UDim2.fromOffset(22, 228),
		Size = UDim2.new(1, -44, 0, 13),
		BackgroundTransparency = 1,
		Text = T("loader.hintProfile", "Resolving your Roblox profile."),
		TextColor3 = Theme.Muted,
		TextSize = 8,
		Font = Enum.Font.GothamMedium,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 55,
		Parent = LoadingCard,
	})

	local ProgressTrack = Create("Frame", {
		Name = "ProgressTrack",
		Position = UDim2.fromOffset(22, 252),
		Size = UDim2.new(1, -44, 0, 8),
		BackgroundColor3 = Theme.PurpleLight,
		BackgroundTransparency = 0.48,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 55,
		Parent = LoadingCard,
	})
	Corner(ProgressTrack, 99)

	local ProgressFill = Create("Frame", {
		Name = "ProgressFill",
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = Theme.Purple,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 56,
		Parent = ProgressTrack,
	})
	Corner(ProgressFill, 99)
	Gradient(ProgressFill, Theme.Peach, Theme.Lavender, 0, Theme.Purple)

	local LoadingPulse = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(8, 8),
		BackgroundColor3 = Theme.Canvas,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 57,
		Parent = ProgressFill,
	})
	Corner(LoadingPulse, 99)
	Stroke(LoadingPulse, Theme.Purple, 1, 0.16)

	local LoadingPercent = Create("TextLabel", {
		Position = UDim2.fromOffset(22, 269),
		Size = UDim2.fromOffset(48, 15),
		BackgroundTransparency = 1,
		Text = "0%",
		TextColor3 = Theme.Purple,
		TextSize = 9,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 55,
		Parent = LoadingCard,
	})

	local LoadingFooter = Create("TextLabel", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -22, 0, 269),
		Size = UDim2.fromOffset(250, 15),
		BackgroundTransparency = 1,
		Text = T("loader.footer", "SECURE LOCAL SESSION"),
		TextColor3 = Theme.Muted,
		TextSize = 7,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 55,
		Parent = LoadingCard,
	})

	local Destroyed = false

	local function SetBackgroundImage(AssetUri)
		if type(AssetUri) ~= "string" or AssetUri == "" or Destroyed then
			return
		end

		PanelImage.Image = AssetUri
		PanelImage.ImageTransparency = 0.06
	end

	local function FormatRange(Value)
		local Numeric = math.max(0, math.floor(tonumber(Value) or 0))
		if Numeric >= 1000 then
			return string.format("%.1fK", Numeric / 1000)
		end
		return tostring(Numeric)
	end

	local function SetSidebarStatus(Settings)
		Settings = type(Settings) == "table" and Settings or {}
		local Enabled = Settings.Enabled == true
		local Cues = 0

		for _, SettingName in ipairs({ "ShowNames", "ShowDistance", "ShowHealth" }) do
			if Settings[SettingName] == true then
				Cues = Cues + 1
			end
		end

		local StateColor = Enabled and Theme.Green or Theme.Purple
		SidebarStatusDot.BackgroundColor3 = StateColor
		SidebarStatusTitle.Text = Enabled and T("ui.sidebarActive", "ACTIVE") or T("ui.sidebarIdle", "STANDBY")
		SidebarStatusTitle.TextColor3 = Theme.Canvas
		SidebarRangeValue.Text = FormatRange(Settings.MaxDistance)
		SidebarCuesValue.Text = tostring(Cues) .. " / 3"

		Tween(WolfStage, 0.2, {
			BackgroundColor3 = Enabled and Theme.PurpleLight or Theme.Purple,
		})
	end

	local function SetTitleBarIcon(AssetUri)
		if type(AssetUri) ~= "string" or AssetUri == "" or Destroyed then
			return
		end

		WolfMarkImage.Image = AssetUri
		WolfMarkImage.ImageTransparency = 0
		WolfFallback.Visible = false
	end

	local LoadingFinished = false
	local LoadingCompletionQueued = false
	local LoadingTransitionComplete = false
	local LoadingAssetsStarted = false
	local LoadingVisualAssetsReady = false
	local LoadingFallbackVisible = false
	local LoadingAnimatedVisible = false
	local LoadingProgress = 0
	local LoadingStartedAt = os.clock()
	local LoadingFallbackRequest = 0
	local LoadingAnimatedRequest = 0
	local LoadingAnimationStarted = false
	local LoadingAtlasConnection = nil
	local LoadingAtlasWarningIssued = false
	local LoadingCompletionCallbacks = {}
	local LOADING_ATLAS_COLUMNS = 6
	local LOADING_ATLAS_FRAME_COUNT = 31
	local LOADING_ATLAS_FRAME_WIDTH = 320
	local LOADING_ATLAS_FRAME_HEIGHT = 170
	local LOADING_ATLAS_FRAME_INTERVAL = 1 / 12

	local function WarnLoadingAtlasOnce(Message)
		if LoadingAtlasWarningIssued then
			return
		end

		LoadingAtlasWarningIssued = true
		warn("[Nexa Loading] " .. tostring(Message))
	end

	local function SetLoadingProgress(Progress, Phase, Detail)
		if Destroyed then
			return
		end

		local Value = math.clamp(tonumber(Progress) or 0, 0, 1)
		LoadingProgress = math.max(LoadingProgress, Value)

		if type(Phase) == "string" and Phase ~= "" then
			LoadingPhase.Text = Phase
		end
		if type(Detail) == "string" and Detail ~= "" then
			LoadingDetail.Text = Detail
		end

		LoadingPercent.Text = string.format("%d%%", math.floor(LoadingProgress * 100 + 0.5))
		Tween(ProgressFill, 0.24, {
			Size = UDim2.new(LoadingProgress, 0, 1, 0),
		}, Enum.EasingStyle.Quint)
	end

	local function AwaitLoadedImage(ImageObject, RequestId, GetCurrentRequest, OnLoaded)
		-- PreloadAsync asks Roblox to resolve the assigned content immediately.  The
		-- actual gate below still uses IsLoaded; queue length is deliberately not
		-- treated as progress or readiness.
		task.spawn(function()
			if Destroyed or not ImageObject.Parent or GetCurrentRequest() ~= RequestId then
				return
			end

			pcall(function()
				ContentProvider:PreloadAsync({ ImageObject })
			end)
		end)

		task.spawn(function()
			-- IsLoaded can still describe the previous content during the assignment
			-- frame.  Starting on the following frame avoids treating assignment as
			-- successful rendering.
			task.wait()
			while not Destroyed and ImageObject.Parent and GetCurrentRequest() == RequestId do
				local ReadOk, IsLoaded = pcall(function()
					return ImageObject.IsLoaded
				end)
				if ReadOk and IsLoaded == true then
					OnLoaded()
					return
				end

				task.wait(0.05)
			end
		end)
	end

	local function MarkLoadingArtworkVisible(IsAnimated)
		-- Prefer the actual frame animation.  A decoded background remains a safe
		-- fallback, but receives a short grace period so a first-time atlas download
		-- is not hidden just because the smaller PNG won the network race.
		if IsAnimated then
			LoadingAnimatedVisible = true
			LoadingVisualAssetsReady = true
			return
		end

		LoadingFallbackVisible = true
		local GraceRemaining = math.max(0, 6 - (os.clock() - LoadingStartedAt))
		task.delay(GraceRemaining, function()
			if not Destroyed and LoadingFallbackVisible and not LoadingAnimatedVisible then
				WarnLoadingAtlasOnce("The wolf atlas was not ready in time; using the static wolf fallback.")
				LoadingVisualAssetsReady = true
			end
		end)
	end

	local function SetLoadingFallbackArtwork(AssetUri)
		if type(AssetUri) ~= "string" or AssetUri == "" or Destroyed then
			return false
		end

		LoadingFallbackRequest = LoadingFallbackRequest + 1
		local RequestId = LoadingFallbackRequest
		LoadingArtwork.ImageTransparency = 1
		local Assigned = pcall(function()
			LoadingArtwork.Image = AssetUri
		end)

		if not Assigned then
			return false
		end

		AwaitLoadedImage(LoadingArtwork, RequestId, function()
			return LoadingFallbackRequest
		end, function()
			if Destroyed or not LoadingArtwork.Parent or LoadingFallbackRequest ~= RequestId then
				return
			end

			local Fade = Tween(LoadingArtwork, 0.22, {
				ImageTransparency = 0.04,
			})
			Fade.Completed:Once(function()
				if not Destroyed and LoadingArtwork.Parent and LoadingFallbackRequest == RequestId then
					MarkLoadingArtworkVisible(false)
				end
			end)
		end)

		return true
	end

	local function DisconnectLoadingAtlasAnimation()
		local Connection = LoadingAtlasConnection
		LoadingAtlasConnection = nil
		LoadingAnimationStarted = false

		if Connection then
			Connection:Disconnect()
		end
	end

	local function SetLoadingAtlasFrame(FrameIndex)
		local ExactFrame = math.clamp(math.floor(FrameIndex), 0, LOADING_ATLAS_FRAME_COUNT - 1)
		local Column = ExactFrame % LOADING_ATLAS_COLUMNS
		local Row = math.floor(ExactFrame / LOADING_ATLAS_COLUMNS)
		LoadingAnimatedArtwork.ImageRectOffset = Vector2.new(
			Column * LOADING_ATLAS_FRAME_WIDTH,
			Row * LOADING_ATLAS_FRAME_HEIGHT
		)
	end

	local function StartLoadingAtlasAnimation(RequestId)
		if LoadingAnimationStarted or LoadingAtlasConnection then
			return
		end
		if not RunService or not RunService.RenderStepped then
			return
		end

		local FrameIndex = 0
		local Accumulator = 0
		LoadingAnimationStarted = true
		SetLoadingAtlasFrame(FrameIndex)

		LoadingAtlasConnection = RunService.RenderStepped:Connect(function(DeltaTime)
			if Destroyed
				or not LoadingAnimatedArtwork.Parent
				or LoadingAnimatedRequest ~= RequestId then
				DisconnectLoadingAtlasAnimation()
				return
			end

			Accumulator = Accumulator + math.max(0, tonumber(DeltaTime) or 0)
			local FramesElapsed = math.floor(Accumulator / LOADING_ATLAS_FRAME_INTERVAL)
			if FramesElapsed <= 0 then
				return
			end

			Accumulator = Accumulator - FramesElapsed * LOADING_ATLAS_FRAME_INTERVAL
			FrameIndex = (FrameIndex + FramesElapsed) % LOADING_ATLAS_FRAME_COUNT
			SetLoadingAtlasFrame(FrameIndex)
		end)
	end

	local function SetLoadingAnimatedArtwork(AssetUri)
		if type(AssetUri) ~= "string" or AssetUri == "" or Destroyed then
			return false
		end

		DisconnectLoadingAtlasAnimation()
		LoadingAnimatedRequest = LoadingAnimatedRequest + 1
		local RequestId = LoadingAnimatedRequest
		LoadingAnimatedArtwork.ImageTransparency = 1
		LoadingAnimatedArtwork.ImageRectOffset = Vector2.new(0, 0)
		local Assigned = pcall(function()
			LoadingAnimatedArtwork.Image = AssetUri
		end)

		if not Assigned then
			return false
		end

		AwaitLoadedImage(LoadingAnimatedArtwork, RequestId, function()
			return LoadingAnimatedRequest
		end, function()
			if Destroyed or not LoadingAnimatedArtwork.Parent or LoadingAnimatedRequest ~= RequestId then
				return
			end

			local Fade = Tween(LoadingAnimatedArtwork, 0.22, {
				ImageTransparency = 0.04,
			})
			StartLoadingAtlasAnimation(RequestId)
			Fade.Completed:Once(function()
				if not Destroyed and LoadingAnimatedArtwork.Parent and LoadingAnimatedRequest == RequestId then
					MarkLoadingArtworkVisible(true)
				end
			end)
		end)
		task.delay(12, function()
			if not Destroyed
				and LoadingAnimatedArtwork.Parent
				and LoadingAnimatedRequest == RequestId
				and not LoadingAnimatedVisible then
				WarnLoadingAtlasOnce("The wolf atlas did not decode; using the static wolf fallback.")
			end
		end)

		return true
	end

	local function StartVisualAssets()
		if LoadingAssetsStarted then
			return
		end

		LoadingAssetsStarted = true
		if type(LoadAsset) ~= "function" then
			return
		end

		task.spawn(function()
			local Success, AssetUri = pcall(LoadAsset, "LoadingScreenWolfAtlas")
			if Success and type(AssetUri) == "string" and AssetUri ~= "" then
				SetLoadingAnimatedArtwork(AssetUri)
			else
				WarnLoadingAtlasOnce("The wolf atlas could not be resolved; using the static wolf fallback.")
			end
		end)

		task.spawn(function()
			local Success, AssetUri = pcall(LoadAsset, "WolfBackground")
			if Success and type(AssetUri) == "string" and AssetUri ~= "" then
				SetLoadingFallbackArtwork(AssetUri)
				SetBackgroundImage(AssetUri)
			end
		end)

		task.spawn(function()
			local Success, AssetUri = pcall(LoadAsset, "WolfBarIcon")
			if Success and type(AssetUri) == "string" and AssetUri ~= "" then
				SetTitleBarIcon(AssetUri)
			end
		end)
	end

	local function FlushLoadingCompletionCallbacks()
		local Callbacks = LoadingCompletionCallbacks
		LoadingCompletionCallbacks = {}

		for _, Callback in ipairs(Callbacks) do
			pcall(Callback)
		end
	end

	local function CompleteLoading(Instant, OnComplete)
		if type(Instant) == "function" and OnComplete == nil then
			OnComplete = Instant
			Instant = false
		end

		if type(OnComplete) == "function" and not Destroyed then
			if LoadingTransitionComplete then
				task.defer(function()
					pcall(OnComplete)
				end)
			else
				table.insert(LoadingCompletionCallbacks, OnComplete)
			end
		end

		if Destroyed or LoadingTransitionComplete or LoadingFinished or LoadingCompletionQueued then
			return
		end

		LoadingCompletionQueued = true

		local MinimumVisibleTime = Instant and 0 or 4
		local RemainingTime = math.max(0, MinimumVisibleTime - (os.clock() - LoadingStartedAt))
		task.delay(RemainingTime, function()
			if Destroyed or not LoadingOverlay.Parent then
				return
			end
			SetLoadingProgress(
				1,
				T("loader.ready", "YOUR WORKSPACE IS READY"),
				T("loader.readyDetail", "Opening your NEXA command deck.")
			)
			LoadingFinished = true

			LoadingBlocker.Active = false
			WindowStack.Visible = true
			WindowStack.GroupTransparency = 1
			MainScale.Scale = 0.93

			local MainFade = Tween(WindowStack, 0.34, {
				GroupTransparency = 0,
			}, Enum.EasingStyle.Quint)
			Tween(MainScale, 0.42, {
				Scale = 1,
			}, Enum.EasingStyle.Back)
			Tween(WindowStack, 0.42, {
				Position = UDim2.new(0.5, 0, 0.5, 0),
			}, Enum.EasingStyle.Back)

			local OverlayHidden = false
			local MainVisible = false
			local function FinishTransition()
				if Destroyed or LoadingTransitionComplete or not OverlayHidden or not MainVisible then
					return
				end

				LoadingTransitionComplete = true
				FlushLoadingCompletionCallbacks()
			end

			MainFade.Completed:Once(function()
				if Destroyed then
					return
				end

				WindowStack.GroupTransparency = 0
				MainVisible = WindowStack.Visible == true and Main.Visible == true
				FinishTransition()
			end)

			local Fade = Tween(LoadingOverlay, 0.28, {
				GroupTransparency = 1,
			}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			Fade.Completed:Once(function()
				DisconnectLoadingAtlasAnimation()
				if not Destroyed and LoadingOverlay.Parent then
					LoadingOverlay:Destroy()
				end

				if Destroyed then
					return
				end

				OverlayHidden = LoadingOverlay.Parent == nil
				FinishTransition()
			end)
		end)
	end

	local function DestroyLoading()
		LoadingCompletionQueued = true
		LoadingFinished = true
		DisconnectLoadingAtlasAnimation()
		table.clear(LoadingCompletionCallbacks)
		if LoadingOverlay.Parent then
			LoadingOverlay:Destroy()
		end
	end

	local LoadingHints = {
		T("loader.hintProfile", "Resolving your Roblox profile."),
		T("loader.hintAssets", "Loading the wolf visual assets."),
		T("loader.hintEngine", "Calibrating the visual engine."),
		T("loader.hintControls", "Preparing responsive controls."),
	}

	-- Mobile layout: phones and tablets have no mouse and a much smaller
	-- viewport, so the fixed 804x494 deck is shrunk to stay fully usable.
	local REFERENCE_WINDOW_SIZE = Vector2.new(804, 494)
	local IsTouchDevice = false
	local FitConnection = nil
	local CurrentFitScale = 1

	do
		local Ok, TouchEnabled, MouseEnabled = pcall(function()
			return UserInputService and UserInputService.TouchEnabled, UserInputService and UserInputService.MouseEnabled
		end)
		IsTouchDevice = Ok and TouchEnabled == true and MouseEnabled ~= true
	end

	local function getFitScale()
		if not IsTouchDevice then
			return 1
		end

		local Camera = workspace.CurrentCamera
		if not Camera then
			return CurrentFitScale
		end

		local ViewportSize = Camera.ViewportSize
		if not ViewportSize or ViewportSize.X <= 0 or ViewportSize.Y <= 0 then
			return CurrentFitScale
		end

		local WidthFit = (ViewportSize.X - 24) / REFERENCE_WINDOW_SIZE.X
		local HeightFit = (ViewportSize.Y - 24) / REFERENCE_WINDOW_SIZE.Y
		return math.clamp(math.min(WidthFit, HeightFit), 0.25, 1)
	end

	local function ApplyFitScale()
		local NextFit = getFitScale()
		if NextFit == CurrentFitScale then
			return
		end

		CurrentFitScale = NextFit
		FitScale.Scale = NextFit
		if LoadingOverlay.Parent then
			LoadingScale.Scale = 0.96 * NextFit
		end
	end

	if RunService and RunService.RenderStepped then
		FitConnection = RunService.RenderStepped:Connect(ApplyFitScale)
	end
	ApplyFitScale()

	task.defer(function()
		if not Destroyed then
			Tween(LoadingScale, 0.36, {
				Scale = CurrentFitScale,
			}, Enum.EasingStyle.Back)
		end
	end)

	task.spawn(function()
		local Index = 1
		while not Destroyed and not LoadingFinished and LoadingOverlay.Parent do
			LoadingHint.Text = LoadingHints[Index]
			LoadingHint.TextTransparency = 0.22
			Tween(LoadingHint, 0.18, {
				TextTransparency = 0,
			})

			Index = (Index % #LoadingHints) + 1
			task.wait(1.1)
		end
	end)

	task.spawn(function()
		while not Destroyed and not LoadingFinished and LoadingOverlay.Parent do
			Tween(LoadingPulse, 0.55, {
				BackgroundTransparency = 0.18,
			})
			task.wait(0.55)
			Tween(LoadingPulse, 0.55, {
				BackgroundTransparency = 0.58,
			})
			task.wait(0.55)
		end
	end)

	-- Both layers drift together, so switching from the PNG fallback to the loaded
	-- atlas never produces a visible jump.
	task.spawn(function()
		while not Destroyed and not LoadingFinished and LoadingOverlay.Parent do
			Tween(LoadingArtwork, 1.7, {
				Position = UDim2.new(0, -10, 0, -5),
				Size = UDim2.new(1, 20, 1, 10),
			}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			Tween(LoadingAnimatedArtwork, 1.7, {
				Position = UDim2.new(0, -10, 0, -5),
				Size = UDim2.new(1, 20, 1, 10),
			}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			task.wait(1.7)
			Tween(LoadingArtwork, 1.7, {
				Position = UDim2.fromOffset(0, 0),
				Size = UDim2.fromScale(1, 1),
			}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			Tween(LoadingAnimatedArtwork, 1.7, {
				Position = UDim2.fromOffset(0, 0),
				Size = UDim2.fromScale(1, 1),
			}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			task.wait(1.7)
		end
	end)

	local function SetSystemState(Enabled)
		local Color = Enabled and Theme.Green or Theme.Purple
		StatusDot.BackgroundColor3 = Color
		StatusHalo.BackgroundColor3 = Color
		StatusText.Text = Enabled and T("common.enabled", "ACTIVE") or T("common.ready", "READY")
		StatusText.TextColor3 = Enabled and Theme.Text or Theme.SubText
		Tween(StatusPill, 0.2, {
			BackgroundColor3 = Enabled and Theme.Surface2 or Theme.Glass,
		})
	end

	local function Destroy()
		if Destroyed then
			return
		end

		Destroyed = true
		if FitConnection then
			FitConnection:Disconnect()
			FitConnection = nil
		end
		DestroyLoading()

		if ScreenGui.Parent then
			ScreenGui:Destroy()
		end
	end

	return {
		ScreenGui = ScreenGui,
		Root = Root,
		Backdrop = Backdrop,
		WindowStack = WindowStack,
		Main = Main,
		MainScale = MainScale,
		Header = Header,
		Body = ContentSurface,
		TabRail = TabRail,
		PageHolder = PageHolder,
		SubTabRail = SubTabRail,
		SetSubNavigationVisible = SetSubNavigationVisible,
		HeaderKicker = HeaderKicker,
		HeaderTitle = HeaderTitle,
		HeaderSub = HeaderSub,
		HeaderAccentText = HeaderAccentText,
		StatusPill = StatusPill,
		StatusText = StatusText,
		StatusDot = StatusDot,
		StatusHalo = StatusHalo,
		MinimizeButton = MinimizeButton,
		CloseButton = CloseButton,
		CloseIdleColor = Theme.Glass,
		RestorePill = RestorePill,
		RestoreButton = RestoreButton,
		RestoreCloseButton = RestoreCloseButton,
		SetBackgroundImage = SetBackgroundImage,
		SetTitleBarIcon = SetTitleBarIcon,
		SetSystemState = SetSystemState,
		SetSidebarStatus = SetSidebarStatus,
		SidebarStatusButton = SidebarStatusButton,
		Loading = {
			SetProgress = SetLoadingProgress,
			StartVisualAssets = StartVisualAssets,
			IsVisualAssetsReady = function()
				return LoadingVisualAssetsReady
			end,
			Complete = CompleteLoading,
			Destroy = DestroyLoading,
		},
		Destroy = Destroy,
	}
end

return Shell
