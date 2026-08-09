local Navigator = {}

function Navigator.create(Refs, Theme, Primitives)
	local Create = Primitives.Create
	local Corner = Primitives.Corner
	local Stroke = Primitives.Stroke
	local Gradient = Primitives.Gradient
	local Tween = Primitives.Tween
	local Scale = Primitives.Scale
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
			"A bright, unified view of your visual settings.",
			"01",
		},
		Targets = {
			"Target Protocol",
			"Choose exactly who enters the wolf's field of view.",
			"02",
		},
		Visuals = {
			"Visual Atmosphere",
			"Refine depth and movement without losing clarity.",
			"03",
		},
		Range = {
			"Perception Range",
			"Set a clear horizon for the visual field.",
			"04",
		},
	}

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
			ScrollBarImageTransparency = 0.32,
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
			PaddingBottom = UDim.new(0, 22),
			PaddingLeft = UDim.new(0, 2),
			PaddingRight = UDim.new(0, 8),
			Parent = Page,
		})

		Scale(Page, 1).Name = "PageScale"
		Pages[Name] = Page
		return Page
	end

	local ActivePill = Create("Frame", {
		Name = "ActiveTab",
		Position = UDim2.new(0, 3, 0, 3),
		Size = UDim2.new(0.25, -6, 1, -6),
		BackgroundColor3 = Theme.Purple,
		BorderSizePixel = 0,
		Parent = TabRail,
	})
	Corner(ActivePill, 10)
	Stroke(ActivePill, Theme.Stroke, 1, 0.35)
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

		for PageName, Candidate in pairs(Pages) do
			Candidate.Visible = PageName == Name
		end

		Page.CanvasPosition = Vector2.new(0, 0)
		local PageScale = Page:FindFirstChild("PageScale")

		if PageScale then
			PageScale.Scale = 0.985
			Tween(PageScale, 0.24, {
				Scale = 1,
			}, Enum.EasingStyle.Quint)
		end

		for ButtonName, Data in pairs(Buttons) do
			local Active = ButtonName == Name
			Tween(Data.Title, 0.18, {
				TextColor3 = Active and Theme.Text or Theme.Muted,
			})
			Tween(Data.Dot, 0.18, {
				BackgroundColor3 = Active and Theme.Purple or Theme.Muted,
				BackgroundTransparency = Active and 0 or 0.55,
			})
		end

		local Index = Buttons[Name].Index
		Tween(ActivePill, 0.28, {
			Position = UDim2.new((Index - 1) * 0.25, 3, 0, 3),
		}, Enum.EasingStyle.Quint)

		Refs.HeaderTitle.Text = Info[1]
		Refs.HeaderSub.Text = Info[2]
		Refs.HeaderAccentText.Text = "WOLF " .. Info[3]
		CurrentPage = Name
	end

	local function CreateNavButton(Name, Index)
		local Button = Create("TextButton", {
			Name = Name,
			Position = UDim2.new((Index - 1) * 0.25, 0, 0, 0),
			Size = UDim2.new(0.25, 0, 1, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			Active = true,
			Parent = TabRail,
		})

		local Dot = Create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 10, 0.5, 0),
			Size = UDim2.fromOffset(5, 5),
			BackgroundColor3 = Theme.Muted,
			BackgroundTransparency = 0.55,
			BorderSizePixel = 0,
			Parent = Button,
		})
		Corner(Dot, 99)

		local Title = Create("TextLabel", {
			Position = UDim2.fromOffset(20, 0),
			Size = UDim2.new(1, -24, 1, 0),
			BackgroundTransparency = 1,
			Text = Name,
			TextColor3 = Theme.Muted,
			TextSize = 8,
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
			Dot = Dot,
			Index = Index,
		}
	end

	CreateNavButton("Overview", 1)
	CreateNavButton("Targets", 2)
	CreateNavButton("Visuals", 3)
	CreateNavButton("Range", 4)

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
