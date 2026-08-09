local BASE_URL = "https://raw.githubusercontent.com/tsx-awtns/nexa-autoaim/main/src/StarterPlayerScripts/NexaESP/"

if type(loadstring) ~= "function" then
	error("This loader requires loadstring.", 0)
end

if type(game.HttpGet) ~= "function" then
	error("This loader requires game:HttpGet.", 0)
end

local Environment = type(getgenv) == "function" and getgenv() or _G

-- GitHub's raw endpoint and some executors keep aggressively cached responses.
-- A new token is generated for every bootstrap execution, so modules and assets
-- requested by this runtime always use a fresh URL without changing their paths.
local FetchSerial = (tonumber(Environment.__NEXA_WOLF_FETCH_SERIAL) or 0) + 1
Environment.__NEXA_WOLF_FETCH_SERIAL = FetchSerial

local RunNonce = table.concat({
	tostring(os.time()),
	tostring(math.floor(os.clock() * 1000000)),
	tostring(FetchSerial),
}, "-")

local function WithCacheBuster(Url)
	if type(Url) ~= "string" or Url == "" then
		return Url
	end

	local FragmentStart = Url:find("#", 1, true)
	local Base = FragmentStart and Url:sub(1, FragmentStart - 1) or Url
	local Fragment = FragmentStart and Url:sub(FragmentStart) or ""
	local Separator = Base:find("?", 1, true) and "&" or "?"

	return Base .. Separator .. "nexa_fresh=" .. RunNonce .. Fragment
end

