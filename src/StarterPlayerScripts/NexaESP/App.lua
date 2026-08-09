local App = {}

function App.start(Import)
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

	local Context = Runtime.new()

	local OldGui = Context.PlayerGui:FindFirstChild("NexaESPLab")

	if OldGui then
		OldGui:Destroy()
	end

	local SettingsState = Settings.new()
	local ThemeState = Theme.new()
	local UIPrimitives = Primitives.new(ThemeState, Context.TweenService)
	local Refs = Shell.create(Context, ThemeState, UIPrimitives)
	local Navigation = Navigator.create(Refs, ThemeState, UIPrimitives)
	local UIControls = Controls.create(Context, SettingsState, ThemeState, UIPrimitives)

	Pages.build(Navigation.Pages, UIControls)
	Navigation.SwitchPage("Overview")
	WindowController.bind(Context, Refs, Navigation, UIPrimitives)
	ESPController.start(Context, SettingsState, UIPrimitives)
	StatusPulse.start(Refs, UIPrimitives)

	print("[Nexa ESP Lab] Loaded successfully")
end

return App
