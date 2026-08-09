local Theme = {}

function Theme.new()
	return {
		Ink = Color3.fromRGB(13, 8, 23),
		InkDeep = Color3.fromRGB(8, 5, 15),
		Background = Color3.fromRGB(20, 13, 33),
		Background2 = Color3.fromRGB(55, 28, 71),
		Canvas = Color3.fromRGB(25, 16, 42),

		Glass = Color3.fromRGB(33, 23, 51),
		Surface = Color3.fromRGB(43, 30, 65),
		Surface2 = Color3.fromRGB(57, 41, 82),
		SurfaceHover = Color3.fromRGB(72, 53, 103),
		Sidebar = Color3.fromRGB(35, 24, 53),

		Stroke = Color3.fromRGB(232, 218, 255),
		StrokeSoft = Color3.fromRGB(173, 145, 208),
		Shadow = Color3.fromRGB(7, 4, 14),

		Text = Color3.fromRGB(252, 248, 255),
		SubText = Color3.fromRGB(190, 177, 208),
		Muted = Color3.fromRGB(145, 129, 164),

		Purple = Color3.fromRGB(111, 60, 190),
		PurpleLight = Color3.fromRGB(190, 166, 255),
		Lavender = Color3.fromRGB(190, 166, 255),
		Pink = Color3.fromRGB(237, 105, 169),
		Peach = Color3.fromRGB(255, 174, 190),
		Blue = Color3.fromRGB(125, 184, 255),

		Green = Color3.fromRGB(115, 230, 188),
		Red = Color3.fromRGB(255, 121, 151),
		ToggleOff = Color3.fromRGB(82, 66, 103),
	}
end

return Theme
