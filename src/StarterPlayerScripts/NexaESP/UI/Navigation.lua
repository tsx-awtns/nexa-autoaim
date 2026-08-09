local Navigator = {}

function Navigator.create(Refs, Theme, Primitives, I18n)
	local Create = Primitives.Create
	local Corner = Primitives.Corner
	local Stroke = Primitives.Stroke
	local Gradient = Primitives.Gradient
	local Tween = Primitives.Tween
	local Scale = Primitives.Scale
	local PageHolder = Refs.PageHolder
	local TabRail = Refs.TabRail
	local SubTabRail = Refs.SubTabRail
	local Connections = {}
	local Pages = {}
	local TopButtons = {}
	local EspButtons = {}
	local EspTabOrder = { "Overview", "Targets", "Engine", "Range", "ThirdEye" }
	local CurrentMain = nil
	local CurrentEsp = nil
	local Destroyed = false
	local Layer = {
		MainRail = 10,
		MainPill = 11,
		MainButton = 12,
		MainIconSlot = 13,
		MainIcon = 14,
		MainIconPart = 15,
		MainText = 14,
		EspRail = 20,
		EspRailBackdrop = 21,
		EspPill = 22,
		EspButton = 23,
		EspIconSlot = 24,
		EspIcon = 25,
	}

	-- ScreenGui uses sibling-based Z ordering. Keep each interactive rail on a
	-- deliberate layer so its transparent buttons cannot fall behind the
	-- decorative selection pill or neighboring page content.
	TabRail.Active = true
	TabRail.ZIndex = Layer.MainRail
	SubTabRail.Active = true
	SubTabRail.ZIndex = Layer.EspRail
	-- Shell used to provide a nearly-white CanvasGroup background here.  With
	-- transparent TextButtons above it the rail could look like an empty spacer
	-- on bright themes.  Navigation owns the rail chrome instead, so every
	-- visible pixel is part of an actual tab state.
	SubTabRail.BackgroundTransparency = 1

	local MainInfo = {
		Home = {
			KickerKey = "home.eyebrow",
			Kicker = "NEXA / COMMAND CENTER",
			TitleKey = "nav.home",
			Title = "Home",
			SubtitleKey = "home.returning",
			Subtitle = "Your workspace is ready.",
			Badge = "HOME",
		},
		ESP = {
			KickerKey = "esp.eyebrow",
			Kicker = "NEXA / ESP MODULE",
			TitleKey = "esp.title",
			Title = "ESP Control",
			SubtitleKey = "esp.description",
			Subtitle = "Configure the visual intelligence module.",
			Badge = "ESP",
		},
		AutoAim = {
			KickerKey = "autoAim.eyebrow",
			Kicker = "NEXA / AIM MODULE",
			TitleKey = "autoAim.title",
			Title = "Auto Aim",
			SubtitleKey = "autoAim.description",
			Subtitle = "Configure local camera guidance for your own game.",
			Badge = "AIM",
		},
		Settings = {
			KickerKey = "settings.eyebrow",
			Kicker = "NEXA / PREFERENCES",
			TitleKey = "settings.title",
			Title = "Settings",
			SubtitleKey = "settings.description",
			Subtitle = "Personalize your NEXA interface.",
			Badge = "SET",
		},
	}

	local EspInfo = {
		Overview = {
			KickerKey = "esp.eyebrow",
			Kicker = "NEXA / ESP MODULE",
			TitleKey = "esp.overview",
			Title = "ESP Overview",
			SubtitleKey = "esp.description",
			Subtitle = "Core visual marker controls in one place.",
			Badge = "ESP 01",
		},
		Targets = {
			KickerKey = "esp.eyebrow",
			Kicker = "NEXA / ESP MODULE",
			TitleKey = "esp.targets",
			Title = "Target Filters",
			SubtitleKey = "esp.targetsHint",
			Subtitle = "Choose the players that enter your field of view.",
			Badge = "ESP 02",
		},
		Engine = {
			KickerKey = "engine.eyebrow",
			Kicker = "NEXA / ESP ENGINE",
			TitleKey = "nav.engine",
			Title = "Engine",
			SubtitleKey = "engine.description",
			Subtitle = "Tune rendering depth, pulse and marker clarity.",
			Badge = "ESP 03",
		},
		Range = {
			KickerKey = "esp.eyebrow",
			Kicker = "NEXA / ESP MODULE",
			TitleKey = "esp.range",
			Title = "Range",
			SubtitleKey = "esp.rangeHint",
			Subtitle = "Set the maximum visual acquisition distance.",
			Badge = "ESP 04",
		},
		ThirdEye = {
			KickerKey = "thirdEye.eyebrow",
			Kicker = "NEXA / PERIPHERAL AWARENESS",
			TitleKey = "thirdEye.title",
			Title = "Third Eye",
			SubtitleKey = "thirdEye.description",
			Subtitle = "Keep discreet peripheral cues for players outside your view.",
			Badge = "ESP 05",
		},
	}

	local function T(Key, Fallback, Parameters)
		if type(Key) ~= "string" or Key == "" then
			return Fallback
		end

		if type(I18n) ~= "table" then
			return Fallback
		end

		local Translate = I18n.t or I18n.Translate

		if type(Translate) ~= "function" then
			return Fallback
		end

		local Success, Result = pcall(Translate, I18n, Key, Parameters)

		if Success and type(Result) == "string" and Result ~= "" and Result ~= Key and Result ~= ("[" .. Key .. "]") then
			return Result
		end

		return Fallback
	end

	local function Track(Connection)
		table.insert(Connections, Connection)
		return Connection
	end

	local function CreatePage(Name, Order)
		local Page = Create("ScrollingFrame", {
			Name = Name,
			LayoutOrder = Order,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			VerticalScrollBarInset = Enum.ScrollBarInset.None,
			HorizontalScrollBarInset = Enum.ScrollBarInset.None,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = Theme.Purple,
			ScrollBarImageTransparency = 0.34,
			Active = true,
			Visible = false,
			Parent = PageHolder,
		})

		Create("UIListLayout", {
			Padding = UDim.new(0, 10),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = Page,
		})

		Create("UIPadding", {
			PaddingTop = UDim.new(0, 2),
			PaddingBottom = UDim.new(0, 18),
			PaddingLeft = UDim.new(0, 2),
			PaddingRight = UDim.new(0, 8),
			Parent = Page,
		})

		Scale(Page, 1).Name = "PageScale"
		return Page
	end

	local function AddIconFrame(Parent, Position, Size, Color, Radius)
		local Part = Create("Frame", {
			Position = Position,
			Size = Size,
			BackgroundColor3 = Color,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = Layer.MainIconPart,
			Parent = Parent,
		})

		if Radius then
			Corner(Part, Radius)
		end

		return Part
	end

	local function CreateIcon(Parent, Name)
		-- The old 18px icon was placed at 12,12 inside a 24px slot.  This
		-- centered 18px canvas keeps every native icon aligned.
		local Icon = Create("Frame", {
			Name = Name .. "Icon",
			Position = UDim2.fromOffset(3, 3),
			Size = UDim2.fromOffset(18, 18),
			BackgroundTransparency = 1,
			Active = false,
			ZIndex = Layer.MainIcon,
			Parent = Parent,
		})
		local Fills = {}
		local Strokes = {}

		local function Fill(Position, Size, Radius)
			local Part = AddIconFrame(Icon, Position, Size, Theme.Purple, Radius)
			table.insert(Fills, Part)
			return Part
		end

		local function Ring(Position, Size, Radius)
			local Part = Create("Frame", {
				Position = Position,
				Size = Size,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = Layer.MainIconPart,
				Parent = Icon,
			})
			Corner(Part, Radius)
			table.insert(Strokes, Stroke(Part, Theme.Purple, 1.5, 0))
		end

		if Name == "Home" then
			Fill(UDim2.fromOffset(2, 2), UDim2.fromOffset(6, 6), 2)
			Fill(UDim2.fromOffset(10, 2), UDim2.fromOffset(6, 6), 2)
			Fill(UDim2.fromOffset(2, 10), UDim2.fromOffset(6, 6), 2)
			Fill(UDim2.fromOffset(10, 10), UDim2.fromOffset(6, 6), 2)
		elseif Name == "ESP" then
			Ring(UDim2.fromOffset(2, 2), UDim2.fromOffset(14, 14), 99)
			Fill(UDim2.fromOffset(8, 0), UDim2.fromOffset(2, 18), 1)
			Fill(UDim2.fromOffset(0, 8), UDim2.fromOffset(18, 2), 1)
			Fill(UDim2.fromOffset(7, 7), UDim2.fromOffset(4, 4), 99)
		elseif Name == "AutoAim" then
			Ring(UDim2.fromOffset(3, 3), UDim2.fromOffset(12, 12), 99)
			Fill(UDim2.fromOffset(8, 0), UDim2.fromOffset(2, 5), 1)
			Fill(UDim2.fromOffset(8, 13), UDim2.fromOffset(2, 5), 1)
			Fill(UDim2.fromOffset(0, 8), UDim2.fromOffset(5, 2), 1)
			Fill(UDim2.fromOffset(13, 8), UDim2.fromOffset(5, 2), 1)
		elseif Name == "Settings" then
			Fill(UDim2.fromOffset(1, 3), UDim2.fromOffset(16, 2), 1)
			Fill(UDim2.fromOffset(1, 8), UDim2.fromOffset(16, 2), 1)
			Fill(UDim2.fromOffset(1, 13), UDim2.fromOffset(16, 2), 1)
			Fill(UDim2.fromOffset(4, 1), UDim2.fromOffset(4, 6), 99)
			Fill(UDim2.fromOffset(11, 6), UDim2.fromOffset(4, 6), 99)
			Fill(UDim2.fromOffset(7, 11), UDim2.fromOffset(4, 6), 99)
		end

		return {
			Fills = Fills,
			Strokes = Strokes,
		}
	end

	local function SetIconColor(Icon, Color)
		for _, Part in ipairs(Icon.Fills) do
			Part.BackgroundColor3 = Color
		end

		for _, Line in ipairs(Icon.Strokes) do
			Line.Color = Color
		end
	end

	local function UpdateHeader(Info)
		Refs.HeaderKicker.Text = T(Info.KickerKey, Info.Kicker)
		Refs.HeaderTitle.Text = T(Info.TitleKey, Info.Title)
		Refs.HeaderSub.Text = T(Info.SubtitleKey, Info.Subtitle)
		Refs.HeaderAccentText.Text = Info.Badge
	end

	local function ShowOnly(Page)
		for _, Candidate in ipairs({
			Pages.Home,
			Pages.AutoAim,
			Pages.Settings,
			Pages.ESP.Overview,
			Pages.ESP.Targets,
			Pages.ESP.Engine,
			Pages.ESP.Range,
			Pages.ESP.ThirdEye,
		}) do
			Candidate.Visible = Candidate == Page
		end

		Page.CanvasPosition = Vector2.new(0, 0)
		local PageScale = Page:FindFirstChild("PageScale")

		if PageScale then
			PageScale.Scale = 0.985
			Tween(PageScale, 0.24, {
				Scale = 1,
			}, Enum.EasingStyle.Quint)
		end
	end

	local MainActivePill = Create("Frame", {
		Name = "MainActiveTab",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundColor3 = Theme.Purple,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = Layer.MainPill,
		Parent = TabRail,
	})
	Corner(MainActivePill, 13)
	Stroke(MainActivePill, Theme.Canvas, 1, 0.55)
	Gradient(MainActivePill, Theme.Peach, Theme.Lavender, 0, Theme.Purple)

	local EspRailBackdrop = Create("Frame", {
		Name = "EspSubTabBackdrop",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Surface2,
		BackgroundTransparency = 0.04,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = Layer.EspRailBackdrop,
		Parent = SubTabRail,
	})
	Corner(EspRailBackdrop, 10)
	Stroke(EspRailBackdrop, Theme.StrokeSoft, 1, 0.22)
	Gradient(EspRailBackdrop, Theme.Surface2, Theme.Lavender, 0, Theme.Peach)

	local EspActivePill = Create("Frame", {
		Name = "EspActiveTab",
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.new(1 / #EspTabOrder, -4, 1, -4),
		BackgroundColor3 = Theme.Purple,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = Layer.EspPill,
		Parent = SubTabRail,
	})
	Corner(EspActivePill, 8)
	Stroke(EspActivePill, Theme.Canvas, 1, 0.5)
	Gradient(EspActivePill, Theme.Peach, Theme.Lavender, 0, Theme.Purple)

	local function RefreshMainButtons(Name)
		for ButtonName, Data in pairs(TopButtons) do
			local Active = ButtonName == Name
			Tween(Data.Title, 0.16, {
				TextColor3 = Active and Theme.Canvas or Theme.Text,
			})
			Tween(Data.IconSlot, 0.16, {
				BackgroundColor3 = Active and Theme.Canvas or Theme.Surface2,
				BackgroundTransparency = Active and 0.68 or 0.2,
			})
			SetIconColor(Data.Icon, Active and Theme.Canvas or Theme.Purple)
		end

		Tween(MainActivePill, 0.26, {
			Position = UDim2.fromOffset(0, (TopButtons[Name].Index - 1) * 48),
		}, Enum.EasingStyle.Quint)
	end

	local function RefreshEspButtons(Name)
		for ButtonName, Data in pairs(EspButtons) do
			local Active = ButtonName == Name
			Tween(Data.Button, 0.15, {
				TextColor3 = Active and Theme.Canvas or Theme.Text,
				BackgroundColor3 = Theme.Surface,
				BackgroundTransparency = Active and 1 or 0.35,
			})
			Tween(Data.Stroke, 0.15, {
				Color = Active and Theme.PurpleLight or Theme.StrokeSoft,
				Transparency = Active and 1 or 0.36,
			})
			Tween(Data.IconSlot, 0.15, {
				BackgroundColor3 = Active and Theme.Canvas or Theme.Lavender,
				BackgroundTransparency = Active and 0.62 or 0.42,
			})
			SetIconColor(Data.Icon, Active and Theme.Canvas or Theme.Purple)
			Tween(Data.Scale, 0.12, { Scale = 1 })
		end

		local TabCount = #EspTabOrder
		Tween(EspActivePill, 0.22, {
			Position = UDim2.new((EspButtons[Name].Index - 1) / TabCount, 2, 0, 2),
		}, Enum.EasingStyle.Quint)
	end

	local SwitchMain
	local function SwitchEspPage(Name, FromMainSwitch)
		if Destroyed or not Pages.ESP[Name] then
			return
		end

		if not FromMainSwitch and CurrentMain ~= "ESP" then
			SwitchMain("ESP", Name)
			return
		end

		if CurrentEsp == Name and CurrentMain == "ESP" and not FromMainSwitch then
			return
		end

		CurrentEsp = Name
		ShowOnly(Pages.ESP[Name])
		UpdateHeader(EspInfo[Name])
		RefreshEspButtons(Name)
	end

	SwitchMain = function(Name, EspPage)
		if Destroyed or not MainInfo[Name] then
			return
		end

		if Name == "ESP" then
			CurrentMain = "ESP"
			Refs.SetSubNavigationVisible(true)
			RefreshMainButtons(Name)
			SwitchEspPage(EspPage or CurrentEsp or "Overview", true)
			return
		end

		if CurrentMain == Name then
			return
		end

		CurrentMain = Name
		Refs.SetSubNavigationVisible(false)
		RefreshMainButtons(Name)
		ShowOnly(Pages[Name])
		UpdateHeader(MainInfo[Name])
	end

	local function CreateTopButton(Name, Index)
		local Button = Create("TextButton", {
			Name = Name,
			Position = UDim2.fromOffset(0, (Index - 1) * 48),
			Size = UDim2.new(1, 0, 0, 42),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			Active = true,
			Selectable = true,
			ZIndex = Layer.MainButton,
			Parent = TabRail,
		})

		local IconSlot = Create("Frame", {
			Position = UDim2.fromOffset(9, 9),
			Size = UDim2.fromOffset(24, 24),
			BackgroundColor3 = Theme.Surface2,
			BackgroundTransparency = 0.2,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = Layer.MainIconSlot,
			Parent = Button,
		})
		Corner(IconSlot, 9)

		local Title = Create("TextLabel", {
			Position = UDim2.fromOffset(42, 0),
			Size = UDim2.new(1, -48, 1, 0),
			BackgroundTransparency = 1,
			Text = Name == "Home" and T("nav.home", "Home")
				or Name == "ESP" and T("nav.esp", "ESP")
				or Name == "AutoAim" and T("nav.autoAim", "Auto Aim")
				or T("nav.settings", "Settings"),
			TextColor3 = Theme.Text,
			TextSize = Name == "AutoAim" and 9 or 10,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
			Active = false,
			ZIndex = Layer.MainText,
			Parent = Button,
		})

		local Icon = CreateIcon(IconSlot, Name)
		Track(Button.Activated:Connect(function()
			SwitchMain(Name)
		end))

		Track(Button.MouseEnter:Connect(function()
			if CurrentMain ~= Name then
				Tween(IconSlot, 0.15, {
					BackgroundColor3 = Theme.Lavender,
					BackgroundTransparency = 0.42,
				})
			end
		end))

		Track(Button.MouseLeave:Connect(function()
			if CurrentMain ~= Name then
				Tween(IconSlot, 0.15, {
					BackgroundColor3 = Theme.Surface2,
					BackgroundTransparency = 0.2,
				})
			end
		end))

		TopButtons[Name] = {
			Index = Index,
			Title = Title,
			IconSlot = IconSlot,
			Icon = Icon,
		}
	end

	local function CreateEspIcon(Parent, Name)
		local Icon = Create("Frame", {
			Name = Name .. "SubIcon",
			Position = UDim2.new(0.5, -35, 0.5, -5),
			Size = UDim2.fromOffset(10, 10),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = Layer.EspIcon,
			Parent = Parent,
		})
		local Fills = {}
		local Strokes = {}

		local function Fill(Position, Size, Radius)
			local Part = Create("Frame", {
				Position = Position,
				Size = Size,
				BackgroundColor3 = Theme.Purple,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = Layer.EspIcon,
				Parent = Icon,
			})
			Corner(Part, Radius or 2)
			table.insert(Fills, Part)
			return Part
		end

		local function Ring(Position, Size)
			local Part = Create("Frame", {
				Position = Position,
				Size = Size,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = Layer.EspIcon,
				Parent = Icon,
			})
			Corner(Part, 99)
			table.insert(Strokes, Stroke(Part, Theme.Purple, 1.15, 0))
			return Part
		end

		if Name == "Overview" then
			Fill(UDim2.fromOffset(0, 0), UDim2.fromOffset(4, 4), 1)
			Fill(UDim2.fromOffset(6, 0), UDim2.fromOffset(4, 4), 1)
			Fill(UDim2.fromOffset(0, 6), UDim2.fromOffset(4, 4), 1)
			Fill(UDim2.fromOffset(6, 6), UDim2.fromOffset(4, 4), 1)
		elseif Name == "Targets" then
			Ring(UDim2.fromOffset(1, 1), UDim2.fromOffset(8, 8))
			Fill(UDim2.fromOffset(4, 0), UDim2.fromOffset(2, 10), 1)
			Fill(UDim2.fromOffset(0, 4), UDim2.fromOffset(10, 2), 1)
		elseif Name == "Engine" then
			Fill(UDim2.fromOffset(0, 1), UDim2.fromOffset(10, 2), 1)
			Fill(UDim2.fromOffset(0, 4), UDim2.fromOffset(10, 2), 1)
			Fill(UDim2.fromOffset(0, 7), UDim2.fromOffset(10, 2), 1)
			Fill(UDim2.fromOffset(2, 0), UDim2.fromOffset(2, 4), 99)
			Fill(UDim2.fromOffset(6, 3), UDim2.fromOffset(2, 4), 99)
			Fill(UDim2.fromOffset(3, 6), UDim2.fromOffset(2, 4), 99)
		elseif Name == "Range" then
			Fill(UDim2.fromOffset(0, 4), UDim2.fromOffset(10, 2), 1)
			Fill(UDim2.fromOffset(1, 1), UDim2.fromOffset(1, 8), 1)
			Fill(UDim2.fromOffset(4, 3), UDim2.fromOffset(1, 4), 1)
			Fill(UDim2.fromOffset(8, 1), UDim2.fromOffset(1, 8), 1)
		else -- Third Eye
			Ring(UDim2.fromOffset(0, 2), UDim2.fromOffset(10, 6))
			Fill(UDim2.fromOffset(4, 4), UDim2.fromOffset(2, 2), 99)
		end

		return {
			Fills = Fills,
			Strokes = Strokes,
		}
	end

	local function CreateEspButton(Name, Index)
		local TabCount = #EspTabOrder
		local Button = Create("TextButton", {
			Name = Name,
			Position = UDim2.new((Index - 1) / TabCount, 2, 0, 2),
			Size = UDim2.new(1 / TabCount, -4, 1, -4),
			BackgroundColor3 = Theme.Surface,
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			Text = Name == "Overview" and T("esp.overview", "Overview")
				or Name == "Targets" and T("esp.targets", "Targets")
				or Name == "Engine" and T("nav.engine", "Engine")
				or Name == "Range" and T("esp.range", "Range")
				or T("thirdEye.title", "Third Eye"),
			TextColor3 = Theme.Text,
			TextSize = 8,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			AutoButtonColor = false,
			Active = true,
			Selectable = true,
			Visible = true,
			ZIndex = Layer.EspButton,
			Parent = SubTabRail,
		})
		Corner(Button, 8)
		local ButtonStroke = Stroke(Button, Theme.StrokeSoft, 1, 0.36)
		local IconSlot = Create("Frame", {
			Name = Name .. "SubIconSlot",
			Position = UDim2.new(0.5, -37, 0.5, -7),
			Size = UDim2.fromOffset(13, 13),
			BackgroundColor3 = Theme.Lavender,
			BackgroundTransparency = 0.42,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = Layer.EspIconSlot,
			Parent = Button,
		})
		Corner(IconSlot, 5)
		local Icon = CreateEspIcon(Button, Name)
		local ButtonScale = Scale(Button, 1)

		Track(Button.Activated:Connect(function()
			SwitchEspPage(Name)
		end))

		Track(Button.MouseEnter:Connect(function()
			if Destroyed or CurrentEsp == Name then
				return
			end

			Tween(Button, 0.14, {
				BackgroundColor3 = Theme.Lavender,
				BackgroundTransparency = 0.08,
			})
			Tween(ButtonStroke, 0.14, {
				Color = Theme.PurpleLight,
				Transparency = 0.04,
			})
			Tween(IconSlot, 0.14, {
				BackgroundColor3 = Theme.Canvas,
				BackgroundTransparency = 0.22,
			})
			Tween(ButtonScale, 0.14, { Scale = 1.025 })
		end))

		Track(Button.MouseLeave:Connect(function()
			if Destroyed or CurrentEsp == Name then
				return
			end

			Tween(Button, 0.14, {
				BackgroundColor3 = Theme.Surface,
				BackgroundTransparency = 0.35,
			})
			Tween(ButtonStroke, 0.14, {
				Color = Theme.StrokeSoft,
				Transparency = 0.36,
			})
			Tween(IconSlot, 0.14, {
				BackgroundColor3 = Theme.Lavender,
				BackgroundTransparency = 0.42,
			})
			Tween(ButtonScale, 0.14, { Scale = 1 })
		end))

		Track(Button.InputBegan:Connect(function(Input)
			if not Destroyed and (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) then
				Tween(ButtonScale, 0.08, { Scale = 0.96 })
			end
		end))

		Track(Button.InputEnded:Connect(function(Input)
			if not Destroyed and (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) then
				Tween(ButtonScale, 0.12, { Scale = CurrentEsp == Name and 1 or 1.025 })
			end
		end))

		EspButtons[Name] = {
			Index = Index,
			Button = Button,
			Stroke = ButtonStroke,
			IconSlot = IconSlot,
			Icon = Icon,
			Scale = ButtonScale,
		}
	end

	CreateTopButton("Home", 1)
	CreateTopButton("ESP", 2)
	CreateTopButton("AutoAim", 3)
	CreateTopButton("Settings", 4)

	for Index, Name in ipairs(EspTabOrder) do
		CreateEspButton(Name, Index)
	end

	Pages.Home = CreatePage("Home", 1)
	Pages.ESP = {
		Overview = CreatePage("ESPOverview", 2),
		Targets = CreatePage("ESPTargets", 3),
		Engine = CreatePage("ESPEngine", 4),
		Range = CreatePage("ESPRange", 5),
		ThirdEye = CreatePage("ESPThirdEye", 6),
	}
	Pages.AutoAim = CreatePage("AutoAim", 7)
	Pages.Settings = CreatePage("Settings", 8)

	local function Destroy()
		if Destroyed then
			return
		end

		Destroyed = true

		for _, Connection in ipairs(Connections) do
			Connection:Disconnect()
		end

		table.clear(Connections)
	end

	return {
		Pages = Pages,
		SwitchPage = SwitchMain,
		SwitchEspPage = SwitchEspPage,
		OpenSection = SwitchMain,
		GetCurrentPageInfo = function()
			if CurrentMain == "ESP" then
				return CurrentEsp and EspInfo[CurrentEsp] or MainInfo.ESP
			end

			return CurrentMain and MainInfo[CurrentMain] or nil
		end,
		Destroy = Destroy,
	}
end

return Navigator
