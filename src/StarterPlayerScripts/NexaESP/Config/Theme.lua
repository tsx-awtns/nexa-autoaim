local Theme = {}

function Theme.new()
	return {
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
end

return Theme
