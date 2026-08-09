-- Home/profile presentation and avatar lifecycle.  Avatar loading stays
-- asynchronous and is intentionally kept out of the main loading overlay.
local ControlsProfile = {}

function ControlsProfile.create(Base, AvatarViewport)
	local Create = Base.Create
	local Corner = Base.Corner
	local Stroke = Base.Stroke
	local Gradient = Base.Gradient
	local Tween = Base.Tween
	local Scale = Base.Scale
	local T = Base.T
	local Track = Base.Track
	local IsAlive = Base.IsAlive
	local CreateText = Base.CreateText
	local AddCardChrome = Base.AddCardChrome
	local CreateCard = Base.CreateCard
	local NextLayoutOrder = Base.NextLayoutOrder
	local Theme = Base.Theme
	local Context = Base.Context
	local ProfileAvatarPreviews = {}
	local ProfileAvatarsStarted = false
	local ProfileAvatarReady = false

	local function RefreshProfileAvatarReady()
		if not IsAlive() then
			ProfileAvatarReady = false
			return
		end
		if not ProfileAvatarsStarted then
			ProfileAvatarReady = false
			return
		end

		for _, Preview in ipairs(ProfileAvatarPreviews) do
			local Success, Ready = pcall(function()
				return Preview:IsReady()
			end)
			if not Success or Ready ~= true then
				ProfileAvatarReady = false
				return
			end
		end

		ProfileAvatarReady = true
	end

	local function StartProfileAvatars()
		if not IsAlive() or ProfileAvatarsStarted then
			return
		end

		ProfileAvatarsStarted = true
		ProfileAvatarReady = #ProfileAvatarPreviews == 0
		for _, Preview in ipairs(ProfileAvatarPreviews) do
			pcall(function()
				Preview:Start()
			end)
		end
		RefreshProfileAvatarReady()
	end

	local function CreateWelcome(Page, Greeting, Subtitle)
		local Card = CreateCard(Page, UDim2.new(1, -8, 0, 96), nil, "WelcomeCard", Theme.Purple)

		local Orb = Create("Frame", {
			Name = "WelcomeOrb",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -20, 0.5, 0),
			Size = UDim2.fromOffset(58, 58),
			BackgroundColor3 = Theme.Lavender,
			BackgroundTransparency = 0.38,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 2,
			Parent = Card,
		})
		Corner(Orb, 99)
		Gradient(Orb, Theme.Peach, Theme.Lavender, 125, Theme.Purple)

		local InnerOrb = Create("Frame", {
			Name = "WelcomeOrbCore",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(27, 27),
			BackgroundColor3 = Theme.Canvas,
			BackgroundTransparency = 0.16,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 3,
			Parent = Orb,
		})
		Corner(InnerOrb, 99)
		Stroke(InnerOrb, Theme.Canvas, 1, 0.24)

		local Pill = Create("Frame", {
			Name = "WelcomePill",
			Position = UDim2.fromOffset(18, 16),
			Size = UDim2.fromOffset(76, 18),
			BackgroundColor3 = Theme.Surface2,
			BackgroundTransparency = 0.08,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = Card,
		})
		Corner(Pill, 99)
		Stroke(Pill, Theme.PurpleLight, 1, 0.36)

		CreateText(Pill, {
			Size = UDim2.fromScale(1, 1),
			Text = "NEXA HOME",
			TextColor3 = Theme.Purple,
			TextSize = 7,
			Font = Enum.Font.GothamBold,
		})

		CreateText(Card, {
			Position = UDim2.fromOffset(18, 39),
			Size = UDim2.new(1, -108, 0, 22),
			Text = type(Greeting) == "string" and Greeting or "Welcome",
			TextColor3 = Theme.Text,
			TextSize = 17,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
		})

		CreateText(Card, {
			Position = UDim2.fromOffset(18, 62),
			Size = UDim2.new(1, -108, 0, 18),
			Text = type(Subtitle) == "string" and Subtitle or "Your personal NEXA workspace is ready.",
			TextColor3 = Theme.SubText,
			TextSize = 9,
			Font = Enum.Font.GothamMedium,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
		})

		return Card
	end

	local function GetProfileValue(Profile, Keys, Fallback)
		for _, Key in ipairs(Keys) do
			local Candidate = Profile[Key]

			if Candidate ~= nil and Candidate ~= "" then
				return Candidate
			end
		end

		return Fallback
	end

	local function CreateProfile(Page, Profile)
		Profile = type(Profile) == "table" and Profile or {}
		ProfileAvatarReady = false

		local Name = tostring(GetProfileValue(Profile, { "DisplayName", "Name", "Username" }, "Player"))
		local Handle = tostring(GetProfileValue(Profile, { "Handle", "Username", "Name" }, "Local player"))
		local Status = tostring(GetProfileValue(Profile, { "Status", "Subtitle", "Description" }, "Local session"))
		local Avatar = GetProfileValue(Profile, { "Avatar", "Image", "Thumbnail" }, nil)
		local UserId = GetProfileValue(Profile, { "UserId", "Id" }, nil)

		local Card = CreateCard(Page, UDim2.new(1, -8, 0, 116), nil, "ProfileCard", Theme.Pink)

		local AvatarMask = Create("CanvasGroup", {
			Name = "ProfileAvatar",
			Position = UDim2.fromOffset(18, 20),
			Size = UDim2.fromOffset(58, 58),
			BackgroundColor3 = Theme.Purple,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 3,
			Parent = Card,
		})
		Corner(AvatarMask, 99)
		Stroke(AvatarMask, Theme.Canvas, 2, 0.2)
		Gradient(AvatarMask, Theme.Peach, Theme.Lavender, 125, Theme.Purple)

		local AvatarImage = Create("ImageLabel", {
			Name = "AvatarImage",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = "",
			ImageTransparency = 1,
			ScaleType = Enum.ScaleType.Crop,
			Active = false,
			ZIndex = 5,
			Parent = AvatarMask,
		})
		Corner(AvatarImage, 99)

		local Initial = Name:sub(1, 1):upper()
		local InitialLabel = CreateText(AvatarMask, {
			Size = UDim2.fromScale(1, 1),
			Text = Initial ~= "" and Initial or "P",
			TextColor3 = Theme.Canvas,
			TextSize = 23,
			Font = Enum.Font.GothamBlack,
			Visible = true,
			ZIndex = 6,
		})

		local Preview
		if type(AvatarViewport) == "table" and type(AvatarViewport.new) == "function" then
			local Success, Result = pcall(AvatarViewport.new, {
				Parent = AvatarMask,
				LocalPlayer = Context.LocalPlayer,
				Players = Context.Players,
				ContentProvider = Context.ContentProvider,
				UserId = UserId,
				Thumbnail = Avatar,
				ThumbnailImage = AvatarImage,
				InitialLabel = InitialLabel,
				Tween = Tween,
				ZIndex = 4,
				OnReady = function()
					task.defer(RefreshProfileAvatarReady)
				end,
			})
			if Success and type(Result) == "table" then
				Preview = Result
			end
		end

		if not Preview then
			local FallbackStarted = false
			Preview = {
				Start = function()
					FallbackStarted = true
					task.defer(RefreshProfileAvatarReady)
				end,
				IsReady = function()
					return FallbackStarted
				end,
				Destroy = function() end,
			}
		end

		table.insert(ProfileAvatarPreviews, Preview)
		if ProfileAvatarsStarted then
			pcall(function()
				Preview:Start()
			end)
		end
		RefreshProfileAvatarReady()

		CreateText(Card, {
			Position = UDim2.fromOffset(90, 18),
			Size = UDim2.new(1, -204, 0, 19),
			Text = Name,
			TextColor3 = Theme.Text,
			TextSize = 14,
			Font = Enum.Font.GothamBold,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
		})

		CreateText(Card, {
			Position = UDim2.fromOffset(90, 38),
			Size = UDim2.new(1, -204, 0, 14),
			Text = "@" .. Handle,
			TextColor3 = Theme.Purple,
			TextSize = 8,
			Font = Enum.Font.GothamBold,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
		})

		CreateText(Card, {
			Position = UDim2.fromOffset(90, 58),
			Size = UDim2.new(1, -204, 0, 25),
			Text = Status,
			TextColor3 = Theme.SubText,
			TextSize = 8,
			Font = Enum.Font.GothamMedium,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
		})

		local Meta = Create("Frame", {
			Name = "ProfileMeta",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -17, 0.5, 0),
			Size = UDim2.fromOffset(90, 52),
			BackgroundColor3 = Theme.Surface2,
			BackgroundTransparency = 0.1,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = Card,
		})
		Corner(Meta, 14)
		Stroke(Meta, Theme.StrokeSoft, 1, 0.38)

		CreateText(Meta, {
			Position = UDim2.fromOffset(10, 9),
			Size = UDim2.new(1, -20, 0, 10),
			Text = T("home.profile", "PROFILE"),
			TextColor3 = Theme.Muted,
			TextSize = 7,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4,
		})

		CreateText(Meta, {
			Position = UDim2.fromOffset(10, 22),
			Size = UDim2.new(1, -20, 0, 18),
			Text = UserId and ("ID " .. tostring(UserId)) or T("common.ready", "CONNECTED"),
			TextColor3 = Theme.Text,
			TextSize = 8,
			Font = Enum.Font.GothamBold,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4,
		})

		return Card
	end

	local function CreateActionGrid(Page, Actions)
		Actions = type(Actions) == "table" and Actions or {}

		local Count = #Actions
		local Grid = Create("Frame", {
			Name = "ActionGrid",
			Size = UDim2.new(1, -8, 0, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = NextLayoutOrder(Page),
			Parent = Page,
		})

		if Count == 0 then
			return Grid
		end

		local Columns = Count <= 2 and Count or 3
		local Rows = math.ceil(Count / Columns)
		local Gap = 8
		local TileHeight = 82
		Grid.Size = UDim2.new(1, -8, 0, Rows * TileHeight + (Rows - 1) * Gap)

		for Index, Action in ipairs(Actions) do
			Action = type(Action) == "table" and Action or {}

			local Column = (Index - 1) % Columns
			local Row = math.floor((Index - 1) / Columns)
			local Accent = typeof(Action.Accent) == "Color3" and Action.Accent or Theme.Purple
			local Button = AddCardChrome(Create("TextButton", {
				Name = "Action" .. tostring(Index),
				Position = UDim2.new(
					Column / Columns,
					Column * Gap / Columns,
					0,
					Row * (TileHeight + Gap)
				),
				Size = UDim2.new(1 / Columns, -Gap * (Columns - 1) / Columns, 0, TileHeight),
				BackgroundColor3 = Theme.Surface,
				BackgroundTransparency = 0.055,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				Active = true,
				Parent = Grid,
			}), Accent)

			local Dot = Create("Frame", {
				Position = UDim2.fromOffset(15, 15),
				Size = UDim2.fromOffset(7, 7),
				BackgroundColor3 = Accent,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 3,
				Parent = Button,
			})
			Corner(Dot, 99)

			CreateText(Button, {
				Position = UDim2.fromOffset(28, 10),
				Size = UDim2.new(1, -47, 0, 20),
				Text = type(Action.Title) == "string" and Action.Title or "Action",
				TextColor3 = Theme.Text,
				TextSize = 11,
				Font = Enum.Font.GothamBold,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
			})

			CreateText(Button, {
				Position = UDim2.fromOffset(15, 35),
				Size = UDim2.new(1, -30, 0, 28),
				Text = type(Action.Description) == "string" and Action.Description or "Open this workspace.",
				TextColor3 = Theme.SubText,
				TextSize = 8,
				Font = Enum.Font.GothamMedium,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
			})

			local Arrow = CreateText(Button, {
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -13, 1, -8),
				Size = UDim2.fromOffset(14, 14),
				Text = ">",
				TextColor3 = Accent,
				TextSize = 13,
				Font = Enum.Font.GothamBold,
				TextXAlignment = Enum.TextXAlignment.Right,
			})

			local ButtonScale = Scale(Button, 1)
			Track(Button.InputBegan:Connect(function(Input)
				if not IsAlive() then
					return
				end

				if Input.UserInputType == Enum.UserInputType.MouseButton1
					or Input.UserInputType == Enum.UserInputType.Touch then
					Tween(ButtonScale, 0.1, { Scale = 0.97 })
					Tween(Arrow, 0.1, { TextColor3 = Theme.Text })
				end
			end))

			Track(Button.InputEnded:Connect(function(Input)
				if Input.UserInputType == Enum.UserInputType.MouseButton1
					or Input.UserInputType == Enum.UserInputType.Touch then
					Tween(ButtonScale, 0.14, { Scale = 1 })
					Tween(Arrow, 0.14, { TextColor3 = Accent })
				end
			end))

			Track(Button.Activated:Connect(function()
				if IsAlive() and type(Action.Callback) == "function" then
					Action.Callback(Action, Index)
				end
			end))
		end

		return Grid
	end

	local function Destroy()
		for _, Preview in ipairs(ProfileAvatarPreviews) do
			pcall(function()
				Preview:Destroy()
			end)
		end
		table.clear(ProfileAvatarPreviews)
		ProfileAvatarReady = false
	end

	return {
		CreateWelcome = CreateWelcome,
		CreateProfile = CreateProfile,
		CreateActionGrid = CreateActionGrid,
		StartProfileAvatars = StartProfileAvatars,
		IsProfileAvatarReady = function()
			RefreshProfileAvatarReady()
			return ProfileAvatarsStarted and ProfileAvatarReady
		end,
		Destroy = Destroy,
	}
end

return ControlsProfile
