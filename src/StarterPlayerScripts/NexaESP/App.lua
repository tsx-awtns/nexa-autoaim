local App = {}

local function copySettings(Source)
	local Result = {}
	if type(Source) ~= "table" then
		return Result
	end

	for Key, Value in pairs(Source) do
		Result[Key] = Value
	end

	return Result
end

local function restoreSettings(Destination, Snapshot)
	if type(Destination) ~= "table" or type(Snapshot) ~= "table" then
		return
	end

	for Key, Value in pairs(Snapshot) do
		if Destination[Key] ~= nil and typeof(Destination[Key]) == typeof(Value) then
			Destination[Key] = Value
		end
	end
end

function App.start(Import, LoadAsset, Options)
	assert(type(Import) == "function", "App.start requires a module loader.")
	Options = type(Options) == "table" and Options or {}

	local Preferences = Import("Config/Preferences")
	local Localization = Import("Config/Localization")
	local Settings = Import("Config/Settings")
	local Theme = Import("Config/Theme")
	local Runtime = Import("Core/Runtime")
	local AimAssist = Import("ESP/AimAssist")
	local ESPController = Import("ESP/Controller")
	local ThirdEye = Import("ESP/ThirdEye")
	local AvatarViewport = Import("UI/AvatarViewport")
	local ControlsBase = Import("UI/ControlsBase")
	local ControlsInteractive = Import("UI/ControlsInteractive")
	local ControlsProfile = Import("UI/ControlsProfile")
	local Controls = Import("UI/Controls")
	local Navigator = Import("UI/Navigation")
	local Pages = Import("UI/Pages")
	local Primitives = Import("UI/Primitives")
	local Shell = Import("UI/Shell")
	local StatusPulse = Import("UI/StatusPulse")
	local WindowController = Import("UI/WindowController")

	local Environment = type(getgenv) == "function" and getgenv() or _G
	local Previous = Environment.__NEXA_WOLF_RUNTIME

	if type(Previous) == "table" and type(Previous.Destroy) == "function" then
		pcall(function()
			Previous:Destroy()
		end)
	end

	local Context = Runtime.new()
	local OldGui = Context.PlayerGui:FindFirstChild("NexaESPLab")

	if OldGui then
		OldGui:Destroy()
	end

	local PreferencesState = Preferences.new()
	local I18n = Localization.new(PreferencesState)
	local SettingsState = Settings.new()
	local PendingSettings = Environment.__NEXA_WOLF_PENDING_SETTINGS
	Environment.__NEXA_WOLF_PENDING_SETTINGS = nil
	restoreSettings(SettingsState, PendingSettings)
	local ThemeState = Theme.new()
	local UIPrimitives = Primitives.new(ThemeState, Context.TweenService)
	local Refs = Shell.create(Context, ThemeState, UIPrimitives, LoadAsset, I18n)
	local Loading = Refs.Loading
	local RuntimeHandle = {
		Destroyed = false,
	}

	if type(Loading) == "table" then
		if type(Loading.SetProgress) == "function" then
			Loading.SetProgress(0.08, "INITIALIZING NEXA", "Opening your local wolf workspace.")
		end
		if type(Loading.StartVisualAssets) == "function" then
			Loading.StartVisualAssets()
		end
	end

	Refs.SetSystemState(SettingsState.Enabled)
	if type(Refs.SetSidebarStatus) == "function" then
		Refs.SetSidebarStatus(SettingsState)
	end

	local UIControls = Controls.create(
		Context,
		SettingsState,
		ThemeState,
		UIPrimitives,
		function(SettingName, Value)
			if SettingName == "Enabled" then
				Refs.SetSystemState(Value)
			end

			if type(Refs.SetSidebarStatus) == "function" then
				Refs.SetSidebarStatus(SettingsState)
			end
		end,
		I18n,
		AvatarViewport,
		{
			Base = ControlsBase,
			Interactive = ControlsInteractive,
			Profile = ControlsProfile,
		}
	)

	local Navigation = Navigator.create(Refs, ThemeState, UIPrimitives, I18n)
	if type(Loading) == "table" and type(Loading.SetProgress) == "function" then
		Loading.SetProgress(0.34, "BUILDING INTERFACE", "Creating the NEXA control deck.")
	end
	local SidebarStatusConnection = nil
	if Refs.SidebarStatusButton then
		SidebarStatusConnection = Refs.SidebarStatusButton.Activated:Connect(function()
			Navigation.OpenSection("ESP", "Overview")
		end)
	end
	local RestartQueued = false

	local function RebuildForLanguage()
		if RuntimeHandle.Destroyed or RestartQueued then
			return
		end

		RestartQueued = true
		Environment.__NEXA_WOLF_PENDING_SETTINGS = copySettings(SettingsState)

		-- A compact rebuild is the most reliable way to refresh every label,
		-- option and navigation item without leaving old event connections alive.
		task.defer(function()
			if RuntimeHandle.Destroyed then
				return
			end

			RuntimeHandle:Destroy()
			App.start(Import, LoadAsset, {
				SkipLoading = true,
				AimAssist = Options.AimAssist,
			})
		end)
	end

	Pages.build(Navigation.Pages, UIControls, Navigation, I18n, PreferencesState, Context, {
		OnLanguageChanged = RebuildForLanguage,
		Settings = SettingsState,
	})
	Navigation.SwitchPage("Home")
	if type(Loading) == "table" and type(Loading.SetProgress) == "function" then
		Loading.SetProgress(0.56, "SYNCING PROFILE", "Requesting your Roblox profile image.")
	end

	local Window = WindowController.bind(
		Context,
		Refs,
		Navigation,
		UIPrimitives,
		{
			OnClose = function()
				RuntimeHandle:Destroy()
			end,
		}
	)

	local ESP = ESPController.start(Context, SettingsState, UIPrimitives, ThirdEye, Refs)
	-- Keep the aim-radius HUD inside the single NEXA ScreenGui tree. Copy optional
	-- local filters/callbacks so a language rebuild cannot mutate the caller's table.
	local AimOptions = {}
	if type(Options.AimAssist) == "table" then
		for Key, Value in pairs(Options.AimAssist) do
			AimOptions[Key] = Value
		end
	end
	AimOptions.HudRoot = Refs.Root
	local Aim = AimAssist.start(Context, SettingsState, AimOptions)
	local Pulse = StatusPulse.start(Refs, UIPrimitives)

	if type(Loading) == "table" and type(Loading.SetProgress) == "function" then
		Loading.SetProgress(0.76, "STARTING ENGINE", "Preparing responsive visual controls.")
	end

	local ProfileAvatarsStarted = false
	local function StartProfileAvatars()
		if RuntimeHandle.Destroyed or ProfileAvatarsStarted then
			return
		end

		ProfileAvatarsStarted = true
		if type(UIControls) == "table" and type(UIControls.StartProfileAvatars) == "function" then
			local Success, StartError = pcall(UIControls.StartProfileAvatars)
			if not Success then
				warn("[Nexa Avatar] Could not start the Home avatar: " .. tostring(StartError))
			end
		end
	end

	local function FinishStartup()
		if type(Loading) ~= "table" or type(Loading.Complete) ~= "function" then
			StartProfileAvatars()
			return
		end

		if Options.SkipLoading then
			if type(Loading.SetProgress) == "function" then
				Loading.SetProgress(1, "READY", "Refreshing your NEXA workspace.")
			end
			Loading.Complete(true, StartProfileAvatars)
			return
		end

		task.spawn(function()
			local StartedAt = os.clock()
			local Deadline = StartedAt + 20
			local LastProgressBucket = -1

			while not RuntimeHandle.Destroyed and os.clock() < Deadline do
				local AssetsReady = type(Loading.IsVisualAssetsReady) ~= "function" or Loading.IsVisualAssetsReady()

				if AssetsReady then
					break
				end

				if type(Loading.SetProgress) == "function" then
					local ElapsedRatio = math.clamp((os.clock() - StartedAt) / 20, 0, 1)
					local WaitingProgress = 0.82 + ElapsedRatio * 0.12
					local ProgressBucket = math.floor(ElapsedRatio * 20)
					if ProgressBucket ~= LastProgressBucket then
						LastProgressBucket = ProgressBucket
						Loading.SetProgress(WaitingProgress, "LOADING WOLF ASSETS", "Rendering the animated wolf artwork and its safe fallback.")
					end
				end

				task.wait(0.05)
			end

			if RuntimeHandle.Destroyed then
				return
			end

			local AssetsReady = type(Loading.IsVisualAssetsReady) ~= "function" or Loading.IsVisualAssetsReady()
			if type(Loading.SetProgress) == "function" then
				if AssetsReady then
					Loading.SetProgress(0.96, "FINALIZING", "The NEXA interface and wolf animation are ready.")
				else
					Loading.SetProgress(0.96, "ARTWORK FALLBACK", "The safe NEXA artwork will remain available while assets retry.")
				end
			end

			task.wait(0.16)
			if not RuntimeHandle.Destroyed then
				Loading.Complete(false, StartProfileAvatars)
			end
		end)
	end

	function RuntimeHandle:Destroy()
		if self.Destroyed then
			return
		end

		self.Destroyed = true
		if type(Loading) == "table" and type(Loading.Destroy) == "function" then
			Loading.Destroy()
		end

		if Window then
			Window.Destroy()
		end
		if Pulse then
			Pulse.Destroy()
		end
		if UIControls then
			UIControls.Destroy()
		end
		if Navigation then
			Navigation.Destroy()
		end
		if SidebarStatusConnection then
			SidebarStatusConnection:Disconnect()
			SidebarStatusConnection = nil
		end
		if ESP then
			ESP.Destroy()
		end
		if Aim then
			Aim.Destroy()
		end
		if I18n and type(I18n.Destroy) == "function" then
			I18n:Destroy()
		end
		if PreferencesState and type(PreferencesState.Destroy) == "function" then
			PreferencesState:Destroy()
		end
		Refs.Destroy()

		if Environment.__NEXA_WOLF_RUNTIME == self then
			Environment.__NEXA_WOLF_RUNTIME = nil
		end
	end

	Refs.ScreenGui.Destroying:Once(function()
		RuntimeHandle:Destroy()
	end)

	Environment.__NEXA_WOLF_RUNTIME = RuntimeHandle
	FinishStartup()

	print("[Nexa Wolf] Command deck loaded.")
	return RuntimeHandle
end

return App
