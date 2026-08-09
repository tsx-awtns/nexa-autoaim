local Navigator = {}

function Navigator.create(Refs, Theme, Primitives)
	local Create = Primitives.Create
	local Corner = Primitives.Corner
	local Stroke = Primitives.Stroke
	local Gradient = Primitives.Gradient
	local Tween = Primitives.Tween
	local PageHolder = Refs.PageHolder
	local TabRail = Refs.TabRail
	local Connections = {}
	local Pages = {}
	local Buttons = {}
	local CurrentPage = nil
	local Destroyed = false

	local PageTitles = {
		Overview = {
			"Sentinel Core",
			"One cohesive command deck for your visual intelligence.",
			"01",
		},
		Targets = {
			"Target Protocol",
			"Define exactly who enters the wolf's field of view.",
			"02",
		},
		Visuals = {
			"Visual Atmosphere",
			"Shape the color, depth and motion of every marker.",
			"03",
		},
		Range = {
			"Perception Range",
			"Balance reach, clarity and performance with precision.",
			"04",
		},
	}

	local function Track(Connection)
		table.insert(Connections, Connection)
		return Connection
	end

	local PageLayout = Create("UIPageLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		EasingStyle = Enum.EasingStyle.Quint,
		EasingDirection = Enum.EasingDirection.Out,
		TweenTime = 0.34,
		Animated = true,
		Padding = UDim.new(0, 0),
		Parent = PageHolder,
	})

	local function CreatePage(Name, Order)
		local Page = Create("ScrollingFrame", {
			Name = Name,
			LayoutOrder = Order,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = Theme.Lavender,
			ScrollBarImageTransparency = 0.28,
			ScrollBarInset = Enum.ScrollBarInset.None,
			Parent = PageHolder,
		})

		Create("UIListLayout", {
			Padding = UDim.new(0, 12),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = Page,
		})

		Create("UIPadding", {
			PaddingTop = UDim.new(0, 3),
			PaddingBottom = UDim.new(0, 24),
			PaddingLeft = UDim.new(0, 3),
			PaddingRight = UDim.new(0, 8),
			Parent = Page,
		})

		Pages[Name] = Page
		return Page
	end

	local ActivePill = Create("Frame", {
		Name = "ActiveTab",
		Position = UDim2.new(0, 4, 0, 4),
		Size = UDim2.new(0.25, -8, 1, -8),
		BackgroundColor3 = Theme.Purple,
		BorderSizePixel = 0,
		Parent = TabRail,
	})
	Corner(ActivePill, 11)
	Stroke(ActivePill, Theme.Stroke, 1, 0.78)
	Gradient(ActivePill, Theme.Peach, Theme.Lavender, 0, Theme.Purple)

	local function SwitchPage(Name)
		if Destroyed or CurrentPage == Name then
			return
		end

		local Page = Pages[Name]
		local Info = PageTitles[Name]

		if not Page or not Info then
			return
		end

		Page.CanvasPosition = Vector2.new(0, 0)
		PageLayout:JumpTo(Page)

		for ButtonName, Data in pairs(Buttons) do
			local Active = ButtonName == Name

			Tween(Data.Title, 0.18, {
				TextColor3 = Active and Theme.Text or Theme.Muted,
			})

			Tween(Data.Icon, 0.18, {
				TextColor3 = Active and Theme.Text or Theme.SubText,
			})
		end

		local Index = Buttons[Name].Index
		Tween(ActivePill, 0.28, {
			Position = UDim2.new((Index - 1) * 0.25, 4, 0, 4),
		}, Enum.EasingStyle.Quint)

		Refs.HeaderTitle.Text = Info[1]
		Refs.HeaderSub.Text = Info[2]
		Refs.HeaderAccentText.Text = "WOLF // " .. Info[3]
		CurrentPage = Name
	end

	local function CreateNavButton(Name, Icon, Index)
		local Button = Create("TextButton", {
			Name = Name,
			Position = UDim2.new((Index - 1) * 0.25, 0, 0, 0),
			Size = UDim2.new(0.25, 0, 1, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			Parent = TabRail,
		})

		local IconLabel = Create("TextLabel", {
			Position = UDim2.fromOffset(11, 0),
			Size = UDim2.fromOffset(15, 40),
			BackgroundTransparency = 1,
			Text = Icon,
			TextColor3 = Theme.SubText,
			TextSize = 12,
			Font = Enum.Font.GothamBold,
			Parent = Button,
		})

		local Title = Create("TextLabel", {
			Position = UDim2.fromOffset(28, 0),
			Size = UDim2.new(1, -32, 1, 0),
			BackgroundTransparency = 1,
			Text = Name,
			TextColor3 = Theme.Muted,
			TextSize = 9,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = Button,
		})

		Track(Button.Activated:Connect(function()
			SwitchPage(Name)
		end))

		Track(Button.MouseEnter:Connect(function()
			if CurrentPage ~= Name then
				Tween(Title, 0.15, {
					TextColor3 = Theme.Text,
				})
			end
		end))

		Track(Button.MouseLeave:Connect(function()
			if CurrentPage ~= Name then
				Tween(Title, 0.15, {
					TextColor3 = Theme.Muted,
				})
			end
		end))

		Buttons[Name] = {
			Button = Button,
			Title = Title,
			Icon = IconLabel,
			Index = Index,
		}
	end

	CreateNavButton("Overview", "◈", 1)
	CreateNavButton("Targets", "◎", 2)
	CreateNavButton("Visuals", "✦", 3)
	CreateNavButton("Range", "⌁", 4)

	CreatePage("Overview", 1)
	CreatePage("Targets", 2)
	CreatePage("Visuals", 3)
	CreatePage("Range", 4)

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
		PageTitles = PageTitles,
		SwitchPage = SwitchPage,
		GetCurrentPageInfo = function()
			return CurrentPage and PageTitles[CurrentPage] or nil
		end,
		Destroy = Destroy,
	}
end

return Navigator
