local Config = script:WaitForChild("Config")
local Core = script:WaitForChild("Core")
local ESP = script:WaitForChild("ESP")
local UI = script:WaitForChild("UI")

local Settings = require(Config:WaitForChild("Settings"))
local Theme = require(Config:WaitForChild("Theme"))
local Runtime = require(Core:WaitForChild("Runtime"))
local ESPController = require(ESP:WaitForChild("Controller"))
local Controls = require(UI:WaitForChild("Controls"))
local Navigator = require(UI:WaitForChild("Navigation"))
local Pages = require(UI:WaitForChild("Pages"))
local Primitives = require(UI:WaitForChild("Primitives"))
local Shell = require(UI:WaitForChild("Shell"))
local StatusPulse = require(UI:WaitForChild("StatusPulse"))
local WindowController = require(UI:WaitForChild("WindowController"))

local App = {}

function App.start()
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
