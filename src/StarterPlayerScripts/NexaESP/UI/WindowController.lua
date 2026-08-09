local WindowController = {}

function WindowController.bind(Context, Refs, Navigator, Primitives, Options)
	local UserInputService = Context.UserInputService
	local Tween = Primitives.Tween
	local Connections = {}
	local Alive = true
	local Closing = false
	local Minimized = false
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

	local function ClampWindowOffset(Position)
		local Camera = workspace.CurrentCamera

		if not Camera then
			return Position
		end

		local Viewport = Camera.ViewportSize
		local MaximumX = math.max(0, Viewport.X / 2 - 150)
		local MaximumY = math.max(0, Viewport.Y / 2 - 30)

		return UDim2.new(
			0.5,
			math.clamp(Position.X.Offset, -MaximumX, MaximumX),
			0.5,
			math.clamp(Position.Y.Offset, -MaximumY, MaximumY)
		)
	end

	local function Close()
		if not Alive or Closing then
			return
		end

		Closing = true
		Dragging = false
		Refs.CloseButton.Active = false
		Refs.RestoreCloseButton.Active = false

		local Fade = Tween(Refs.Root, 0.24, {
			GroupTransparency = 1,
		}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

		if not Minimized then
			Tween(Refs.MainScale, 0.24, {
				Scale = 0.94,
			}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		end

		Tween(Refs.Backdrop, 0.2, {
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

	local function Minimize()
		if not Alive or Closing or Minimized then
			return
		end

		Minimized = true
		Dragging = false
		Refs.MinimizeButton.Active = false

		local Fade = Tween(Refs.WindowStack, 0.2, {
			GroupTransparency = 1,
		}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

		Tween(Refs.MainScale, 0.2, {
			Scale = 0.96,
		}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

		Tween(Refs.Backdrop, 0.2, {
			BackgroundTransparency = 0.78,
		}, Enum.EasingStyle.Quad)

		Track(Fade.Completed:Once(function()
			if not Alive or Closing or not Minimized then
				return
			end

			Refs.WindowStack.Visible = false
			Refs.RestorePill.Visible = true
			Refs.RestorePill.Position = UDim2.new(1, 8, 0, 22)
			Tween(Refs.RestorePill, 0.24, {
				Position = UDim2.new(1, -22, 0, 22),
			}, Enum.EasingStyle.Quint)
		end))
	end

	local function Restore()
		if not Alive or Closing or not Minimized then
			return
		end

		Minimized = false
		Refs.RestorePill.Visible = false
		Refs.WindowStack.Visible = true
		Refs.WindowStack.GroupTransparency = 1
		Refs.MainScale.Scale = 0.96

		Tween(Refs.Backdrop, 0.22, {
			BackgroundTransparency = 0.46,
		}, Enum.EasingStyle.Quad)

		Tween(Refs.WindowStack, 0.28, {
			GroupTransparency = 0,
		}, Enum.EasingStyle.Quint)

		Tween(Refs.MainScale, 0.32, {
			Scale = 1,
		}, Enum.EasingStyle.Back)

		Refs.MinimizeButton.Active = true
	end

	Track(Refs.CloseButton.Activated:Connect(Close))
	Track(Refs.RestoreCloseButton.Activated:Connect(Close))
	Track(Refs.MinimizeButton.Activated:Connect(Minimize))
	Track(Refs.RestoreButton.Activated:Connect(Restore))

	Track(Refs.CloseButton.MouseEnter:Connect(function()
		if Alive and not Closing then
			Tween(Refs.CloseButton, 0.14, {
				BackgroundColor3 = Color3.fromRGB(255, 222, 231),
			})
		end
	end))

	Track(Refs.CloseButton.MouseLeave:Connect(function()
		if Alive and not Closing then
			Tween(Refs.CloseButton, 0.14, {
				BackgroundColor3 = Refs.CloseIdleColor,
			})
		end
	end))

	Track(Refs.Header.InputBegan:Connect(function(Input)
		if not Alive or Closing or Minimized then
			return
		end

		if Input.UserInputType ~= Enum.UserInputType.MouseButton1
			and Input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end

		if IsInside(Refs.CloseButton, Input.Position)
			or IsInside(Refs.MinimizeButton, Input.Position)
			or IsInside(Refs.TabRail, Input.Position)
			or IsInside(Refs.StatusPill, Input.Position) then
			return
		end

		Dragging = true
		DragStart = Input.Position
		StartPosition = Refs.WindowStack.Position
	end))

	Track(UserInputService.InputEnded:Connect(function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1
			or Input.UserInputType == Enum.UserInputType.Touch then
			Dragging = false
		end
	end))

	Track(UserInputService.InputChanged:Connect(function(Input)
		if not Alive or Closing or Minimized or not Dragging then
			return
		end

		if Input.UserInputType ~= Enum.UserInputType.MouseMovement
			and Input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end

		if not DragStart or not StartPosition then
			return
		end

		local Delta = Input.Position - DragStart
		Refs.WindowStack.Position = ClampWindowOffset(UDim2.new(
			StartPosition.X.Scale,
			StartPosition.X.Offset + Delta.X,
			StartPosition.Y.Scale,
			StartPosition.Y.Offset + Delta.Y
		))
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
		Minimize = Minimize,
		Restore = Restore,
		Destroy = Destroy,
	}
end

return WindowController
