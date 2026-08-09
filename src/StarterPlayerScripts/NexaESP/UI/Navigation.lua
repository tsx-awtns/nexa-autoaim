local Navigator = {}

function Navigator.create(Refs, Theme, Primitives)
	local PageHolder = Refs.PageHolder
	local HeaderTitle = Refs.HeaderTitle
	local HeaderSub = Refs.HeaderSub
	local Navigation = Refs.Navigation
	local Create = Primitives.Create
	local Corner = Primitives.Corner
	local Gradient = Primitives.Gradient
	local Tween = Primitives.Tween

	local Pages = {}
	local NavButtons = {}
	
	--==================================================
	-- CREATE PAGE
	--==================================================
	
	local function CreatePage(Name)
		local Page = Create("ScrollingFrame", {
			Name = Name,
	
			Size =
				UDim2.fromScale(
					1,
					1
				),
	
			BackgroundTransparency = 1,
	
			BorderSizePixel = 0,
	
			CanvasSize =
				UDim2.new(),
	
			AutomaticCanvasSize =
				Enum.AutomaticSize.Y,
	
			ScrollBarThickness = 3,
	
			ScrollBarImageColor3 =
				Theme.Purple,
	
			Visible = false,
	
			Parent = PageHolder,
		})
	
		local PageLayout =
			Create("UIListLayout", {
				Padding =
					UDim.new(
						0,
						10
					),
	
				SortOrder =
					Enum.SortOrder.LayoutOrder,
	
				Parent = Page,
			})
	
		local PagePadding =
			Create("UIPadding", {
				PaddingBottom =
					UDim.new(
						0,
						18
					),
	
				Parent = Page,
			})
	
		local Scale =
			Create("UIScale", {
				Scale = 1,
	
				Parent = Page,
			})
	
		Pages[Name] = {
			Frame = Page,
			Scale = Scale,
		}
	
		return Page
	end
	
	--==================================================
	-- NAV BUTTON
	--==================================================
	
	local CurrentPage = nil
	
	local PageTitles = {
		Overview = {
			"ESP Overview",
			"Master controls and player information",
		},
	
		Targets = {
			"Target Filters",
			"Choose which players should be visualized",
		},
	
		Visuals = {
			"Visual Settings",
			"Configure highlights, colors and animations",
		},
	
		Range = {
			"Range & Transparency",
			"Fine tune rendering distance and visibility",
		},
	}
	
	local function SwitchPage(Name)
		if CurrentPage == Name then
			return
		end
	
		for PageName, PageData in pairs(Pages) do
			PageData.Frame.Visible =
				PageName == Name
	
			if PageName == Name then
				PageData.Scale.Scale = 0.965
	
				Tween(
					PageData.Scale,
					0.25,
					{
						Scale = 1
					},
					Enum.EasingStyle.Quint
				)
			end
		end
	
		for ButtonName, Data in pairs(NavButtons) do
			local Active =
				ButtonName == Name
	
			Tween(
				Data.Button,
				0.18,
				{
					BackgroundTransparency =
						Active
						and 0
						or 1,
	
					BackgroundColor3 =
						Active
						and Theme.Surface2
						or Theme.Sidebar
				}
			)
	
			Tween(
				Data.Text,
				0.18,
				{
					TextColor3 =
						Active
						and Theme.Text
						or Theme.SubText
				}
			)
	
			Data.Indicator.Visible =
				Active
		end
	
		CurrentPage = Name
	
		local Info =
			PageTitles[Name]
	
		HeaderTitle.Text =
			Info[1]
	
		HeaderSub.Text =
			Info[2]
	end
	
	local function CreateNavButton(
		Name,
		Icon
	)
	
		local Button = Create("TextButton", {
			Size =
				UDim2.new(
					1,
					0,
					0,
					47
				),
	
			BackgroundColor3 =
				Theme.Surface2,
	
			BackgroundTransparency = 1,
	
			Text = "",
	
			AutoButtonColor = false,
	
			Parent = Navigation,
		})
	
		Corner(
			Button,
			13
		)
	
		local Indicator = Create("Frame", {
			Position =
				UDim2.fromOffset(
					0,
					11
				),
	
			Size =
				UDim2.fromOffset(
					3,
					25
				),
	
			BackgroundColor3 =
				Theme.Purple,
	
			BorderSizePixel = 0,
	
			Visible = false,
	
			Parent = Button,
		})
	
		Corner(
			Indicator,
			99
		)
	
		Gradient(
			Indicator,
			Theme.Pink,
			Theme.Purple,
			90
		)
	
		local IconLabel = Create("TextLabel", {
			Position =
				UDim2.fromOffset(
					15,
					0
				),
	
			Size =
				UDim2.fromOffset(
					26,
					47
				),
	
			BackgroundTransparency = 1,
	
			Text = Icon,
	
			TextColor3 =
				Theme.SubText,
	
			TextSize = 15,
	
			Font =
				Enum.Font.GothamBold,
	
			Parent = Button,
		})
	
		local Text = Create("TextLabel", {
			Position =
				UDim2.fromOffset(
					47,
					0
				),
	
			Size =
				UDim2.new(
					1,
					-55,
					1,
					0
				),
	
			BackgroundTransparency = 1,
	
			Text = Name,
	
			TextColor3 =
				Theme.SubText,
	
			TextSize = 12,
	
			Font =
				Enum.Font.GothamMedium,
	
			TextXAlignment =
				Enum.TextXAlignment.Left,
	
			Parent = Button,
		})
	
		Button.MouseButton1Click:Connect(
			function()
				SwitchPage(Name)
			end
		)
	
		Button.MouseEnter:Connect(
			function()
				if CurrentPage ~= Name then
					Tween(
						Button,
						0.15,
						{
							BackgroundTransparency =
								0.5,
	
							BackgroundColor3 =
								Theme.Surface
						}
					)
				end
			end
		)
	
		Button.MouseLeave:Connect(
			function()
				if CurrentPage ~= Name then
					Tween(
						Button,
						0.15,
						{
							BackgroundTransparency =
								1
						}
					)
				end
			end
		)
	
		NavButtons[Name] = {
			Button = Button,
			Text = Text,
			Indicator = Indicator,
		}
	end
	
	--==================================================
	-- CREATE NAVIGATION
	--==================================================
	
	CreateNavButton(
		"Overview",
		"◈"
	)
	
	CreateNavButton(
		"Targets",
		"◎"
	)
	
	CreateNavButton(
		"Visuals",
		"◇"
	)
	
	CreateNavButton(
		"Range",
		"◌"
	)
	
	--==================================================
	-- CREATE PAGES
	--==================================================
	
	local OverviewPage =
		CreatePage(
			"Overview"
		)
	
	local TargetsPage =
		CreatePage(
			"Targets"
		)
	
	local VisualsPage =
		CreatePage(
			"Visuals"
		)
	
	local RangePage =
		CreatePage(
			"Range"
		)
	

	return {
		Pages = {
			Overview = OverviewPage,
			Targets = TargetsPage,
			Visuals = VisualsPage,
			Range = RangePage,
		},
		PageTitles = PageTitles,
		SwitchPage = SwitchPage,
		GetCurrentPageInfo = function()
			return PageTitles[CurrentPage]
		end,
	}
end

return Navigator
