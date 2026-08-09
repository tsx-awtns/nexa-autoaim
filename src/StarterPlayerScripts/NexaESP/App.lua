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

function App.start(Import, LoadAsset)
	assert(type(Import) == "function", "App.start requires a module loader.")

	local Preferences = Import("Config/Preferences")
	local Localization = Import("Config/Localization")
	local Settings = Import("Config/Settings")
	local Theme = Import("Config/Theme")
	local Runtime = Import("Core/Runtime")
	local ESPController = Import("ESP/Controller")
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
	local RuntimeHandle = {
		Destroyed = false,
	}

	Refs.SetSystemState(SettingsState.Enabled)

	local UIControls = Controls.create(
		Context,
		SettingsState,
		ThemeState,
		UIPrimitives,
		function(SettingName, Value)
			if SettingName == "Enabled" then
				Refs.SetSystemState(Value)
			end
		end,
		I18n
	)

	local Navigation = Navigator.create(Refs, ThemeState, UIPrimitives, I18n)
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
			App.start(Import, LoadAsset)
		end)
	end

	Pages.build(Navigation.Pages, UIControls, Navigation, I18n, PreferencesState, Context, {
		OnLanguageChanged = RebuildForLanguage,
	})
	Navigation.SwitchPage("Home")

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

	local ESP = ESPController.start(Context, SettingsState, UIPrimitives)
	local Pulse = StatusPulse.start(Refs, UIPrimitives)

	function RuntimeHandle:Destroy()
		if self.Destroyed then
			return
		end

		self.Destroyed = true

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
		if ESP then
			ESP.Destroy()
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

	print("[Nexa Wolf] Command deck loaded.")
	return RuntimeHandle
end

return App
