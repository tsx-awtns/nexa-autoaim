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
			"ESP Control",
			"Schneller Zugriff auf deine sichtbaren Marker.",
			"01",
		},
		Targets = {
			"Ziel Filter",
			"Lege fest, wen die Wolf View markiert.",
			"02",
		},
		Visuals = {
			"Darstellung",
			"Passe Tiefe, Bewegung und Klarheit an.",
			"03",
		},
		Range = {
			"Reichweite",
			"Bestimme den sichtbaren Erfassungsbereich.",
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
		Pages[Name] = Page
		return Page
	end

	local function AddIconFrame(Parent, Position, Size, Color)
		return Create("Frame", {
			Position = Position,
			Size = Size,
			BackgroundColor3 = Color,
			BorderSizePixel = 0,
			Active = false,
			Parent = Parent,
		})
	end

	local function CreateIcon(Parent, Name)
		local Icon = Create("Frame", {
			Name = Name .. "Icon",
			Position = UDim2.fromOffset(12, 12),
			Size = UDim2.fromOffset(18, 18),
			BackgroundTransparency = 1,
			Active = false,
			Parent = Parent,
		})
		local Fills = {}
		local Strokes = {}

		local function Fill(Position, Size, Radius)
			local Part = AddIconFrame(Icon, Position, Size, Theme.Muted)

			if Radius then
				Corner(Part, Radius)
			end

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
				Parent = Icon,
			})
			Corner(Part, Radius)
			table.insert(Strokes, Stroke(Part, Theme.Muted, 1.5, 0))
			return Part
		end

		if Name == "Overview" then
			Fill(UDim2.fromOffset(2, 2), UDim2.fromOffset(6, 6), 2)
			Fill(UDim2.fromOffset(10, 2), UDim2.fromOffset(6, 6), 2)
			Fill(UDim2.fromOffset(2, 10), UDim2.fromOffset(6, 6), 2)
			Fill(UDim2.fromOffset(10, 10), UDim2.fromOffset(6, 6), 2)
		elseif Name == "Targets" then
			Ring(UDim2.fromOffset(2, 2), UDim2.fromOffset(14, 14), 99)
			Fill(UDim2.fromOffset(8, 0), UDim2.fromOffset(2, 18), 1)
			Fill(UDim2.fromOffset(0, 8), UDim2.fromOffset(18, 2), 1)
			Fill(UDim2.fromOffset(7, 7), UDim2.fromOffset(4, 4), 99)
		elseif Name == "Visuals" then
			local Eye = Fill(UDim2.fromOffset(1, 5), UDim2.fromOffset(16, 8), 99)
			Eye.BackgroundTransparency = 0.15
			Fill(UDim2.fromOffset(6, 6), UDim2.fromOffset(6, 6), 99)
		elseif Name == "Range" then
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

	local ActivePill = Create("Frame", {
		Name = "ActiveTab",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundColor3 = Theme.Purple,
		BorderSizePixel = 0,
		Active = false,
		Parent = TabRail,
	})
	Corner(ActivePill, 13)
	Stroke(ActivePill, Theme.Canvas, 1, 0.55)
	Gradient(ActivePill, Theme.Peach, Theme.Lavender, 0, Theme.Purple)

	local function SetIconColor(Icon, Color)
		for _, Part in ipairs(Icon.Fills) do
			Part.BackgroundColor3 = Color
		end

		for _, Line in ipairs(Icon.Strokes) do
			Line.Color = Color
		end
	end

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
			local Color = Active and Theme.Canvas or Theme.Text

			Tween(Data.Title, 0.18, {
				TextColor3 = Color,
			})
			SetIconColor(Data.Icon, Active and Theme.Canvas or Theme.Purple)
			Tween(Data.IconSlot, 0.18, {
				BackgroundColor3 = Active and Theme.Canvas or Theme.Surface2,
				BackgroundTransparency = Active and 0.68 or 0.2,
			})
		end

		local Index = Buttons[Name].Index
		Tween(ActivePill, 0.28, {
			Position = UDim2.fromOffset(0, (Index - 1) * 48),
		}, Enum.EasingStyle.Quint)

		Refs.HeaderTitle.Text = Info[1]
		Refs.HeaderSub.Text = Info[2]
		Refs.HeaderAccentText.Text = "NODE " .. Info[3]
		CurrentPage = Name
	end

	local function CreateNavButton(Name, Index)
		local Button = Create("TextButton", {
			Name = Name,
			Position = UDim2.fromOffset(0, (Index - 1) * 48),
			Size = UDim2.new(1, 0, 0, 42),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			Active = true,
			Parent = TabRail,
		})

		local IconSlot = Create("Frame", {
			Position = UDim2.fromOffset(9, 9),
			Size = UDim2.fromOffset(24, 24),
			BackgroundColor3 = Theme.Surface2,
			BackgroundTransparency = 0.2,
			BorderSizePixel = 0,
			Active = false,
			Parent = Button,
		})
		Corner(IconSlot, 9)

		local Icon = CreateIcon(IconSlot, Name)

		local Title = Create("TextLabel", {
			Position = UDim2.fromOffset(42, 0),
			Size = UDim2.new(1, -48, 1, 0),
			BackgroundTransparency = 1,
			Text = Name,
			TextColor3 = Theme.Text,
			TextSize = 10,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = Button,
		})

		Track(Button.Activated:Connect(function()
			SwitchPage(Name)
		end))

		Track(Button.MouseEnter:Connect(function()
			if CurrentPage ~= Name then
				Tween(IconSlot, 0.15, {
					BackgroundColor3 = Theme.Lavender,
					BackgroundTransparency = 0.48,
				})
			end
		end))

		Track(Button.MouseLeave:Connect(function()
			if CurrentPage ~= Name then
				Tween(IconSlot, 0.15, {
					BackgroundColor3 = Theme.Surface2,
					BackgroundTransparency = 0.2,
				})
			end
		end))

		Buttons[Name] = {
			Title = Title,
			Icon = Icon,
			IconSlot = IconSlot,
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
