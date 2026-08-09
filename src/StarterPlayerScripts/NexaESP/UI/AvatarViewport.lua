local AvatarViewport = {
	Version = 1,
}

local function safeDestroy(InstanceValue)
	if typeof(InstanceValue) == "Instance" then
		pcall(function()
			InstanceValue:Destroy()
		end)
	end
end

local function isUsableContent(Value)
	if type(Value) == "string" then
		return Value ~= ""
	end

	local Success, ValueType = pcall(typeof, Value)
	return Success and ValueType == "Content"
end

local function contentKey(Value)
	if not isUsableContent(Value) then
		return nil
	end
	if type(Value) == "string" then
		return Value
	end

	local Success, Result = pcall(tostring, Value)
	return Success and type(Result) == "string" and Result ~= "" and Result or "<native-content>"
end

local function assignImageContent(ImageLabel, Content)
	if typeof(ImageLabel) ~= "Instance" or not isUsableContent(Content) then
		return false
	end

	local TypeOk, RobloxType = pcall(typeof, Content)
	if TypeOk and RobloxType == "Content" then
		local Assigned = pcall(function()
			ImageLabel.ImageContent = Content
		end)
		if Assigned then
			return true
		end
	end

	local Key = contentKey(Content)
	return Key ~= nil and pcall(function()
		ImageLabel.Image = Key
	end)
end

local function isImageLoaded(ImageLabel)
	local Success, Loaded = pcall(function()
		return ImageLabel.IsLoaded
	end)
	return Success and Loaded == true
end

local function sanitizeModel(Model)
	if typeof(Model) ~= "Instance" or not Model:IsA("Model") then
		return false
	end

	local Tools = {}
	local HasPart = false
	for _, Descendant in ipairs(Model:GetDescendants()) do
		if Descendant:IsA("Tool") then
			table.insert(Tools, Descendant)
		elseif Descendant:IsA("BaseScript") or Descendant:IsA("ModuleScript") or Descendant:IsA("Sound") then
			Descendant:Destroy()
		elseif Descendant:IsA("BasePart") then
			HasPart = true
			Descendant.Anchored = true
			Descendant.CanCollide = false
			Descendant.CanTouch = false
			Descendant.CanQuery = false
			Descendant.LocalTransparencyModifier = 0
			Descendant.CastShadow = false
		elseif Descendant:IsA("Humanoid") then
			pcall(function()
				Descendant.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
				Descendant.NameDisplayDistance = 0
				Descendant.HealthDisplayDistance = 0
			end)
		end
	end

	for _, Tool in ipairs(Tools) do
		if Tool.Parent then
			Tool:Destroy()
		end
	end

	return HasPart
end

local function cloneCharacter(Character)
	if typeof(Character) ~= "Instance" or not Character:IsA("Model") then
		return nil
	end

	local WasArchivable
	pcall(function()
		WasArchivable = Character.Archivable
		Character.Archivable = true
	end)

	local Success, Clone = pcall(function()
		return Character:Clone()
	end)

	if WasArchivable ~= nil then
		pcall(function()
			Character.Archivable = WasArchivable
		end)
	end

	return Success and Clone or nil
end

