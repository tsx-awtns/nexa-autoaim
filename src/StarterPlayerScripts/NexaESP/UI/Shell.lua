local Shell = {}

function Shell.create(Context, Theme, Primitives, LoadAsset, I18n)
	local Create = Primitives.Create
	local Corner = Primitives.Corner
	local Stroke = Primitives.Stroke
	local Gradient = Primitives.Gradient
	local Tween = Primitives.Tween
	local Scale = Primitives.Scale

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
		GroupTransparency = 1,
		Parent = ScreenGui,
	})

	local WindowStack = Create("CanvasGroup", {
		Name = "WindowStack",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 16),
		Size = UDim2.fromOffset(804, 494),
		BackgroundTransparency = 1,
		Parent = Root,
	})
	local MainScale = Scale(WindowStack, 0.93)

	local ShadowFar = Create("Frame", {
		Name = "DepthShadowFar",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 16),
		Size = UDim2.fromOffset(792, 482),
		BackgroundColor3 = Theme.Shadow,
		BackgroundTransparency = 0.72,
		BorderSizePixel = 0,
		Parent = WindowStack,
	})
	Corner(ShadowFar, 30)

	local ShadowNear = Create("Frame", {
		Name = "DepthShadowNear",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 8),
		Size = UDim2.fromOffset(786, 476),
		BackgroundColor3 = Theme.Shadow,
		BackgroundTransparency = 0.83,
		BorderSizePixel = 0,
		Parent = WindowStack,
	})
	Corner(ShadowNear, 29)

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
		Name = "WolfStage",
		Position = UDim2.fromOffset(10, 248),
		Size = UDim2.new(1, -20, 1, -260),
		BackgroundColor3 = Theme.Purple,
		BackgroundTransparency = 0.22,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = NavigationSurface,
	})
	Corner(WolfStage, 15)
	Stroke(WolfStage, Theme.Canvas, 1, 0.52)
	Gradient(WolfStage, Theme.Peach, Theme.Lavender, 125, Theme.Purple)

	local WolfStageImage = Create("ImageLabel", {
		Name = "WolfArtwork",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
		Active = false,
		Parent = WolfStage,
	})
	Corner(WolfStageImage, 15)

	local StageOverlay = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Ink,
		BackgroundTransparency = 0.58,
		BorderSizePixel = 0,
		Active = false,
		Parent = WolfStage,
	})
	Corner(StageOverlay, 15)
	Gradient(StageOverlay, Theme.Ink, Theme.Purple, 120)

	Create("TextLabel", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 10, 1, -20),
		Size = UDim2.new(1, -20, 0, 11),
		BackgroundTransparency = 1,
		Text = T("ui.wolfView", "WOLF VIEW"),
		TextColor3 = Theme.Canvas,
		TextSize = 8,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = WolfStage,
	})

	Create("TextLabel", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 10, 1, -8),
		Size = UDim2.new(1, -20, 0, 9),
		BackgroundTransparency = 1,
		Text = T("ui.localSignal", "LOCAL SIGNAL"),
		TextColor3 = Theme.Lavender,
		TextSize = 6,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = WolfStage,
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

	local Destroyed = false

	local function SetBackgroundImage(AssetUri)
		if type(AssetUri) ~= "string" or AssetUri == "" or Destroyed then
			return
		end

		PanelImage.Image = AssetUri
		PanelImage.ImageTransparency = 0.06
		WolfStageImage.Image = AssetUri
		WolfStageImage.ImageTransparency = 0.08
	end

	local function SetTitleBarIcon(AssetUri)
		if type(AssetUri) ~= "string" or AssetUri == "" or Destroyed then
			return
		end

		WolfMarkImage.Image = AssetUri
		WolfMarkImage.ImageTransparency = 0
		WolfFallback.Visible = false
	end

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

		if ScreenGui.Parent then
			ScreenGui:Destroy()
		end
	end

	task.defer(function()
		if Destroyed then
			return
		end

		Tween(Root, 0.3, {
			GroupTransparency = 0,
		}, Enum.EasingStyle.Quint)

		Tween(MainScale, 0.44, {
			Scale = 1,
		}, Enum.EasingStyle.Back)

		Tween(WindowStack, 0.44, {
			Position = UDim2.new(0.5, 0, 0.5, 0),
		}, Enum.EasingStyle.Back)
	end)

	if type(LoadAsset) == "function" then
		task.spawn(function()
			local Success, AssetUri = pcall(LoadAsset, "WolfBackground")

			if Success then
				SetBackgroundImage(AssetUri)
			end
		end)

		task.spawn(function()
			local Success, AssetUri = pcall(LoadAsset, "WolfBarIcon")

			if Success then
				SetTitleBarIcon(AssetUri)
			end
		end)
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
		Destroy = Destroy,
	}
end

return Shell
