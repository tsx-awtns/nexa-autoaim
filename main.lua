--[[
	NEXA ESP LAB
	Standalone GitHub bundle.

	Source modules live in:
	src/StarterPlayerScripts/NexaESP

	Load with:
	loadstring(game:HttpGet("https://raw.githubusercontent.com/<USER>/<REPOSITORY>/<BRANCH>/main.lua"))()
]]

--==================================================
-- SERVICES
--==================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

--==================================================
-- CLEAN OLD GUI
--==================================================

local OldGui = PlayerGui:FindFirstChild("NexaESPLab")

if OldGui then
	OldGui:Destroy()
end

--==================================================
-- SETTINGS
--==================================================

local Settings = {
	Enabled = true,

	ShowEnemies = true,
	ShowAllies = false,

	ShowNames = true,
	ShowDistance = true,
	ShowHealth = true,

	ThroughWalls = true,
	UseTeamColors = false,
	Pulse = true,

	MaxDis
	
	tance = 1500,

	FillTransparency = 0.72,
	OutlineTransparency = 0,

	EnemyColor = Color3.fromRGB(255, 85, 115),
	AllyColor = Color3.fromRGB(80, 225, 160),
}

--==================================================
-- THEME
--==================================================

local Theme = {
	Background = Color3.fromRGB(13, 14, 21),
	Background2 = Color3.fromRGB(18, 19, 29),

	Sidebar = Color3.fromRGB(17, 18, 27),

	Surface = Color3.fromRGB(25, 26, 38),
	Surface2 = Color3.fromRGB(30, 31, 45),
	SurfaceHover = Color3.fromRGB(35, 36, 52),

	Stroke = Color3.fromRGB(58, 60, 82),

	Text = Color3.fromRGB(248, 248, 252),
	SubText = Color3.fromRGB(148, 151, 170),

	Purple = Color3.fromRGB(133, 91, 255),
	PurpleLight = Color3.fromRGB(170, 120, 255),

	Pink = Color3.fromRGB(255, 84, 159),
	Blue = Color3.fromRGB(74, 164, 255),

	Green = Color3.fromRGB(77, 221, 146),
	Red = Color3.fromRGB(255, 80, 110),

	ToggleOff = Color3.fromRGB(66, 68, 88),
}

--==================================================
-- HELPERS
--==================================================

function Primitives.new(Theme, TweenService)
local function Create(ClassName, Properties)
	local Object = Instance.new(ClassName)

	for Key, Value in pairs(Properties or {}) do
		Object[Key] = Value
	end

	return Object
end

local function Corner(Object, Radius)
	local UI = Instance.new("UICorner")

	UI.CornerRadius = UDim.new(
		0,
		Radius or 12
	)

	UI.Parent = Object

	return UI
end

local function Stroke(Object, Color, Thickness, Transparency)
	local UI = Instance.new("UIStroke")

	UI.Color = Color or Theme.Stroke
	UI.Thickness = Thickness or 1
	UI.Transparency = Transparency or 0

	UI.Parent = Object

	return UI
end

local function Gradient(Object, ColorA, ColorB, Rotation)
	local UI = Instance.new("UIGradient")

	UI.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(
			0,
			ColorA
		),

		ColorSequenceKeypoint.new(
			1,
			ColorB
		),
	})

	UI.Rotation = Rotation or 0

	UI.Parent = Object

	return UI
end

local function Tween(
	Object,
	Duration,
	Properties,
	Style,
	Direction
)

	local Animation =
		TweenService:Create(
			Object,

			TweenInfo.new(
				Duration or 0.2,

				Style
					or Enum.EasingStyle.Quint,

				Direction
					or Enum.EasingDirection.Out
			),

			Properties
		)

	Animation:Play()

	return Animation
end


--==================================================
-- ROOT GUI
--==================================================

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

--==================================================
-- NAVIGATION
--==================================================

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


--==================================================
-- COMPONENTS
--==================================================

