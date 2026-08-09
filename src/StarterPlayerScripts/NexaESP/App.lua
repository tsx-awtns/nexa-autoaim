local App = {}

function App.start(Import, LoadAsset)
	assert(type(Import) == "function", "App.start requires a module loader.")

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

	local SettingsState = Settings.new()
	local ThemeState = Theme.new()
	local UIPrimitives = Primitives.new(ThemeState, Context.TweenService)
	local Refs = Shell.create(Context, ThemeState, UIPrimitives, LoadAsset)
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
		end
	)

	local Navigation = Navigator.create(Refs, ThemeState, UIPrimitives)
	Pages.build(Navigation.Pages, UIControls)
	Navigation.SwitchPage("Overview")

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

		Window.Destroy()
		Pulse.Destroy()
		UIControls.Destroy()
		Navigation.Destroy()
		ESP.Destroy()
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