function AvatarViewport.new(Options)
	Options = type(Options) == "table" and Options or {}
	local Parent = Options.Parent
	assert(typeof(Parent) == "Instance", "AvatarViewport requires a Parent instance.")

	local LocalPlayer = Options.LocalPlayer
	local Players = Options.Players
	local ContentProvider = Options.ContentProvider
	local ThumbnailImage = Options.ThumbnailImage
	local InitialLabel = Options.InitialLabel
	local Tween = Options.Tween
	local UserId = tonumber(Options.UserId)
	local SuppliedThumbnail = Options.Thumbnail
	local OnReady = Options.OnReady

	if not Players then
		pcall(function()
			Players = game:GetService("Players")
		end)
	end
	if not ContentProvider then
		pcall(function()
			ContentProvider = game:GetService("ContentProvider")
		end)
	end
	if not LocalPlayer and Players then
		pcall(function()
			LocalPlayer = Players.LocalPlayer
		end)
	end
	if not UserId and LocalPlayer then
		pcall(function()
			UserId = LocalPlayer.UserId
		end)
	end

	local Viewport = Instance.new("ViewportFrame")
	Viewport.Name = "AvatarViewport"
	Viewport.Size = UDim2.fromScale(1, 1)
	Viewport.BackgroundTransparency = 1
	Viewport.Ambient = Color3.fromRGB(184, 156, 226)
	Viewport.LightColor = Color3.fromRGB(255, 241, 250)
	Viewport.LightDirection = Vector3.new(-0.7, -0.8, -1)
	Viewport.ImageTransparency = 1
	Viewport.Visible = false
	Viewport.Active = false
	Viewport.ZIndex = tonumber(Options.ZIndex) or 4
	Viewport.Parent = Parent

	local ViewportCorner = Instance.new("UICorner")
	ViewportCorner.CornerRadius = UDim.new(1, 0)
	ViewportCorner.Parent = Viewport

	local World = Instance.new("WorldModel")
	World.Name = "AvatarWorld"
	World.Parent = Viewport

	local Camera = Instance.new("Camera")
	Camera.Name = "AvatarCamera"
	Camera.FieldOfView = 28
	Camera.Parent = Viewport
	Viewport.CurrentCamera = Camera

	local Started = false
	local Ready = false
	local ReadyKind = nil
	local Destroyed = false
	local Token = 0
	local ModelPriority = 0
	local CharacterFallbackAttempted = false
	local ThumbnailStarted = false
	local ThumbnailShown = false
	local ThumbnailCommit = false

	local function IsCurrent(CurrentToken)
		return not Destroyed and CurrentToken == Token and Viewport.Parent ~= nil
	end

	local function SetInitialVisible(Visible)
		if typeof(InitialLabel) ~= "Instance" or not InitialLabel.Parent then
			return
		end

		if Visible then
			InitialLabel.Visible = true
			InitialLabel.TextTransparency = 0
			return
		end

		if type(Tween) == "function" then
			Tween(InitialLabel, 0.12, { TextTransparency = 1 })
		else
			InitialLabel.TextTransparency = 1
		end
		task.delay(0.12, function()
			if not Destroyed and InitialLabel.Parent and InitialLabel.TextTransparency >= 0.98 then
				InitialLabel.Visible = false
			end
		end)
	end

	local function MarkReady(Kind)
		if Destroyed then
			return
		end

		ReadyKind = Kind or ReadyKind or "initial"
		if Ready then
			return
		end

		Ready = true
		if type(OnReady) == "function" then
			pcall(OnReady, ReadyKind)
		end
	end

	local function FrameModel(Model)
		local Success, BoxCFrame, BoxSize = pcall(function()
			return Model:GetBoundingBox()
		end)
		if not Success or typeof(BoxCFrame) ~= "CFrame" or typeof(BoxSize) ~= "Vector3" then
			return false
		end

		local PixelSize = Viewport.AbsoluteSize
		local Aspect = PixelSize.Y > 0 and PixelSize.X / PixelSize.Y or 1
		Aspect = math.max(0.35, Aspect)
		local VerticalFov = math.rad(Camera.FieldOfView)
		local HorizontalFov = 2 * math.atan(math.tan(VerticalFov * 0.5) * Aspect)
		local VerticalDistance = (BoxSize.Y * 0.5) / math.max(0.01, math.tan(VerticalFov * 0.5))
		local HorizontalDistance = (BoxSize.X * 0.5) / math.max(0.01, math.tan(HorizontalFov * 0.5))
		local Distance = (math.max(VerticalDistance, HorizontalDistance) + BoxSize.Z * 0.55) * 1.12
		local ThreeQuarter = 0
		local Direction = Vector3.new(math.sin(ThreeQuarter), 0.035, -math.cos(ThreeQuarter)).Unit
		local Target = BoxCFrame.Position + Vector3.new(0, BoxSize.Y * 0.015, 0)

		Camera.CFrame = CFrame.lookAt(Target + Direction * Distance, Target, Vector3.new(0, 1, 0))
		Viewport.CurrentCamera = Camera
		return true
	end

	local function ShowModel(Model, Priority, CurrentToken)
		if not IsCurrent(CurrentToken) or ModelPriority > Priority then
			safeDestroy(Model)
			return false
		end
		if not sanitizeModel(Model) then
			safeDestroy(Model)
			return false
		end

		pcall(function()
			Model:PivotTo(CFrame.Angles(0, math.rad(-15), 0))
		end)

		if not IsCurrent(CurrentToken) or ModelPriority > Priority then
			safeDestroy(Model)
			return false
		end

		if not FrameModel(Model) then
			safeDestroy(Model)
			return false
		end

		World:ClearAllChildren()
		Model.Name = Priority >= 2 and "UserIdAvatar" or "CharacterAvatar"
		Model.Parent = World

		ModelPriority = Priority
		ThumbnailShown = false
		if typeof(ThumbnailImage) == "Instance" and ThumbnailImage.Parent then
			ThumbnailImage.ImageTransparency = 1
		end
		Viewport.Visible = true
		Viewport.ImageTransparency = 1
		if type(Tween) == "function" then
			Tween(Viewport, 0.18, { ImageTransparency = 0 })
		else
			Viewport.ImageTransparency = 0
		end

		task.wait()
		if IsCurrent(CurrentToken) and Model.Parent == World then
			SetInitialVisible(false)
			MarkReady(Priority >= 2 and "userid-model" or "character-model")
			return true
		end
		return false
	end

	local function WaitForImage(ImageLabel, Timeout, CurrentToken)
		local Deadline = os.clock() + Timeout
		while IsCurrent(CurrentToken) and ImageLabel.Parent and os.clock() < Deadline do
			if isImageLoaded(ImageLabel) then
				return true
			end
			task.wait(0.05)
		end
		return IsCurrent(CurrentToken) and ImageLabel.Parent and isImageLoaded(ImageLabel) or false
	end

	local function ProbeContent(Content, Timeout, CurrentToken)
		if not IsCurrent(CurrentToken) or ModelPriority > 0 or ThumbnailShown or not isUsableContent(Content) then
			return false
		end

		local Probe = Instance.new("ImageLabel")
		Probe.Name = "AvatarLoadProbe"
		Probe.Position = UDim2.fromOffset(-4, -4)
		Probe.Size = UDim2.fromOffset(1, 1)
		Probe.BackgroundTransparency = 1
		Probe.ImageTransparency = 1
		Probe.Visible = true
		Probe.Parent = Parent
		if not assignImageContent(Probe, Content) then
			Probe:Destroy()
			return false
		end

		if ContentProvider then
			task.spawn(function()
				pcall(function()
					ContentProvider:PreloadAsync({ Probe })
				end)
			end)
		end

		local Loaded = WaitForImage(Probe, Timeout, CurrentToken)
		safeDestroy(Probe)
		return Loaded
	end

	local function CommitThumbnail(Content, CurrentToken)
		while IsCurrent(CurrentToken) and ThumbnailCommit and not ThumbnailShown do
			task.wait(0.03)
		end
		if not IsCurrent(CurrentToken) or ModelPriority > 0 or ThumbnailShown then
			return ThumbnailShown
		end
		if typeof(ThumbnailImage) ~= "Instance" or not ThumbnailImage.Parent then
			return false
		end

		ThumbnailCommit = true
		ThumbnailImage.ImageTransparency = 1
		pcall(function()
			ThumbnailImage.Image = ""
		end)
		task.wait()

		local Assigned = IsCurrent(CurrentToken) and assignImageContent(ThumbnailImage, Content)
		local Loaded = Assigned and WaitForImage(ThumbnailImage, 2.8, CurrentToken)
		if Loaded and IsCurrent(CurrentToken) and ModelPriority == 0 then
			ThumbnailShown = true
			Viewport.Visible = false
			if type(Tween) == "function" then
				Tween(ThumbnailImage, 0.18, { ImageTransparency = 0 })
			else
				ThumbnailImage.ImageTransparency = 0
			end
			SetInitialVisible(false)
			MarkReady("thumbnail")
		end

		ThumbnailCommit = false
		return ThumbnailShown
	end

	local function TryThumbnail(Content, Timeout, CurrentToken)
		return ProbeContent(Content, Timeout, CurrentToken) and CommitThumbnail(Content, CurrentToken)
	end

	local function StartThumbnailFallback(CurrentToken)
		if ThumbnailStarted or not IsCurrent(CurrentToken) or ModelPriority > 0 then
			return
		end
		ThumbnailStarted = true

		task.spawn(function()
			if isUsableContent(SuppliedThumbnail) and TryThumbnail(SuppliedThumbnail, 2.5, CurrentToken) then
				return
			end
			if not IsCurrent(CurrentToken) or ModelPriority > 0 then
				return
			end

			local ApiContent
			local ApiReady = false
			if Players and UserId and UserId > 0 then
				local Success, Content, IsReady = pcall(function()
					return Players:GetUserThumbnailAsync(
						UserId,
						Enum.ThumbnailType.HeadShot,
						Enum.ThumbnailSize.Size150x150
					)
				end)
				if Success then
					ApiContent = Content
					ApiReady = IsReady == true
				end
			end

			local ApiTimeout = ApiReady and 3 or 1.75
			if isUsableContent(ApiContent) and TryThumbnail(ApiContent, ApiTimeout, CurrentToken) then
				return
			end
			if not IsCurrent(CurrentToken) or ModelPriority > 0 then
				return
			end

			if UserId and UserId > 0 then
				local Direct = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", UserId)
				if TryThumbnail(Direct, 3, CurrentToken) then
					return
				end
			end

			if IsCurrent(CurrentToken) and ModelPriority == 0 and not ThumbnailShown then
				SetInitialVisible(true)
				MarkReady("initial")
			end
		end)
	end

	local Handle = {}

	function Handle:Start()
		if Destroyed or Started then
			return
		end
		Started = true
		Token = Token + 1
		local CurrentToken = Token
		SetInitialVisible(true)
		local ExistingCharacter = LocalPlayer and LocalPlayer.Character or nil

		local function StartCharacterFallback()
			if CharacterFallbackAttempted or not IsCurrent(CurrentToken) or ModelPriority >= 2 then
				return false
			end

			CharacterFallbackAttempted = true
			local Clone = cloneCharacter(ExistingCharacter)
			if not Clone then
				return false
			end

			task.spawn(function()
				if not ShowModel(Clone, 1, CurrentToken) and IsCurrent(CurrentToken) and ModelPriority == 0 then
					StartThumbnailFallback(CurrentToken)
				end
			end)
			return true
		end

		-- The account-derived humanoid is the authoritative preview.  A character
		-- clone can already be visible while this yielding request is in flight.
		task.spawn(function()
			local Success, Model = false, nil
			if Players and UserId and UserId > 0 then
				Success, Model = pcall(function()
					return Players:CreateHumanoidModelFromUserIdAsync(UserId)
				end)
			end

			if not IsCurrent(CurrentToken) then
				safeDestroy(Model)
				return
			end
			if Success and typeof(Model) == "Instance" and ShowModel(Model, 2, CurrentToken) then
				return
			end
			safeDestroy(Model)
			if ModelPriority == 0 and not StartCharacterFallback() then
				StartThumbnailFallback(CurrentToken)
			end
		end)

		task.delay(1.25, function()
			if IsCurrent(CurrentToken) and ModelPriority == 0 then
				if not StartCharacterFallback() then
					StartThumbnailFallback(CurrentToken)
				end
			end
		end)

		-- A permanently yielding service request must not prevent the visible
		-- initial from becoming an honest final fallback.
		task.delay(9, function()
			if IsCurrent(CurrentToken) and ModelPriority == 0 and not ThumbnailShown then
				SetInitialVisible(true)
				MarkReady("initial")
			end
		end)
	end

	function Handle:IsReady()
		return Started and Ready
	end

	function Handle:GetReadyKind()
		return ReadyKind
	end

	function Handle:Destroy()
		if Destroyed then
			return
		end
		Destroyed = true
		Token = Token + 1
		safeDestroy(Viewport)
	end

	return Handle
end

return AvatarViewport
