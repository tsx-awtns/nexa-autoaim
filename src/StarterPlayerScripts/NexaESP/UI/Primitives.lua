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
		UI.CornerRadius = UDim.new(0, Radius or 12)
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

	local function Gradient(Object, ColorA, ColorB, Rotation, ColorC)
		local Keypoints

		if ColorC then
			Keypoints = {
				ColorSequenceKeypoint.new(0, ColorA),
				ColorSequenceKeypoint.new(0.52, ColorB),
				ColorSequenceKeypoint.new(1, ColorC),
			}
		else
			Keypoints = {
				ColorSequenceKeypoint.new(0, ColorA),
				ColorSequenceKeypoint.new(1, ColorB),
			}
		end

		local UI = Instance.new("UIGradient")
		UI.Color = ColorSequence.new(Keypoints)
		UI.Rotation = Rotation or 0
		UI.Parent = Object
		return UI
	end

	local function Tween(Object, Duration, Properties, Style, Direction)
		local Animation = TweenService:Create(
			Object,
			TweenInfo.new(
				Duration or 0.2,
				Style or Enum.EasingStyle.Quint,
				Direction or Enum.EasingDirection.Out
			),
			Properties
		)

		Animation:Play()
		return Animation
	end

	local function Scale(Object, Value)
		return Create("UIScale", {
			Scale = Value or 1,
			Parent = Object,
		})
	end

	local function Padding(Object, Top, Right, Bottom, Left)
		return Create("UIPadding", {
			PaddingTop = UDim.new(0, Top or 0),
			PaddingRight = UDim.new(0, Right or Top or 0),
			PaddingBottom = UDim.new(0, Bottom or Top or 0),
			PaddingLeft = UDim.new(0, Left or Right or Top or 0),
			Parent = Object,
		})
	end

	return {
		Create = Create,
		Corner = Corner,
		Stroke = Stroke,
		Gradient = Gradient,
		Tween = Tween,
		Scale = Scale,
		Padding = Padding,
	}
end

return Primitives