local function CreateSection(
	Page,
	Title,
	Description
)

	local Container = Create("Frame", {
		Size =
			UDim2.new(
				1,
				-4,
				0,
				48
			),

		BackgroundTransparency = 1,

		Parent = Page,
	})

	local SectionTitle = Create("TextLabel", {
		Position =
			UDim2.fromOffset(
				3,
				1
			),

		Size =
			UDim2.new(
				1,
				-6,
				0,
				20
			),

		BackgroundTransparency = 1,

		Text = Title,

		TextColor3 =
			Theme.Text,

		TextSize = 15,

		Font =
			Enum.Font.GothamBold,

		TextXAlignment =
			Enum.TextXAlignment.Left,

		Parent = Container,
	})

	local SectionSub = Create("TextLabel", {
		Position =
			UDim2.fromOffset(
				3,
				23
			),

		Size =
			UDim2.new(
				1,
				-6,
				0,
				17
			),

		BackgroundTransparency = 1,

		Text = Description,

		TextColor3 =
			Theme.SubText,

		TextSize = 9,

		Font =
			Enum.Font.GothamMedium,

		TextXAlignment =
			Enum.TextXAlignment.Left,

		Parent = Container,
	})

	return Container
end

--==================================================
-- CARD
--==================================================

local function CreateCard(
	Page,
	Height
)

	local Card = Create("Frame", {
		Size =
			UDim2.new(
				1,
				-4,
				0,
				Height
			),

		BackgroundColor3 =
			Theme.Surface,

		BorderSizePixel = 0,

		Parent = Page,
	})

	Corner(
		Card,
		16
	)

	Stroke(
		Card,
		Theme.Stroke,
		1,
		0.48
	)

	return Card
end

--==================================================
-- TOGGLE
--==================================================

local function CreateToggle(
	Page,
	Title,
	Description,
	SettingName
)

	local Card =
		CreateCard(
			Page,
			72
		)

	local TitleLabel =
		Create("TextLabel", {
			Position =
				UDim2.fromOffset(
					17,
					12
				),

			Size =
				UDim2.new(
					1,
					-110,
					0,
					21
				),

			BackgroundTransparency = 1,

			Text = Title,

			TextColor3 =
				Theme.Text,

			TextSize = 13,

			Font =
				Enum.Font.GothamBold,

			TextXAlignment =
				Enum.TextXAlignment.Left,

			Parent = Card,
		})

	local DescLabel =
		Create("TextLabel", {
			Position =
				UDim2.fromOffset(
					17,
					35
				),

			Size =
				UDim2.new(
					1,
					-110,
					0,
					17
				),

			BackgroundTransparency = 1,

			Text = Description,

			TextColor3 =
				Theme.SubText,

			TextSize = 9,

			Font =
				Enum.Font.GothamMedium,

			TextXAlignment =
				Enum.TextXAlignment.Left,

			Parent = Card,
		})

	local Toggle =
		Create("TextButton", {
			AnchorPoint =
				Vector2.new(
					1,
					0.5
				),

			Position =
				UDim2.new(
					1,
					-18,
					0.5,
					0
				),

			Size =
				UDim2.fromOffset(
					50,
					27
				),

			BackgroundColor3 =
				Settings[SettingName]
					and Theme.Purple
					or Theme.ToggleOff,

			Text = "",

			AutoButtonColor = false,

			Parent = Card,
		})

	Corner(
		Toggle,
		99
	)

	local ToggleGradient =
		Gradient(
			Toggle,
			Theme.Pink,
			Theme.Purple,
			0
		)

	ToggleGradient.Enabled =
		Settings[SettingName]

	local Knob =
		Create("Frame", {
			Size =
				UDim2.fromOffset(
					21,
					21
				),

			Position =
				Settings[SettingName]
					and UDim2.new(
						1,
						-24,
						0.5,
						-10.5
					)
					or UDim2.new(
						0,
						3,
						0.5,
						-10.5
					),

			BackgroundColor3 =
				Color3.new(
					1,
					1,
					1
				),

			BorderSizePixel = 0,

			Parent = Toggle,
		})

	Corner(
		Knob,
		99
	)

	local function Update()
		local Enabled =
			Settings[SettingName]

		ToggleGradient.Enabled =
			Enabled

		Tween(
			Toggle,
			0.18,
			{
				BackgroundColor3 =
					Enabled
						and Theme.Purple
						or Theme.ToggleOff
			}
		)

		Tween(
			Knob,
			0.18,
			{
				Position =
					Enabled
						and UDim2.new(
							1,
							-24,
							0.5,
							-10.5
						)
						or UDim2.new(
							0,
							3,
							0.5,
							-10.5
						)
			}
		)
	end

	Toggle.MouseButton1Click:Connect(
		function()
			Settings[SettingName] =
				not Settings[SettingName]

			Update()
		end
	)

	Card.MouseEnter:Connect(
		function()
			Tween(
				Card,
				0.15,
				{
					BackgroundColor3 =
						Theme.SurfaceHover
				}
			)
		end
	)

	Card.MouseLeave:Connect(
		function()
			Tween(
				Card,
				0.15,
				{
					BackgroundColor3 =
						Theme.Surface
				}
			)
		end
	)

	return Card
