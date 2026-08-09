local WindowController = {}

function WindowController.bind(Context, Refs, Navigator, Primitives, Options)
	local UserInputService = Context.UserInputService
	local Tween = Primitives.Tween
	local Connections = {}
	local Alive = true
	local Closing = false
	local Dragging = false
	local DragStart = nil
	local StartPosition = nil
	Options = Options or {}

	local function Track(Connection)
		table.insert(Connections, Connection)
		return Connection
	end

	local function IsInside(Gui, Position)
		local AbsolutePosition = Gui.AbsolutePosition
		local AbsoluteSize = Gui.AbsoluteSize

		return Position.X >= AbsolutePosition.X
			and Position.X <= AbsolutePosition.X + AbsoluteSize.X
			and Position.Y >= AbsolutePosition.Y
			and Position.Y <= AbsolutePosition.Y + AbsoluteSize.Y
	end

	local function Close()
		if not Alive or Closing then
			return
		end

		Closing = true
		Refs.CloseButton.Active = false

		local Fade = Tween(Refs.Root, 0.26, {
			GroupTransparency = 1,
		}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

		Tween(Refs.MainScale, 0.28, {
			Scale = 0.93,
		}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

		Tween(Refs.Main, 0.28, {
			Position = UDim2.new(0.5, 0, 0.5, 18),
		}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

		Tween(Refs.Backdrop, 0.22, {
			BackgroundTransparency = 1,
		}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

		Track(Fade.Completed:Once(function()
			if not Alive or not Closing then
				return
			end

			if Options.OnClose then
				Options.OnClose()
			else
				Refs.Destroy()
			end
		end))
	end

	Track(Refs.CloseButton.Activated:Connect(Close))

	Track(Refs.CloseButton.MouseEnter:Connect(function()
		if not Alive or Closing then
			return
		end

		Tween(Refs.CloseButton, 0.16, {
			BackgroundColor3 = Color3.fromRGB(117, 50, 75),
		})
	end))

	Track(Refs.CloseButton.MouseLeave:Connect(function()
		if not Alive or Closing then
			return
		end

		Tween(Refs.CloseButton, 0.16, {
			BackgroundColor3 = Refs.CloseIdleColor,
		})
	end))

	Track(Refs.Header.InputBegan:Connect(function(Input)
		if not Alive or Closing then
			return
		end

		if Input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end

		if IsInside(Refs.CloseButton, Input.Position) or IsInside(Refs.TabRail, Input.Position) then
			return
		end

		Dragging = true
		DragStart = Input.Position
		StartPosition = Refs.Main.Position
	end))

	Track(UserInputService.InputEnded:Connect(function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1 then
			Dragging = false
		end
	end))

	Track(UserInputService.InputChanged:Connect(function(Input)
		if not Alive or Closing then
			return
		end

		if Input.UserInputType ~= Enum.UserInputType.MouseMovement then
			return
		end

		if Dragging and DragStart and StartPosition then
			local Delta = Input.Position - DragStart

			Refs.Main.Position = UDim2.new(
				StartPosition.X.Scale,
				StartPosition.X.Offset + Delta.X,
				StartPosition.Y.Scale,
				StartPosition.Y.Offset + Delta.Y
			)

			return
		end

		local Camera = workspace.CurrentCamera

		if not Camera then
			return
		end

		local Viewport = Camera.ViewportSize

		if Viewport.X <= 0 or Viewport.Y <= 0 then
			return
		end

		local OffsetX = math.clamp((Input.Position.X / Viewport.X - 0.5) * 18, -9, 9)
		local OffsetY = math.clamp((Input.Position.Y / Viewport.Y - 0.5) * 14, -7, 7)

		Refs.AuraLeft.Position = UDim2.new(0.13, -OffsetX, 0.2, -OffsetY)
		Refs.AuraRight.Position = UDim2.new(0.87, OffsetX, 0.76, OffsetY)
		Refs.AuraCenter.Position = UDim2.new(0.7, OffsetX * 0.65, 0.18, -OffsetY * 0.65)
	end))

	local function Destroy()
		if not Alive then
			return
		end

		Alive = false
		Dragging = false

		for _, Connection in ipairs(Connections) do
			Connection:Disconnect()
		end

		table.clear(Connections)
	end

	return {
		Close = Close,
		Destroy = Destroy,
	}
end

return WindowController