local function FetchFresh(Url)
	-- Only Nexa's own raw-GitHub URLs are altered. Optional third-party URLs
	-- can carry signed query strings, so keeping those intact preserves them.
	if Url:sub(1, #BASE_URL) == BASE_URL then
		return game:HttpGet(WithCacheBuster(Url))
	end

	return game:HttpGet(Url)
end

-- The initial loadstring call may itself have received an old cached
-- init.client.lua. Refresh the bootstrap once, then let that fresh chunk run.
-- If networking or compilation fails, execution deliberately falls through to
-- this already-loaded copy instead of preventing the UI from starting.
local SelfRefreshKey = "__NEXA_WOLF_INIT_SELF_REFRESHING"

if Environment[SelfRefreshKey] ~= true then
	Environment[SelfRefreshKey] = true

	local RefreshUrl = BASE_URL .. "init.client.lua"
	local Refreshed, FreshSourceOrError = pcall(FetchFresh, RefreshUrl)

	if Refreshed and type(FreshSourceOrError) == "string" and #FreshSourceOrError > 0 then
		local FreshChunk = loadstring(FreshSourceOrError, "@" .. WithCacheBuster(RefreshUrl))

		if FreshChunk then
			local Executed, ResultOrError = pcall(FreshChunk)
			Environment[SelfRefreshKey] = nil

			if Executed then
				return ResultOrError
			end
		end
	end

	Environment[SelfRefreshKey] = nil
end

local ModuleCache = {}
local Loading = {}

-- Set __NEXA_WOLF_FORCE_FRESH to false only when deliberately debugging an
-- offline cache. Normal executions never reuse getgenv or local Nexa assets.
local ForceFresh = Environment.__NEXA_WOLF_FORCE_FRESH ~= false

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
		return FetchFresh(URL)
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

local PNG_SIGNATURE = "\137PNG\r\n\26\n"
local function IsValidAssetBytes(Definition, Bytes)
	if type(Bytes) ~= "string" then
		return false
	end

	if Definition.Format == "png" then
		return Bytes:sub(1, #PNG_SIGNATURE) == PNG_SIGNATURE
	end

	return false
end

-- Raw GitHub files are not valid ImageLabel content IDs. Executors that expose
-- writefile + getcustomasset can turn the shipped image files into local assets; every
-- other environment simply keeps the bright built-in background fallback.
local AssetDefinitions = {
	WolfBackground = {
		RemotePath = "UI/Images/backgound-wolf.png",
		CacheFile = "nexa_wolf_background_r1.png",
		Format = "png",
	},
	WolfBarIcon = {
		RemotePath = "UI/Images/bar-icon-wolf.png",
		CacheFile = "nexa_wolf_bar_icon_r1.png",
		Format = "png",
	},
	LoadingScreenWolfAtlas = {
		-- Roblox ImageLabels do not reliably decode animated GIF files.  This
		-- sprite atlas contains 31 frames (320x170, 6 columns) from the supplied
		-- animation and is advanced by the UI itself.
		RemotePath = "UI/Images/Gifs/LoadingScreen-wolf-atlas.png",
		CacheFile = "nexa_wolf_loading_atlas_r1.png",
		Format = "png",
	},
}

-- These are the only files this loader ever clears. It intentionally does not
-- enumerate, glob, or remove files outside the known Nexa cache entries.
local function ClearKnownAssetCacheFiles()
	if not ForceFresh or type(delfile) ~= "function" or type(isfile) ~= "function" then
		return
	end

	for _, Definition in pairs(AssetDefinitions) do
		local CacheFile = Definition.CacheFile

		if type(CacheFile) == "string" and CacheFile ~= "" then
			local ExistsOk, Exists = pcall(isfile, CacheFile)

			if ExistsOk and Exists then
				pcall(delfile, CacheFile)
			end
		end
	end
end

local AssetCache

if ForceFresh then
	-- Do not retain getgenv asset URIs: they can point to an older local file.
	AssetCache = {}
	Environment.__NEXA_WOLF_ASSET_CACHE = AssetCache
	ClearKnownAssetCacheFiles()
else
	AssetCache = Environment.__NEXA_WOLF_ASSET_CACHE

	if type(AssetCache) ~= "table" then
		AssetCache = {}
		Environment.__NEXA_WOLF_ASSET_CACHE = AssetCache
	end
end

local function LoadAsset(Key)
	local Definition = AssetDefinitions[Key]

	if not Definition then
		return nil
	end

	if type(AssetCache[Key]) == "string" then
		return AssetCache[Key]
	end

	local CustomAsset = type(getcustomasset) == "function" and getcustomasset
		or (type(getsynasset) == "function" and getsynasset or nil)

	if type(CustomAsset) ~= "function" then
		return nil
	end

	local CacheFile = Definition.CacheFile

	local function UseCache()
		if ForceFresh then
			return nil
		end

		if type(isfile) == "function" then
			local ExistsOk, Exists = pcall(isfile, CacheFile)

			if not ExistsOk or not Exists then
				return nil
			end

			if type(readfile) == "function" then
				local ReadOk, Bytes = pcall(readfile, CacheFile)

				if not ReadOk or not IsValidAssetBytes(Definition, Bytes) then
					return nil
				end
			end
		end

		local AssetOk, AssetUri = pcall(CustomAsset, CacheFile)
		return AssetOk and type(AssetUri) == "string" and AssetUri or nil
	end

	local CachedAsset = UseCache()

	if CachedAsset then
		AssetCache[Key] = CachedAsset
		return CachedAsset
	end

	if type(writefile) ~= "function" then
		return nil
	end

	local Sources = {}

	if type(Definition.RemoteUrl) == "string" and Definition.RemoteUrl ~= "" then
		table.insert(Sources, Definition.RemoteUrl)
	end

	if type(Definition.RemotePath) == "string" and Definition.RemotePath ~= "" then
		table.insert(Sources, BASE_URL .. Definition.RemotePath)
	end

	local Bytes

	for _, Url in ipairs(Sources) do
		local Downloaded, Candidate = pcall(function()
			return FetchFresh(Url)
		end)

		if Downloaded and IsValidAssetBytes(Definition, Candidate) then
			Bytes = Candidate
			break
		end
	end

	if not Bytes then
		return nil
	end

	local Written = pcall(writefile, CacheFile, Bytes)

	if not Written then
		return nil
	end

	-- ForceFresh intentionally bypasses UseCache above. The bytes were just
	-- validated and written, so resolve this exact known file directly instead.
	local AssetOk, AssetUri = pcall(CustomAsset, CacheFile)
	AssetUri = AssetOk and type(AssetUri) == "string" and AssetUri or nil

	if AssetUri then
		AssetCache[Key] = AssetUri
	end

	return AssetUri
end

local Previous = Environment.__NEXA_WOLF_RUNTIME

if type(Previous) == "table" and type(Previous.Destroy) == "function" then
	pcall(function()
		Previous:Destroy()
	end)
end

local App = Import("App")

-- Own-game integrations are optional.  For example, a game's local weapon
-- controller can expose AimAssist.TryFire / CanUsePenetration here while the
-- default remains the equipped Tool:Activate() path.
local StartOptions = Environment.__NEXA_WOLF_OPTIONS
Environment.__NEXA_WOLF_RUNTIME = App.start(Import, LoadAsset, StartOptions)