end

--==================================================
-- SLIDER
--==================================================

local function CreateSlider(
	Page,
	Title,
	Description,
	SettingName,
	MinValue,
	MaxValue,
	Decimals,
	Suffix
)

	local Card =
		CreateCard(
			Page,
			91
		)

	local TitleLabel =
		Create("TextLabel", {
			Position =
				UDim2.fromOffset(
					17,
					11
				),

			Size =
				UDim2.new(
					1,
					-110,
					0,
					21
				),

			BackgroundTransparency = 1,

			Text = Title,

			TextColor3 =
				Theme.Text,

			TextSize = 13,

			Font =
				Enum.Font.GothamBold,

			TextXAlignment =
				Enum.TextXAlignment.Left,

			Parent = Card,
		})

	local ValueLabel =
		Create("TextLabel", {
			AnchorPoint =
				Vector2.new(
					1,
					0
				),

			Position =
				UDim2.new(
					1,
					-17,
					0,
					11
				),

			Size =
				UDim2.fromOffset(
					95,
					21
				),

			BackgroundTransparency = 1,

			TextColor3 =
				Theme.PurpleLight,

			TextSize = 11,

			Font =
				Enum.Font.GothamBold,

			TextXAlignment =
				Enum.TextXAlignment.Right,

			Parent = Card,
		})

	local Desc =
		Create("TextLabel", {
			Position =
				UDim2.fromOffset(
					17,
					34
				),

			Size =
				UDim2.new(
					1,
					-34,
					0,
					16
				),

			BackgroundTransparency = 1,

			Text = Description,

			TextColor3 =
				Theme.SubText,

			TextSize = 9,

			Font =
				Enum.Font.GothamMedium,

			TextXAlignment =
				Enum.TextXAlignment.Left,

			Parent = Card,
		})

	local Bar =
		Create("Frame", {
			Position =
				UDim2.fromOffset(
					17,
					64
				),

			Size =
				UDim2.new(
					1,
					-34,
					0,
					7
				),

			BackgroundColor3 =
				Theme.ToggleOff,

			BorderSizePixel = 0,

			Parent = Card,
		})

	Corner(
		Bar,
		99
	)

	local Fill =
		Create("Frame", {
			Size =
				UDim2.fromScale(
					0,
					1
				),

			BackgroundColor3 =
				Theme.Purple,

			BorderSizePixel = 0,

			Parent = Bar,
		})

	Corner(
		Fill,
		99
	)

	Gradient(
		Fill,
		Theme.Pink,
		Theme.Purple,
		0
	)

	local Knob =
		Create("Frame", {
			AnchorPoint =
				Vector2.new(
					0.5,
					0.5
				),

			Position =
				UDim2.fromScale(
					0,
					0.5
				),

			Size =
				UDim2.fromOffset(
					17,
					17
				),

			BackgroundColor3 =
				Color3.new(
					1,
					1,
					1
				),

			BorderSizePixel = 0,

			Parent = Bar,
		})

	Corner(
		Knob,
		99
	)

	Stroke(
		Knob,
		Theme.Purple,
		2,
		0.2
	)

	local Active = false

	local function Round(Value)
		if Decimals == 0 then
			return math.floor(
				Value + 0.5
			)
		end

		local Multiplier =
			10 ^ Decimals

		return math.floor(
			Value
				* Multiplier
				+ 0.5
		) / Multiplier
	end

	local function SetPercentage(
		Percentage
	)

		Percentage =
			math.clamp(
				Percentage,
				0,
				1
			)

		local Value =
			MinValue
			+
			(
				MaxValue
				- MinValue
			)
			* Percentage

		Value =
			Round(
				Value
			)

		Settings[SettingName] =
			Value

		ValueLabel.Text =
			tostring(
				Value
			)
			..
			(
				Suffix
				or ""
			)

		Fill.Size =
			UDim2.fromScale(
				Percentage,
				1
			)

		Knob.Position =
			UDim2.fromScale(
				Percentage,
				0.5
			)
	end

	local function UpdateFromMouse()
		if Bar.AbsoluteSize.X <= 0 then
			return
		end

		local Mouse =
			UserInputService:GetMouseLocation()

		local Percentage =
			(
				Mouse.X
				-
				Bar.AbsolutePosition.X
			)
			/
			Bar.AbsoluteSize.X

		SetPercentage(
			Percentage
		)
	end

	Bar.InputBegan:Connect(
		function(Input)
			if
				Input.UserInputType
				==
				Enum.UserInputType.MouseButton1
			then
				Active = true

				UpdateFromMouse()
			end
		end
	)

	UserInputService.InputChanged:Connect(
		function(Input)
			if not Active then
				return
			end

			if
				Input.UserInputType
				==
				Enum.UserInputType.MouseMovement
			then
				UpdateFromMouse()
			end
		end
	)

	UserInputService.InputEnded:Connect(
		function(Input)
			if
				Input.UserInputType
				==
				Enum.UserInputType.MouseButton1
			then
				Active = false
			end
		end
	)

	task.defer(
		function()
			SetPercentage(
				(
					Settings[SettingName]
					-
					MinValue
				)
				/
				(
					MaxValue
					-
					MinValue
				)
			)
		end
	)

	return Card
