local Theme = {}

function Theme.new()
	return {
		-- The deck sits on top of the supplied pastel wolf artwork.  Keep the
		-- surfaces bright so the image remains part of the experience instead of
		-- being hidden behind a dark overlay.
		Ink = Color3.fromRGB(55, 37, 84),
		InkDeep = Color3.fromRGB(91, 66, 128),
		Background = Color3.fromRGB(245, 235, 245),
		Background2 = Color3.fromRGB(224, 212, 249),
		Canvas = Color3.fromRGB(255, 252, 255),

		Glass = Color3.fromRGB(255, 253, 255),
		Surface = Color3.fromRGB(255, 248, 253),
		Surface2 = Color3.fromRGB(246, 237, 255),
		SurfaceHover = Color3.fromRGB(238, 225, 252),
		Sidebar = Color3.fromRGB(249, 242, 255),

		Stroke = Color3.fromRGB(170, 142, 209),
		StrokeSoft = Color3.fromRGB(204, 184, 230),
		Shadow = Color3.fromRGB(69, 49, 99),

		Text = Color3.fromRGB(49, 35, 76),
		SubText = Color3.fromRGB(105, 88, 132),
		Muted = Color3.fromRGB(143, 123, 166),

		Purple = Color3.fromRGB(116, 76, 193),
		PurpleLight = Color3.fromRGB(183, 151, 242),
		Lavender = Color3.fromRGB(198, 181, 255),
		Pink = Color3.fromRGB(243, 143, 192),
		Peach = Color3.fromRGB(255, 198, 191),
		Blue = Color3.fromRGB(150, 198, 246),

		Green = Color3.fromRGB(77, 174, 126),
		Red = Color3.fromRGB(228, 100, 127),
		ToggleOff = Color3.fromRGB(220, 207, 232),
	}
end

return Theme
