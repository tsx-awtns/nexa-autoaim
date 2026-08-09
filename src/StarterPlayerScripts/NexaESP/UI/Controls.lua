-- Public Controls facade.  Keep this API stable: pages should not need to know
-- whether a control is implemented by the base, interactive or profile module.
local Controls = {}

local function createModule(Module, Name, ...)
	if type(Module) ~= "table" or type(Module.create) ~= "function" then
		error(("[Nexa Wolf] Missing controls module: %s"):format(Name), 2)
	end

	local Result = Module.create(...)
	if type(Result) ~= "table" then
		error(("[Nexa Wolf] Controls module did not initialize: %s"):format(Name), 2)
	end

	return Result
end

-- Modules is optional in the signature for backwards compatibility with callers
-- that already pass the original seven arguments.  The remote loader supplies it
-- through App.lua because loadstring modules do not have Roblox `script` requires.
function Controls.create(Context, Settings, Theme, Primitives, OnSettingChanged, I18n, AvatarViewport, Modules)
	Modules = type(Modules) == "table" and Modules
		or (type(Context) == "table" and Context.ControlsModules or nil)

	local Base = createModule(Modules and Modules.Base, "UI/ControlsBase", Context, Theme, Primitives, OnSettingChanged, I18n)
	local Interactive = createModule(Modules and Modules.Interactive, "UI/ControlsInteractive", Base, Settings)
	local Profile = createModule(Modules and Modules.Profile, "UI/ControlsProfile", Base, AvatarViewport)
	local Destroyed = false

	local function Destroy()
		if Destroyed then
			return
		end

		Destroyed = true
		pcall(Profile.Destroy)
		Base.Destroy()
	end

	return {
		CreateSection = Base.CreateSection,
		CreateToggle = Interactive.CreateToggle,
		CreateToggleGrid = Interactive.CreateToggleGrid,
		CreateSlider = Interactive.CreateSlider,
		CreateSliderGrid = Interactive.CreateSliderGrid,
		CreateWelcome = Profile.CreateWelcome,
		CreateProfile = Profile.CreateProfile,
		CreateActionGrid = Profile.CreateActionGrid,
		CreateSelect = Interactive.CreateSelect,
		StartProfileAvatars = Profile.StartProfileAvatars,
		IsProfileAvatarReady = Profile.IsProfileAvatarReady,
		Destroy = Destroy,
	}
end

return Controls