end

--==================================================
-- PAGE CONTENT
--==================================================

CreateSection(
	OverviewPage,
	"General",
	"Main ESP controls"
)

CreateToggle(
	OverviewPage,
	"ESP Enabled",
	"Enable or disable every ESP element",
	"Enabled"
)

CreateToggle(
	OverviewPage,
	"Player Names",
	"Display player names above characters",
	"ShowNames"
)

CreateToggle(
	OverviewPage,
	"Distance",
	"Display distance from your character",
	"ShowDistance"
)

CreateToggle(
	OverviewPage,
	"Health",
	"Display current and maximum health",
	"ShowHealth"
)

--==================================================
-- TARGET PAGE
--==================================================

CreateSection(
	TargetsPage,
	"Player Filters",
	"Control who appears on ESP"
)

CreateToggle(
	TargetsPage,
	"Enemies",
	"Show players that are not on your team",
	"ShowEnemies"
)

CreateToggle(
	TargetsPage,
	"Allies",
	"Show players on your current team",
	"ShowAllies"
)

CreateToggle(
	TargetsPage,
	"Team Colors",
	"Use each player's Roblox team color",
	"UseTeamColors"
)

--==================================================
-- VISUAL PAGE
--==================================================

CreateSection(
	VisualsPage,
	"Highlights",
	"Control the ESP appearance"
)

CreateToggle(
	VisualsPage,
	"Through Walls",
	"Keep highlights visible behind geometry",
	"ThroughWalls"
)

CreateToggle(
	VisualsPage,
	"Pulse Animation",
	"Animate highlight transparency smoothly",
	"Pulse"
)

