local Primitives = {}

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

	return {
		Create = Create,
		Corner = Corner,
		Stroke = Stroke,
		Gradient = Gradient,
		Tween = Tween,
	}
end

return Primitives
