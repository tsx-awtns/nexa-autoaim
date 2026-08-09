local BASE_URL = "https://raw.githubusercontent.com/tsx-awtns/nexa-autoaim/main/src/StarterPlayerScripts/NexaESP/"

if type(loadstring) ~= "function" then
	error("This loader requires loadstring.", 0)
end

if type(game.HttpGet) ~= "function" then
	error("This loader requires game:HttpGet.", 0)
end

local ModuleCache = {}
local Loading = {}

local function Import(ModulePath)
	if ModuleCache[ModulePath] ~= nil then
		return ModuleCache[ModulePath]
	end

	if Loading[ModulePath] then
		error(("Circular remote module dependency: %s"):format(ModulePath), 0)
	end

	Loading[ModulePath] = true

	local URL = BASE_URL .. ModulePath .. ".lua"
	local Fetched, SourceOrError = pcall(function()
		return game:HttpGet(URL)
	end)

	if not Fetched then
		Loading[ModulePath] = nil
		error(("Could not download %s: %s"):format(ModulePath, SourceOrError), 0)
	end

	local Chunk, CompileError = loadstring(SourceOrError, "@" .. URL)

	if not Chunk then
		Loading[ModulePath] = nil
		error(("Could not compile %s: %s"):format(ModulePath, CompileError), 0)
	end

	local Executed, ModuleOrError = pcall(Chunk)

	if not Executed then
		Loading[ModulePath] = nil
		error(("Could not initialize %s: %s"):format(ModulePath, ModuleOrError), 0)
	end

	if ModuleOrError == nil then
		Loading[ModulePath] = nil
		error(("Remote module %s did not return a value."):format(ModulePath), 0)
	end

	ModuleCache[ModulePath] = ModuleOrError
	Loading[ModulePath] = nil

	return ModuleOrError
end

local Environment = type(getgenv) == "function" and getgenv() or _G
local Previous = Environment.__NEXA_WOLF_RUNTIME

if type(Previous) == "table" and type(Previous.Destroy) == "function" then
	pcall(function()
		Previous:Destroy()
	end)
end

local App = Import("App")
Environment.__NEXA_WOLF_RUNTIME = App.start(Import)
