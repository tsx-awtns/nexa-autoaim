local Shell = {}

function Shell.create(Context, Theme, Primitives, LoadAsset)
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

	-- A native ImageLabel cannot render a raw GitHub URL.  The loader supplies an
	-- executor-local asset URI when available; this light gradient is the fallback.
	local SceneImage = Create("ImageLabel", {
		Name = "WolfBackground",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
		Active = false,
		Parent = Root,
	})

	local Backdrop = Create("Frame", {
		Name = "PastelWash",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		Parent = Root,
	})
	Gradient(Backdrop, Theme.Background, Theme.Background2, 115, Theme.Peach)

	-- Keeping the shadows and panel in one movable stack prevents the deck from
	-- visually splitting apart when the player drags it.
	local WindowStack = Create("CanvasGroup", {
		Name = "WindowStack",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 18),
		Size = UDim2.fromOffset(812, 502),
		BackgroundTransparency = 1,
		Parent = Root,
	})
	local MainScale = Scale(WindowStack, 0.92)

	local ShadowFar = Create("Frame", {
		Name = "DepthShadowFar",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 15),
		Size = UDim2.fromOffset(792, 482),
		BackgroundColor3 = Theme.Shadow,
		BackgroundTransparency = 0.7,
		BorderSizePixel = 0,
		Parent = WindowStack,
	})
	Corner(ShadowFar, 28)

	local ShadowNear = Create("Frame", {
		Name = "DepthShadowNear",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 8),
		Size = UDim2.fromOffset(786, 476),
		BackgroundColor3 = Theme.Shadow,
		BackgroundTransparency = 0.82,
		BorderSizePixel = 0,
		Parent = WindowStack,
	})
	Corner(ShadowNear, 27)

	local Main = Create("Frame", {
		Name = "NexaWolfDeck",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(780, 470),
		BackgroundColor3 = Theme.Glass,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = WindowStack,
	})
	Corner(Main, 26)
	Stroke(Main, Theme.Stroke, 1, 0.3)
	Gradient(Main, Theme.Glass, Theme.Surface, 125, Theme.Glass)

	Create("UISizeConstraint", {
		MinSize = Vector2.new(620, 405),
		MaxSize = Vector2.new(780, 470),
		Parent = Main,
	})

	local EdgeLight = Create("Frame", {
		Name = "IridescentEdge",
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 0, 3),
		BackgroundColor3 = Theme.Peach,
		BackgroundTransparency = 0.18,
		BorderSizePixel = 0,
		Parent = Main,
	})
	Corner(EdgeLight, 26)
	Gradient(EdgeLight, Theme.Peach, Theme.Lavender, 0, Theme.Purple)

	local Header = Create("Frame", {
		Name = "Chrome",
		Size = UDim2.new(1, 0, 0, 60),
		BackgroundColor3 = Theme.Canvas,
		BackgroundTransparency = 0.22,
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
		BackgroundTransparency = 0.52,
		BorderSizePixel = 0,
		Parent = Header,
	})
	Gradient(HeaderLine, Theme.Peach, Theme.Lavender, 0, Theme.Purple)

	local Brand = Create("Frame", {
		Name = "WolfBrand",
		Position = UDim2.fromOffset(16, 10),
		Size = UDim2.fromOffset(142, 40),
		BackgroundTransparency = 1,
		Parent = Header,
	})

	local WolfMark = Create("Frame", {
		Name = "WolfMark",
		Size = UDim2.fromOffset(40, 40),
		BackgroundColor3 = Theme.Purple,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = Brand,
	})
	Corner(WolfMark, 13)
	Stroke(WolfMark, Theme.Stroke, 1, 0.3)
	Gradient(WolfMark, Theme.Peach, Theme.Lavender, 120, Theme.Purple)

	local WolfMarkImage = Create("ImageLabel", {
		Name = "WolfPortrait",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
		Active = false,
		Parent = WolfMark,
	})

	local WolfFallback = Create("TextLabel", {
		Name = "WolfFallback",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "N",
		TextColor3 = Theme.Canvas,
		TextSize = 20,
		Font = Enum.Font.GothamBlack,
		Parent = WolfMark,
	})

	local BrandTitle = Create("TextLabel", {
		Position = UDim2.fromOffset(50, 1),
		Size = UDim2.fromOffset(82, 22),
		BackgroundTransparency = 1,
		Text = "NEXA",
		TextColor3 = Theme.Text,
		TextSize = 17,
		Font = Enum.Font.GothamBlack,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = Brand,
	})

	local BrandSub = Create("TextLabel", {
		Position = UDim2.fromOffset(51, 23),
		Size = UDim2.fromOffset(88, 13),
		BackgroundTransparency = 1,
		Text = "WOLF VIEW",
		TextColor3 = Theme.Purple,
		TextSize = 7,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = Brand,
	})

	local TabRail = Create("Frame", {
		Name = "TabRail",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, -18, 0.5, 0),
		Size = UDim2.fromOffset(330, 34),
		BackgroundColor3 = Theme.Surface2,
		BackgroundTransparency = 0.06,
		BorderSizePixel = 0,
		Parent = Header,
	})
	Corner(TabRail, 12)
	Stroke(TabRail, Theme.Stroke, 1, 0.45)

	local StatusPill = Create("Frame", {
		Name = "SystemStatus",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -87, 0.5, 0),
		Size = UDim2.fromOffset(86, 28),
		BackgroundColor3 = Theme.Surface,
		BorderSizePixel = 0,
		Parent = Header,
	})
	Corner(StatusPill, 99)
	Stroke(StatusPill, Theme.Stroke, 1, 0.45)

	local StatusHalo = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(15, 14),
		Size = UDim2.fromOffset(9, 9),
		BackgroundColor3 = Theme.Purple,
		BackgroundTransparency = 0.72,
		BorderSizePixel = 0,
		Parent = StatusPill,
	})
	Corner(StatusHalo, 99)

	local StatusDot = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(15, 14),
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = Theme.Purple,
		BorderSizePixel = 0,
		Parent = StatusPill,
	})
	Corner(StatusDot, 99)

	local StatusText = Create("TextLabel", {
		Position = UDim2.fromOffset(26, 0),
		Size = UDim2.new(1, -30, 1, 0),
		BackgroundTransparency = 1,
		Text = "READY",
		TextColor3 = Theme.SubText,
		TextSize = 8,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = StatusPill,
	})

	local MinimizeButton = Create("TextButton", {
		Name = "Minimize",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -49, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = Theme.Surface,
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
	Stroke(MinimizeButton, Theme.Stroke, 1, 0.45)

	local CloseButton = Create("TextButton", {
		Name = "Close",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -15, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = Theme.Surface,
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
	Stroke(CloseButton, Theme.Stroke, 1, 0.45)

	local Body = Create("CanvasGroup", {
		Name = "Body",
		Position = UDim2.fromOffset(0, 60),
		Size = UDim2.new(1, 0, 1, -60),
		BackgroundTransparency = 1,
		Parent = Main,
	})

	local ContentHeader = Create("Frame", {
		Name = "PageHeader",
		Position = UDim2.fromOffset(22, 15),
		Size = UDim2.new(1, -44, 0, 54),
		BackgroundTransparency = 1,
		Parent = Body,
	})

	Create("TextLabel", {
		Size = UDim2.new(1, -92, 0, 12),
		BackgroundTransparency = 1,
		Text = "NEXA / WOLF COMMAND DECK",
		TextColor3 = Theme.Purple,
		TextSize = 7,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = ContentHeader,
	})

	local HeaderTitle = Create("TextLabel", {
		Position = UDim2.fromOffset(0, 11),
		Size = UDim2.new(1, -92, 0, 22),
		BackgroundTransparency = 1,
		Text = "Sentinel Core",
		TextColor3 = Theme.Text,
		TextSize = 19,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = ContentHeader,
	})

	local HeaderSub = Create("TextLabel", {
		Position = UDim2.fromOffset(0, 33),
		Size = UDim2.new(1, -92, 0, 14),
		BackgroundTransparency = 1,
		Text = "A bright, unified view of your visual settings.",
		TextColor3 = Theme.SubText,
		TextSize = 9,
		Font = Enum.Font.GothamMedium,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = ContentHeader,
	})

	local HeaderAccent = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(78, 25),
		BackgroundColor3 = Theme.Purple,
		BorderSizePixel = 0,
		Parent = ContentHeader,
	})
	Corner(HeaderAccent, 10)
	Gradient(HeaderAccent, Theme.Peach, Theme.Lavender, 0, Theme.Purple)

	local HeaderAccentText = Create("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "WOLF 01",
		TextColor3 = Theme.Canvas,
		TextSize = 7,
		Font = Enum.Font.GothamBold,
		Parent = HeaderAccent,
	})

	local BodyDivider = Create("Frame", {
		Position = UDim2.fromOffset(22, 76),
		Size = UDim2.new(1, -44, 0, 1),
		BackgroundColor3 = Theme.Stroke,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		Parent = Body,
	})

	local PageHolder = Create("Frame", {
		Name = "PageHost",
		Position = UDim2.fromOffset(20, 90),
		Size = UDim2.new(1, -40, 1, -104),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = Body,
	})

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
		Text = "NEXA  •  RESTORE",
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

		SceneImage.Image = AssetUri
		SceneImage.ImageTransparency = 0.08
		WolfMarkImage.Image = AssetUri
		WolfMarkImage.ImageTransparency = 0
		WolfFallback.Visible = false
	end

	local function SetSystemState(Enabled)
		local Color = Enabled and Theme.Green or Theme.Purple
		StatusDot.BackgroundColor3 = Color
		StatusHalo.BackgroundColor3 = Color
		StatusText.Text = Enabled and "ACTIVE" or "READY"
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

		Tween(Backdrop, 0.34, {
			BackgroundTransparency = 0.46,
		}, Enum.EasingStyle.Quad)

		Tween(Root, 0.32, {
			GroupTransparency = 0,
		}, Enum.EasingStyle.Quint)

		Tween(MainScale, 0.46, {
			Scale = 1,
		}, Enum.EasingStyle.Back)

		Tween(WindowStack, 0.46, {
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
	end

	return {
		ScreenGui = ScreenGui,
		Root = Root,
		Backdrop = Backdrop,
		WindowStack = WindowStack,
		Main = Main,
		MainScale = MainScale,
		Header = Header,
		Body = Body,
		TabRail = TabRail,
		PageHolder = PageHolder,
		HeaderTitle = HeaderTitle,
		HeaderSub = HeaderSub,
		HeaderAccentText = HeaderAccentText,
		StatusPill = StatusPill,
		StatusText = StatusText,
		StatusDot = StatusDot,
		StatusHalo = StatusHalo,
		MinimizeButton = MinimizeButton,
		CloseButton = CloseButton,
		CloseIdleColor = Theme.Surface,
		RestorePill = RestorePill,
		RestoreButton = RestoreButton,
		RestoreCloseButton = RestoreCloseButton,
		SetBackgroundImage = SetBackgroundImage,
		SetSystemState = SetSystemState,
		Destroy = Destroy,
	}
end

return Shell