CreateSlider(
	VisualsPage,
	"Fill Transparency",
	"Transparency inside the highlighted character",
	"FillTransparency",
	0,
	1,
	2
)

CreateSlider(
	VisualsPage,
	"Outline Transparency",
	"Transparency of the ESP outline",
	"OutlineTransparency",
	0,
	1,
	2
)

--==================================================
-- RANGE PAGE
--==================================================

CreateSection(
	RangePage,
	"Rendering",
	"Performance and render limits"
)

CreateSlider(
	RangePage,
	"Max Distance",
	"Maximum distance at which ESP is rendered",
	"MaxDistance",
	50,
	5000,
	0,
	" studs"
)

SwitchPage(
	"Overview"
)

--==================================================
-- WINDOW CONTROLS
--==================================================

local Dragging = false
local DragStart
local StartPosition

Header.InputBegan:Connect(
	function(Input)

		if
			Input.UserInputType
			~=
			Enum.UserInputType.MouseButton1
		then
			return
		end

		Dragging = true

		DragStart =
			Input.Position

		StartPosition =
			Main.Position
	end
)

UserInputService.InputEnded:Connect(
	function(Input)

		if
			Input.UserInputType
			==
			Enum.UserInputType.MouseButton1
		then
			Dragging = false
		end
	end
)

UserInputService.InputChanged:Connect(
	function(Input)

		if not Dragging then
			return
		end

		if
			Input.UserInputType
			~=
			Enum.UserInputType.MouseMovement
		then
			return
		end

		local Delta =
			Input.Position
			-
			DragStart

		Main.Position =
			UDim2.new(
				StartPosition.X.Scale,

				StartPosition.X.Offset
					+
					Delta.X,

				StartPosition.Y.Scale,

				StartPosition.Y.Offset
					+
					Delta.Y
			)
	end
)

--==================================================
-- MINIMIZE
--==================================================

local Minimized = false

Minimize.MouseButton1Click:Connect(
	function()

		Minimized =
			not Minimized

		if Minimized then

			Sidebar.Visible = false
			PageHolder.Visible = false
			HeaderLine.Visible = false
			HeaderSub.Visible = false

			HeaderTitle.Text =
				"Nexa ESP Lab"

			Minimize.Text =
				"+"

			Tween(
				Main,
				0.3,
				{
					Size =
						UDim2.fromOffset(
							360,
							76
						)
				},
				Enum.EasingStyle.Quint
			)

		else

			Minimize.Text =
				"−"

			local Animation =
				Tween(
					Main,
					0.3,
					{
						Size =
							UDim2.fromOffset(
								780,
								520
							)
					},
					Enum.EasingStyle.Quint
				)

			Animation.Completed:Once(
				function()

					if Minimized then
						return
					end

					Sidebar.Visible = true
					PageHolder.Visible = true
					HeaderLine.Visible = true
					HeaderSub.Visible = true

					local Info =
						PageTitles[CurrentPage]

					HeaderTitle.Text =
						Info[1]

					HeaderSub.Text =
						Info[2]
				end
			)
		end
	end
)

--==================================================
-- ESP
--==================================================

local ESPObjects = {}
local Connections = {}

--==================================================
-- CLEAN CHARACTER
--==================================================

local function ClearCharacter(
	Character
)

	if not Character then
		return
	end

	for _, Object in ipairs(
		Character:GetDescendants()
	) do

		if
			Object.Name
			==
			"NexaESPHighlight"
			or
			Object.Name
			==
			"NexaESPBillboard"
		then

			Object:Destroy()
		end
	end
end

--==================================================
-- REMOVE ESP
--==================================================

local function RemoveESP(
	Player
)

	local Data =
		ESPObjects[Player]

	if not Data then
		return
	end

	if Data.Highlight then
		Data.Highlight:Destroy()
	end

	if Data.Billboard then
		Data.Billboard:Destroy()
	end

	ESPObjects[Player] = nil
end

--==================================================
-- ALLY CHECK
--==================================================

