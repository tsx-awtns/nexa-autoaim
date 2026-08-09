local Shell = {}

function Shell.create(Context, Theme, Primitives)
	local PlayerGui = Context.PlayerGui
	local Create = Primitives.Create
	local Corner = Primitives.Corner
	local Stroke = Primitives.Stroke
	local Gradient = Primitives.Gradient
	local Tween = Primitives.Tween

	local ScreenGui = Create("ScreenGui", {
		Name = "NexaESPLab",
	
		ResetOnSpawn = false,
	
		ZIndexBehavior =
			Enum.ZIndexBehavior.Sibling,
	
		Parent = PlayerGui,
	})
	
	--==================================================
	-- MAIN WINDOW
	--==================================================
	
	local Main = Create("Frame", {
		Name = "Main",
	
		AnchorPoint =
			Vector2.new(
				0.5,
				0.5
			),
	
		Position =
			UDim2.fromScale(
				0.5,
				0.5
			),
	
		Size =
			UDim2.fromOffset(
				780,
				520
			),
	
		BackgroundColor3 =
			Theme.Background,
	
		BorderSizePixel = 0,
	
		ClipsDescendants = true,
	
		Parent = ScreenGui,
	})
	
	Corner(
		Main,
		24
	)
	
	Stroke(
		Main,
		Theme.Stroke,
		1,
		0.32
	)
	
	--==================================================
	-- MAIN GRADIENT
	--==================================================
	
	Gradient(
		Main,
	
		Color3.fromRGB(
			16,
			17,
			27
		),
	
		Color3.fromRGB(
			11,
			12,
			19
		),
	
		35
	)
	
	--==================================================
	-- OPEN ANIMATION
	--==================================================
	
	local MainScale = Create("UIScale", {
		Scale = 0.86,
	
		Parent = Main,
	})
	
	Tween(
		MainScale,
		0.45,
		{
			Scale = 1
		},
		Enum.EasingStyle.Back
	)
	
	--==================================================
	-- TOP GLOW
	--==================================================
	
	local TopGlow = Create("Frame", {
		Position =
			UDim2.fromOffset(
				180,
				0
			),
	
		Size =
			UDim2.new(
				1,
				-180,
				0,
				3
			),
	
		BackgroundColor3 =
			Theme.Purple,
	
		BorderSizePixel = 0,
	
		Parent = Main,
	})
	
	Gradient(
		TopGlow,
		Theme.Pink,
		Theme.Blue,
		0
	)
	
	--==================================================
	-- SIDEBAR
	--==================================================
	
	local Sidebar = Create("Frame", {
		Name = "Sidebar",
	
		Size =
			UDim2.new(
				0,
				184,
				1,
				0
			),
	
		BackgroundColor3 =
			Theme.Sidebar,
	
		BorderSizePixel = 0,
	
		Parent = Main,
	})
	
	local SidebarLine = Create("Frame", {
		Position =
			UDim2.new(
				1,
				-1,
				0,
				0
			),
	
		Size =
			UDim2.new(
				0,
				1,
				1,
				0
			),
	
		BackgroundColor3 =
			Theme.Stroke,
	
		BackgroundTransparency = 0.45,
	
		BorderSizePixel = 0,
	
		Parent = Sidebar,
	})
	
	--==================================================
	-- BRAND
	--==================================================
	
	local Brand = Create("Frame", {
		Size =
			UDim2.new(
				1,
				0,
				0,
				98
			),
	
		BackgroundTransparency = 1,
	
		Parent = Sidebar,
	})
	
	local Logo = Create("Frame", {
		Position =
			UDim2.fromOffset(
				18,
				21
			),
	
		Size =
			UDim2.fromOffset(
				44,
				44
			),
	
		BackgroundColor3 =
			Theme.Purple,
	
		BorderSizePixel = 0,
	
		Parent = Brand,
	})
	
	Corner(
		Logo,
		14
	)
	
	Gradient(
		Logo,
		Theme.Pink,
		Theme.Purple,
		40
	)
	
	local LogoText = Create("TextLabel", {
		Size =
			UDim2.fromScale(
				1,
				1
			),
	
		BackgroundTransparency = 1,
	
		Text = "N",
	
		TextColor3 =
			Color3.new(
				1,
				1,
				1
			),
	
		TextSize = 23,
	
		Font =
			Enum.Font.GothamBlack,
	
		Parent = Logo,
	})
	
	local BrandTitle = Create("TextLabel", {
		Position =
			UDim2.fromOffset(
				73,
				22
			),
	
		Size =
			UDim2.new(
				1,
				-82,
				0,
				25
			),
	
		BackgroundTransparency = 1,
	
		Text = "NEXA",
	
		TextColor3 =
			Theme.Text,
	
		TextSize = 17,
	
		Font =
			Enum.Font.GothamBold,
	
		TextXAlignment =
			Enum.TextXAlignment.Left,
	
		Parent = Brand,
	})
	
	local BrandSub = Create("TextLabel", {
		Position =
			UDim2.fromOffset(
				73,
				46
			),
	
		Size =
			UDim2.new(
				1,
				-82,
				0,
				17
			),
	
		BackgroundTransparency = 1,
	
		Text = "ESP LAB",
	
		TextColor3 =
			Theme.SubText,
	
		TextSize = 9,
	
		Font =
			Enum.Font.GothamBold,
	
		TextXAlignment =
			Enum.TextXAlignment.Left,
	
		Parent = Brand,
	})
	
	--==================================================
	-- NAVIGATION LABEL
	--==================================================
	
	local NavigationText = Create("TextLabel", {
		Position =
			UDim2.fromOffset(
				18,
				99
			),
	
		Size =
			UDim2.new(
				1,
				-36,
				0,
				20
			),
	
		BackgroundTransparency = 1,
	
		Text = "NAVIGATION",
	
		TextColor3 =
			Theme.SubText,
	
		TextSize = 9,
	
		Font =
			Enum.Font.GothamBold,
	
		TextXAlignment =
			Enum.TextXAlignment.Left,
	
		Parent = Sidebar,
	})
	
	--==================================================
	-- NAVIGATION CONTAINER
	--==================================================
	
	local Navigation = Create("Frame", {
		Position =
			UDim2.fromOffset(
				12,
				126
			),
	
		Size =
			UDim2.new(
				1,
				-24,
				0,
				250
			),
	
		BackgroundTransparency = 1,
	
		Parent = Sidebar,
	})
	
	local NavigationList =
		Create("UIListLayout", {
			Padding =
				UDim.new(
					0,
					7
				),
	
			SortOrder =
				Enum.SortOrder.LayoutOrder,
	
			Parent = Navigation,
		})
	
	--==================================================
	-- BOTTOM STATUS
	--==================================================
	
	local BottomStatus = Create("Frame", {
		Position =
			UDim2.new(
				0,
				14,
				1,
				-72
			),
	
		Size =
			UDim2.new(
				1,
				-28,
				0,
				54
			),
	
		BackgroundColor3 =
			Theme.Surface,
	
		BorderSizePixel = 0,
	
		Parent = Sidebar,
	})
	
	Corner(
		BottomStatus,
		15
	)
	
	Stroke(
		BottomStatus,
		Theme.Stroke,
		1,
		0.45
	)
	
	local StatusDot = Create("Frame", {
		Position =
			UDim2.fromOffset(
				13,
				18
			),
	
		Size =
			UDim2.fromOffset(
				10,
				10
			),
	
		BackgroundColor3 =
			Theme.Green,
	
		BorderSizePixel = 0,
	
		Parent = BottomStatus,
	})
	
	Corner(
		StatusDot,
		99
	)
	
	local StatusTitle = Create("TextLabel", {
		Position =
			UDim2.fromOffset(
				33,
				9
			),
	
		Size =
			UDim2.new(
				1,
				-42,
				0,
				18
			),
	
		BackgroundTransparency = 1,
	
		Text = "ESP Running",
	
		TextColor3 =
			Theme.Text,
	
		TextSize = 11,
	
		Font =
			Enum.Font.GothamBold,
	
		TextXAlignment =
			Enum.TextXAlignment.Left,
	
		Parent = BottomStatus,
	})
	
	local StatusSub = Create("TextLabel", {
		Position =
			UDim2.fromOffset(
				33,
				27
			),
	
		Size =
			UDim2.new(
				1,
				-42,
				0,
				15
			),
	
		BackgroundTransparency = 1,
	
		Text = "Client visualization",
	
		TextColor3 =
			Theme.SubText,
	
		TextSize = 8,
	
		Font =
			Enum.Font.GothamMedium,
	
		TextXAlignment =
			Enum.TextXAlignment.Left,
	
		Parent = BottomStatus,
	})
	
	--==================================================
	-- CONTENT
	--==================================================
	
	local Content = Create("Frame", {
		Position =
			UDim2.fromOffset(
				184,
				0
			),
	
		Size =
			UDim2.new(
				1,
				-184,
				1,
				0
			),
	
		BackgroundTransparency = 1,
	
		Parent = Main,
	})
	
	--==================================================
	-- HEADER
	--==================================================
	
	local Header = Create("Frame", {
		Name = "Header",
	
		Size =
			UDim2.new(
				1,
				0,
				0,
				88
			),
	
		BackgroundTransparency = 1,
	
		Parent = Content,
	})
	
	local HeaderTitle = Create("TextLabel", {
		Position =
			UDim2.fromOffset(
				28,
				19
			),
	
		Size =
			UDim2.new(
				1,
				-100,
				0,
				32
			),
	
		BackgroundTransparency = 1,
	
		Text = "ESP Overview",
	
		TextColor3 =
			Theme.Text,
	
		TextSize = 24,
	
		Font =
			Enum.Font.GothamBold,
	
		TextXAlignment =
			Enum.TextXAlignment.Left,
	
		Parent = Header,
	})
	
	local HeaderSub = Create("TextLabel", {
		Position =
			UDim2.fromOffset(
				29,
				52
			),
	
		Size =
			UDim2.new(
				1,
				-110,
				0,
				18
			),
	
		BackgroundTransparency = 1,
	
		Text = "Configure your player visualization",
	
		TextColor3 =
			Theme.SubText,
	
		TextSize = 10,
	
		Font =
			Enum.Font.GothamMedium,
	
		TextXAlignment =
			Enum.TextXAlignment.Left,
	
		Parent = Header,
	})
	
	--==================================================
	-- MINIMIZE BUTTON
	--==================================================
	
	local Minimize = Create("TextButton", {
		AnchorPoint =
			Vector2.new(
				1,
				0
			),
	
		Position =
			UDim2.new(
				1,
				-24,
				0,
				22
			),
	
		Size =
			UDim2.fromOffset(
				38,
				38
			),
	
		BackgroundColor3 =
			Theme.Surface,
	
		Text = "−",
	
		TextColor3 =
			Theme.Text,
	
		TextSize = 21,
	
		Font =
			Enum.Font.GothamBold,
	
		AutoButtonColor = false,
	
		Parent = Header,
	})
	
	Corner(
		Minimize,
		12
	)
	
	Stroke(
		Minimize,
		Theme.Stroke,
		1,
		0.4
	)
	
	--==================================================
	-- HEADER LINE
	--==================================================
	
	local HeaderLine = Create("Frame", {
		Position =
			UDim2.new(
				0,
				24,
				1,
				-1
			),
	
		Size =
			UDim2.new(
				1,
				-48,
				0,
				1
			),
	
		BackgroundColor3 =
			Theme.Stroke,
	
		BackgroundTransparency = 0.55,
	
		BorderSizePixel = 0,
	
		Parent = Header,
	})
	
	--==================================================
	-- PAGE HOLDER
	--==================================================
	
	local PageHolder = Create("Frame", {
		Position =
			UDim2.fromOffset(
				22,
				99
			),
	
		Size =
			UDim2.new(
				1,
				-44,
				1,
				-116
			),
	
		BackgroundTransparency = 1,
	
		Parent = Content,
	})

	return {
		ScreenGui = ScreenGui,
		Main = Main,
		Sidebar = Sidebar,
		Navigation = Navigation,
		StatusDot = StatusDot,
		Header = Header,
		HeaderTitle = HeaderTitle,
		HeaderSub = HeaderSub,
		Minimize = Minimize,
		HeaderLine = HeaderLine,
		PageHolder = PageHolder,
	}
end

return Shell
