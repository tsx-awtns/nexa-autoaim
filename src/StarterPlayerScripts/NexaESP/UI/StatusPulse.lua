local StatusPulse = {}

function StatusPulse.start(Refs, Primitives)
	local ScreenGui = Refs.ScreenGui
	local StatusDot = Refs.StatusDot
	local Tween = Primitives.Tween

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
end

return StatusPulse