local function IsAlly(
	Player
)

	if
		not LocalPlayer.Team
		or
		not Player.Team
	then
		return false
	end

	return
		Player.Team
		==
		LocalPlayer.Team
end

--==================================================
-- ESP COLOR
--==================================================

local function GetESPColor(
	Player,
	Ally
)

	if
		Settings.UseTeamColors
		and
		Player.Team
	then

		return
			Player.Team.TeamColor.Color
	end

	if Ally then
		return Settings.AllyColor
	end

	return Settings.EnemyColor
end

--==================================================
-- CREATE ESP
--==================================================

local function CreateESP(
	Player,
	Character
)

	if Player == LocalPlayer then
		return
	end

	RemoveESP(
		Player
	)

	ClearCharacter(
		Character
	)

	local Head =
		Character:WaitForChild(
			"Head",
			5
		)

	local Humanoid =
		Character:WaitForChild(
			"Humanoid",
			5
		)

	if
		not Head
		or
		not Humanoid
	then
		return
	end

	-- Highlight

	local Highlight =
		Create("Highlight", {

			Name =
				"NexaESPHighlight",

			Adornee =
				Character,

			FillTransparency =
				Settings.FillTransparency,

			OutlineTransparency =
				Settings.OutlineTransparency,

			Enabled =
				false,

			Parent =
				Character,
		})

	-- Billboard

	local Billboard =
		Create("BillboardGui", {

			Name =
				"NexaESPBillboard",

			Adornee =
				Head,

			Size =
				UDim2.fromOffset(
					260,
					68
				),

			StudsOffset =
				Vector3.new(
					0,
					3.15,
					0
				),

			AlwaysOnTop =
				true,

			Enabled =
				false,

			Parent =
				Head,
		})

	local Text =
		Create("TextLabel", {

			Size =
				UDim2.fromScale(
					1,
					1
				),

			BackgroundTransparency =
				1,

			Text =
				"",

			TextColor3 =
				Color3.new(
					1,
					1,
					1
				),

			TextStrokeColor3 =
				Color3.new(
					0,
					0,
					0
				),

			TextStrokeTransparency =
				0.2,

			TextSize =
				13,

			Font =
				Enum.Font.GothamBold,

			TextWrapped =
				true,

			Parent =
				Billboard,
		})

	ESPObjects[Player] = {
		Character =
			Character,

		Highlight =
			Highlight,

		Billboard =
			Billboard,

		Text =
			Text,
	}
end

--==================================================
-- REGISTER PLAYERS
--==================================================

local function RegisterPlayer(
	Player
)

	if Player == LocalPlayer then
		return
	end

	if Connections[Player] then
		return
	end

	Connections[Player] = {}

	if Player.Character then

		task.spawn(
			CreateESP,
			Player,
			Player.Character
		)

	end

	table.insert(
		Connections[Player],

		Player.CharacterAdded:Connect(
			function(Character)

				task.wait(
					0.15
				)

				CreateESP(
					Player,
					Character
				)

			end
		)
	)

	table.insert(
		Connections[Player],

		Player.CharacterRemoving:Connect(
			function()

				RemoveESP(
					Player
				)

			end
		)
	)
end

for _, Player in ipairs(
	Players:GetPlayers()
) do

	RegisterPlayer(
		Player
	)

end

Players.PlayerAdded:Connect(
	RegisterPlayer
)

Players.PlayerRemoving:Connect(
	function(Player)

		RemoveESP(
			Player
		)

		if Connections[Player] then

			for _, Connection in ipairs(
				Connections[Player]
			) do

				Connection:Disconnect()

			end

		end

		Connections[Player] =
			nil
	end
)

--==================================================
-- ESP UPDATE LOOP
--==================================================

local UpdateAccumulator = 0

