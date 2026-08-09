-- Shared layout, card chrome and lifecycle helpers for the NEXA controls.
-- This module intentionally owns every common UI connection so that the facade
-- can tear down a complete control deck in one predictable place.
local ControlsBase = {}

function ControlsBase.create(Context, Theme, Primitives, OnSettingChanged, I18n)
	local Create = Primitives.Create
	local Corner = Primitives.Corner
	local Stroke = Primitives.Stroke
	local Gradient = Primitives.Gradient
	local Tween = Primitives.Tween
	local Scale = Primitives.Scale
	local Connections = {}
	local LayoutOrders = setmetatable({}, { __mode = "k" })
	local Alive = true

	local function T(Key, Fallback, Parameters)
		if type(I18n) ~= "table" then
			return Fallback
		end

		local Translate = I18n.t or I18n.Translate
		if type(Translate) ~= "function" then
			return Fallback
		end

		local Success, Result = pcall(Translate, I18n, Key, Parameters)
		if Success and type(Result) == "string" and Result ~= "" and Result ~= ("[" .. Key .. "]") then
			return Result
		end

		return Fallback
	end

	local function Track(Connection)
		if Connection then
			table.insert(Connections, Connection)
		end
		return Connection
	end

	local function NextLayoutOrder(Parent)
		local Order = (LayoutOrders[Parent] or 0) + 1
		LayoutOrders[Parent] = Order
		return Order
	end

	local function Notify(SettingName, Value)
		if type(OnSettingChanged) == "function" then
			OnSettingChanged(SettingName, Value)
		end
	end

	local function CreateText(Parent, Properties)
		Properties.BackgroundTransparency = 1
		Properties.BorderSizePixel = 0
		Properties.ZIndex = Properties.ZIndex or 3
		Properties.Parent = Parent
		return Create("TextLabel", Properties)
	end

	local function AddCardChrome(Card, AccentColor)
		Corner(Card, 16)
		local CardStroke = Stroke(Card, Theme.StrokeSoft, 1, 0.34)
		Gradient(Card, Theme.Glass, Theme.Surface, 110, Theme.Surface2)

		local Accent = Create("Frame", {
			Name = "AccentLine",
			Position = UDim2.fromOffset(14, 0),
			Size = UDim2.new(1, -28, 0, 2),
			BackgroundColor3 = AccentColor or Theme.Purple,
			BackgroundTransparency = 0.1,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = Card,
		})
		Corner(Accent, 99)
		Gradient(Accent, Theme.Peach, Theme.Lavender, 0, AccentColor or Theme.Purple)

		local CardScale = Scale(Card, 1)
		Track(Card.MouseEnter:Connect(function()
			if not Alive then
				return
			end

			Tween(Card, 0.16, {
				BackgroundColor3 = Theme.SurfaceHover,
				BackgroundTransparency = 0.015,
			})
			Tween(CardStroke, 0.16, {
				Color = Theme.PurpleLight,
				Transparency = 0.08,
			})
			Tween(CardScale, 0.16, {
				Scale = 1.008,
			})
		end))

		Track(Card.MouseLeave:Connect(function()
			if not Alive then
				return
			end

			Tween(Card, 0.16, {
				BackgroundColor3 = Theme.Surface,
				BackgroundTransparency = 0.055,
			})
			Tween(CardStroke, 0.16, {
				Color = Theme.StrokeSoft,
				Transparency = 0.34,
			})
			Tween(CardScale, 0.16, {
				Scale = 1,
			})
		end))

		return Card
	end

	local function CreateCard(Parent, Size, Position, Name, AccentColor)
		local Properties = {
			Name = Name or "ControlCard",
			BackgroundColor3 = Theme.Surface,
			BackgroundTransparency = 0.055,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Active = true,
			Size = Size,
			Parent = Parent,
		}

		if Position then
			Properties.Position = Position
		else
			Properties.LayoutOrder = NextLayoutOrder(Parent)
		end

		return AddCardChrome(Create("Frame", Properties), AccentColor)
	end

	local function AddHitArea(Card, Callback)
		local HitArea = Create("TextButton", {
			Name = "HitArea",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			Active = true,
			ZIndex = 1,
			Parent = Card,
		})

		Track(HitArea.Activated:Connect(function()
			if Alive and type(Callback) == "function" then
				Callback()
			end
		end))

		return HitArea
	end

	local function CreateSection(Page, Title, Description)
		local Section = Create("Frame", {
			Name = "SectionHeader",
			Size = UDim2.new(1, -8, 0, 42),
			BackgroundTransparency = 1,
			LayoutOrder = NextLayoutOrder(Page),
			Parent = Page,
		})

		local Marker = Create("Frame", {
			Position = UDim2.fromOffset(2, 8),
			Size = UDim2.fromOffset(5, 24),
			BackgroundColor3 = Theme.Purple,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = Section,
		})
		Corner(Marker, 99)
		Gradient(Marker, Theme.Peach, Theme.Lavender, 90, Theme.Purple)

		CreateText(Section, {
			Position = UDim2.fromOffset(16, 3),
			Size = UDim2.new(1, -20, 0, 18),
			Text = Title,
			TextColor3 = Theme.Text,
			TextSize = 13,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
		})

		CreateText(Section, {
			Position = UDim2.fromOffset(16, 21),
			Size = UDim2.new(1, -20, 0, 14),
			Text = Description,
			TextColor3 = Theme.SubText,
			TextSize = 9,
			Font = Enum.Font.GothamMedium,
			TextXAlignment = Enum.TextXAlignment.Left,
		})

		return Section
	end

	local function Destroy()
		if not Alive then
			return
		end

		Alive = false
		for _, Connection in ipairs(Connections) do
			pcall(function()
				Connection:Disconnect()
			end)
		end
		table.clear(Connections)
		table.clear(LayoutOrders)
	end

	return {
		Context = Context,
		Theme = Theme,
		Create = Create,
		Corner = Corner,
		Stroke = Stroke,
		Gradient = Gradient,
		Tween = Tween,
		Scale = Scale,
		T = T,
		Track = Track,
		IsAlive = function()
			return Alive
		end,
		NextLayoutOrder = NextLayoutOrder,
		Notify = Notify,
		CreateText = CreateText,
		AddCardChrome = AddCardChrome,
		CreateCard = CreateCard,
		AddHitArea = AddHitArea,
		CreateSection = CreateSection,
		Destroy = Destroy,
	}
end

return ControlsBase
