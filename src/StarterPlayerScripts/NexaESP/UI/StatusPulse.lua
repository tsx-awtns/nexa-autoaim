local StatusPulse = {}

function StatusPulse.start(Refs, Primitives)
	local Tween = Primitives.Tween
	local Alive = true

	task.spawn(function()
		while Alive and Refs.ScreenGui.Parent do
			Tween(Refs.StatusHalo, 0.78, {
				Size = UDim2.fromOffset(23, 23),
				BackgroundTransparency = 0.94,
			}, Enum.EasingStyle.Sine)

			Tween(Refs.StatusDot, 0.34, {
				BackgroundTransparency = 0.38,
			}, Enum.EasingStyle.Sine)

			Tween(Refs.AuraCenter, 1.1, {
				BackgroundTransparency = 0.72,
			}, Enum.EasingStyle.Sine)

			task.wait(0.78)

			if not Alive or not Refs.ScreenGui.Parent then
				break
			end

			Tween(Refs.StatusHalo, 0.5, {
				Size = UDim2.fromOffset(10, 10),
				BackgroundTransparency = 0.74,
			}, Enum.EasingStyle.Sine)

			Tween(Refs.StatusDot, 0.34, {
				BackgroundTransparency = 0,
			}, Enum.EasingStyle.Sine)

			Tween(Refs.AuraCenter, 1.1, {
				BackgroundTransparency = 0.8,
			}, Enum.EasingStyle.Sine)

			task.wait(0.66)
		end
	end)

	return {
		Destroy = function()
			Alive = false
		end,
	}
end

return StatusPulse
