local BASE_URL = "https://raw.githubusercontent.com/tsx-awtns/nexa-autoaim/main/src/StarterPlayerScripts/NexaESP/"

if type(loadstring) ~= "function" then
	error("This loader requires loadstring.", 0)
end

if type(game.HttpGet) ~= "function" then
	error("This loader requires game:HttpGet.", 0)
end

local ModuleCache = {}
local Loading = {}
local Environment = type(getgenv) == "function" and getgenv() or _G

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

local PNG_SIGNATURE = "\137PNG\r\n\26\n"
local GIF87A_SIGNATURE = "GIF87a"
local GIF89A_SIGNATURE = "GIF89a"
local AssetCache = Environment.__NEXA_WOLF_ASSET_CACHE

if type(AssetCache) ~= "table" then
	AssetCache = {}
	Environment.__NEXA_WOLF_ASSET_CACHE = AssetCache
end

local function IsValidAssetBytes(Definition, Bytes)
	if type(Bytes) ~= "string" then
		return false
	end

	if Definition.Format == "gif" then
		local Header = Bytes:sub(1, #GIF87A_SIGNATURE)
		return Header == GIF87A_SIGNATURE or Header == GIF89A_SIGNATURE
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
	LoadingScreenWolf = {
		-- The CDN link is the preferred source for the loading artwork.  It is
		-- intentionally paired with the repository copy below: Discord attachment
		-- links can expire, while the shipped GIF remains a reliable fallback.
		RemoteUrl = "https://cdn.discordapp.com/attachments/1279720190590062606/1536030697045622905/GIF_20260809_171708_621.gif?ex=6a79eb90&is=6a789a10&hm=ba514ef777f026eaf399ad3aa52b89ada9ed6d4d8ba978cabb98e46275183f9d",
		RemotePath = "UI/Images/Gifs/LoadingScreen-wolf.gif",
		CacheFile = "nexa_wolf_loading_r3.gif",
		Format = "gif",
	},
}

-- A new source must not be hidden by an executor-session cache from an earlier
-- run. Disk cache is also revisioned above, so the Discord source is attempted
-- once before the durable GitHub fallback is used.
local LOADING_GIF_CACHE_VERSION = "discord-r3"
if AssetCache.__NEXA_WOLF_LOADING_GIF_VERSION ~= LOADING_GIF_CACHE_VERSION then
	AssetCache.LoadingScreenWolf = nil
	AssetCache.__NEXA_WOLF_LOADING_GIF_VERSION = LOADING_GIF_CACHE_VERSION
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
			return game:HttpGet(Url)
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

	local AssetUri = UseCache()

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
Environment.__NEXA_WOLF_RUNTIME = App.start(Import, LoadAsset)
