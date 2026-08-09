local WindowController = {}

function WindowController.bind(Context, Refs, Navigator, Primitives)
	local UserInputService = Context.UserInputService
	local Main = Refs.Main
	local Sidebar = Refs.Sidebar
	local Header = Refs.Header
	local HeaderTitle = Refs.HeaderTitle
	local HeaderSub = Refs.HeaderSub
	local Minimize = Refs.Minimize
	local HeaderLine = Refs.HeaderLine
	local PageHolder = Refs.PageHolder
	local Tween = Primitives.Tween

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
							Navigator.GetCurrentPageInfo()
	
						HeaderTitle.Text =
							Info[1]
	
						HeaderSub.Text =
							Info[2]
					end
				)
			end
		end
	)
end

return WindowController