RunService.RenderStepped:Connect(
	function(DeltaTime)

		UpdateAccumulator += DeltaTime

		if UpdateAccumulator < 0.033 then
			return
		end

		UpdateAccumulator = 0

		local Character =
			LocalPlayer.Character

		if not Character then
			return
		end

		local LocalRoot =
			Character:FindFirstChild(
				"HumanoidRootPart"
			)

		if not LocalRoot then
			return
		end

		for Player, Data in pairs(
			ESPObjects
		) do

			local TargetCharacter =
				Player.Character

			if
				not TargetCharacter
				or
				TargetCharacter
				~=
				Data.Character
			then

				Data.Highlight.Enabled =
					false

				Data.Billboard.Enabled =
					false

				continue
			end

			local Root =
				TargetCharacter:FindFirstChild(
					"HumanoidRootPart"
				)

			local Humanoid =
				TargetCharacter:FindFirstChildOfClass(
					"Humanoid"
				)

			if
				not Root
				or
				not Humanoid
			then

				Data.Highlight.Enabled =
					false

				Data.Billboard.Enabled =
					false

				continue
			end

			-- Distance

			local Distance =
				(
					LocalRoot.Position
					-
					Root.Position
				).Magnitude

			-- Team

			local Ally =
				IsAlly(
					Player
				)

			local Allowed

			if Ally then

				Allowed =
					Settings.ShowAllies

			else

				Allowed =
					Settings.ShowEnemies

			end

			-- Visibility

			local Visible =
				Settings.Enabled
				and
				Allowed
				and
				Humanoid.Health > 0
				and
				Distance
				<=
				Settings.MaxDistance

			Data.Highlight.Enabled =
				Visible

			Data.Billboard.Enabled =
				Visible
				and
				(
					Settings.ShowNames
					or
					Settings.ShowDistance
					or
					Settings.ShowHealth
				)

			if not Visible then
				continue
			end

			-- Color

			local Color =
				GetESPColor(
					Player,
					Ally
				)

			Data.Highlight.FillColor =
				Color

			Data.Highlight.OutlineColor =
				Color

			Data.Text.TextColor3 =
				Color

			-- Wall visibility

			if Settings.ThroughWalls then

				Data.Highlight.DepthMode =
					Enum.HighlightDepthMode.AlwaysOnTop

			else

				Data.Highlight.DepthMode =
					Enum.HighlightDepthMode.Occluded

			end

			-- Pulse

			local Transparency =
				Settings.FillTransparency

			if Settings.Pulse then

				local Pulse =
					(
						math.sin(
							os.clock()
							*
							3.5
						)
						+
						1
					)
					/
					2

				Transparency =
					math.clamp(
						Settings.FillTransparency
						+
						Pulse
						*
						0.12,
						0,
						1
					)

			end

			Data.Highlight.FillTransparency =
				Transparency

			Data.Highlight.OutlineTransparency =
				Settings.OutlineTransparency

			-- Text

			local Lines = {}

			if Settings.ShowNames then

				if
					Player.DisplayName
					~=
					Player.Name
				then

					table.insert(
						Lines,

						Player.DisplayName
						..
						"  @"
						..
						Player.Name
					)

				else

					table.insert(
						Lines,
						Player.Name
					)

				end
			end

			if Settings.ShowDistance then

				table.insert(
					Lines,

					tostring(
						math.floor(
							Distance
						)
					)
					..
					" studs"
				)

			end

			if Settings.ShowHealth then

				table.insert(
					Lines,

					tostring(
						math.floor(
							Humanoid.Health
						)
					)
					..
					" / "
					..
					tostring(
						math.floor(
							Humanoid.MaxHealth
						)
					)
					..
					" HP"
				)

			end

			Data.Text.Text =
				table.concat(
					Lines,
					"\n"
				)
		end
	end
)

--==================================================
-- STATUS ANIMATION
--==================================================

task.spawn(
	function()

		while ScreenGui.Parent do

			Tween(
				StatusDot,
				0.65,
				{
					BackgroundTransparency =
						0.6
				}
			)

			task.wait(
				0.65
			)

			Tween(
				StatusDot,
				0.65,
				{
					BackgroundTransparency =
						0
				}
			)

			task.wait(
				0.65
			)
		end
	end
)

print("[Nexa ESP Lab] Loaded successfully")
