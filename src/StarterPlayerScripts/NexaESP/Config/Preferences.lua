-- Lightweight preference storage for both normal Roblox clients and executors.
-- It deliberately uses a small line-based file format instead of JSON so it can
-- work without HttpService and still degrade gracefully when file APIs are absent.

local Preferences = {}
Preferences.__index = Preferences

Preferences.DEFAULT_LANGUAGE = "en"
Preferences.DEFAULT_FILE_NAME = "nexa-wolf.preferences"

local GLOBAL_STORE_KEY = "__NEXA_WOLF_PREFERENCES"
local FILE_HEADER = "NEXA_PREFERENCES_V1"

local DEFAULTS = {
	Language = Preferences.DEFAULT_LANGUAGE,
	HasLaunched = false,
}

local function copyTable(Source)
	local Result = {}
	if type(Source) ~= "table" then
		return Result
	end

	for Key, Value in pairs(Source) do
		Result[Key] = Value
	end

	return Result
end

local function isFiniteNumber(Value)
	return type(Value) == "number" and Value == Value and Value ~= math.huge and Value ~= -math.huge
end

local function isPersistable(Value)
	local ValueType = type(Value)
	return ValueType == "string" or ValueType == "boolean" or isFiniteNumber(Value)
end

local function getEnvironment()
	if type(getgenv) == "function" then
		local Success, Environment = pcall(getgenv)
		if Success and type(Environment) == "table" then
			return Environment
		end
	end

	return _G
end

local function getGlobalFunction(Name)
	local Environment = getEnvironment()
	local Candidate = Environment and Environment[Name]
	if type(Candidate) == "function" then
		return Candidate
	end

	Candidate = _G and _G[Name]
	if type(Candidate) == "function" then
		return Candidate
	end

	return nil
end

local function getMemoryStore()
	local Environment = getEnvironment()
	if type(Environment) ~= "table" then
		return {}, false
	end

	local Store = Environment[GLOBAL_STORE_KEY]
	if type(Store) ~= "table" then
		Store = {}
		Environment[GLOBAL_STORE_KEY] = Store
	end

	if type(Store.Values) ~= "table" then
		Store.Values = {}
	end

	return Store, true
end

local function normalizeLanguageCode(Value)
	if type(Value) ~= "string" then
		return nil
	end

	local Code = string.lower(Value):gsub("_", "-"):gsub("%s+", "")
	local Primary = Code:match("^([a-z][a-z])")
	return Primary
end

local function escapeString(Value)
	return Value
		:gsub("%%", "%%25")
		:gsub("\r", "%%0D")
		:gsub("\n", "%%0A")
end

local function unescapeString(Value)
	return Value:gsub("%%(%x%x)", function(Hex)
		local Number = tonumber(Hex, 16)
		return Number and string.char(Number) or ""
	end)
end

local function encodeValue(Value)
	if type(Value) == "string" then
		return "s:" .. escapeString(Value)
	end

	if type(Value) == "boolean" then
		return Value and "b:1" or "b:0"
	end

	if isFiniteNumber(Value) then
		return "n:" .. tostring(Value)
	end

	return nil
end

local function decodeValue(Value)
	if type(Value) ~= "string" or #Value < 3 then
		return nil
	end

	local ValueType = Value:sub(1, 2)
	local Payload = Value:sub(3)
	if ValueType == "s:" then
		return unescapeString(Payload)
	end
	if ValueType == "b:" then
		if Payload == "1" then
			return true
		end
		if Payload == "0" then
			return false
		end
		return nil
	end
	if ValueType == "n:" then
		local Number = tonumber(Payload)
		return isFiniteNumber(Number) and Number or nil
	end

	return nil
end

local function decodeFile(Contents)
	if type(Contents) ~= "string" or #Contents > 65536 then
		return nil, "Preference file is empty or too large."
	end

	local Header, Body = Contents:match("^([^\r\n]+)[\r\n]+(.*)$")
	if Header ~= FILE_HEADER then
		return nil, "Preference file has an unknown format."
	end

	local Values = {}
	local Entries = 0
	for Line in Body:gmatch("[^\r\n]+") do
		Entries = Entries + 1
		if Entries > 128 then
			return nil, "Preference file contains too many entries."
		end

		local Key, RawValue = Line:match("^([A-Za-z_][A-Za-z0-9_]*)=(.+)$")
		if Key and RawValue then
			local Value = decodeValue(RawValue)
			if Value ~= nil then
				Values[Key] = Value
			end
		end
	end

	return Values
end

local function encodeFile(Values)
	local Keys = {}
	for Key, Value in pairs(Values) do
		if type(Key) == "string" and Key:match("^[A-Za-z_][A-Za-z0-9_]*$") and isPersistable(Value) then
			table.insert(Keys, Key)
		end
	end
	table.sort(Keys)

	local Lines = { FILE_HEADER }
	for _, Key in ipairs(Keys) do
		local Encoded = encodeValue(Values[Key])
		if Encoded then
			table.insert(Lines, Key .. "=" .. Encoded)
		end
	end

	return table.concat(Lines, "\n")
end

local function mergePersistable(Destination, Source)
	if type(Source) ~= "table" then
		return false
	end

	local Changed = false
	for Key, Value in pairs(Source) do
		if type(Key) == "string" and isPersistable(Value) then
			Destination[Key] = Value
			Changed = true
		end
	end

	return Changed
end

function Preferences.new(Options)
	Options = type(Options) == "table" and Options or {}

	local Defaults = copyTable(DEFAULTS)
	mergePersistable(Defaults, Options.defaults or Options.Defaults)

	local Self = setmetatable({
		_defaults = Defaults,
		_values = copyTable(Defaults),
		_fileName = type(Options.fileName) == "string" and Options.fileName
			or type(Options.FileName) == "string" and Options.FileName
			or Preferences.DEFAULT_FILE_NAME,
		_autoSave = Options.autoSave ~= false and Options.AutoSave ~= false,
		_listeners = {},
		_listenerId = 0,
		_lastError = nil,
	}, Preferences)

	local Store, HasMemoryStore = getMemoryStore()
	Self._store = Store
	Self._hasMemoryStore = HasMemoryStore

	local HadMemoryValues = type(Store.Values) == "table" and next(Store.Values) ~= nil
	if HadMemoryValues then
		mergePersistable(Self._values, Store.Values)
	else
		local ReadFile = getGlobalFunction("readfile")
		if type(ReadFile) == "function" then
			local IsFile = getGlobalFunction("isfile")
			local ShouldRead = true
			if type(IsFile) == "function" then
				local ExistsSuccess, Exists = pcall(IsFile, Self._fileName)
				ShouldRead = ExistsSuccess and Exists == true
			end

			if ShouldRead then
				local ReadSuccess, Contents = pcall(ReadFile, Self._fileName)
				if ReadSuccess then
					local PersistedValues, ErrorMessage = decodeFile(Contents)
					if PersistedValues then
						mergePersistable(Self._values, PersistedValues)
					else
						Self._lastError = ErrorMessage
					end
				end
			end
		end
	end

	local StoredLanguage = normalizeLanguageCode(Self._values.Language)
	Self._values.Language = StoredLanguage or Preferences.DEFAULT_LANGUAGE

	Self._firstLaunch = Self._values.HasLaunched ~= true
	Self._values.HasLaunched = true
	Self:_writeMemory()

	if Self._firstLaunch and Self._autoSave then
		Self:Save()
	end

	return Self
end

function Preferences:_writeMemory()
	if not self._hasMemoryStore or type(self._store) ~= "table" then
		return
	end

	self._store.Values = copyTable(self._values)
	self._store.FileName = self._fileName
	self._store.Version = 1
end

function Preferences:_notify(Key, Value, PreviousValue)
	for _, Listener in pairs(self._listeners) do
		pcall(Listener, Key, Value, PreviousValue)
	end
end

function Preferences:Get(Key, Fallback)
	if type(Key) ~= "string" then
		return Fallback
	end

	local Value = self._values[Key]
	if Value == nil then
		return Fallback
	end

	return Value
end

function Preferences:Set(Key, Value, SaveImmediately)
	if type(Key) ~= "string" or not Key:match("^[A-Za-z_][A-Za-z0-9_]*$") then
		return false, "Preference keys must use letters, numbers, and underscores."
	end
	if not isPersistable(Value) then
		return false, "Preferences only support strings, booleans, and finite numbers."
	end

	local PreviousValue = self._values[Key]
	if PreviousValue == Value then
		return true
	end

	self._values[Key] = Value
	self:_writeMemory()
	self:_notify(Key, Value, PreviousValue)

	if SaveImmediately ~= false and self._autoSave then
		self:Save()
	end

	return true
end

function Preferences:GetLanguage()
	return normalizeLanguageCode(self._values.Language) or Preferences.DEFAULT_LANGUAGE
end

function Preferences:SetLanguage(LanguageCode, SaveImmediately)
	local Normalized = normalizeLanguageCode(LanguageCode)
	if not Normalized then
		return false, "Language must be an ISO two-letter code."
	end

	return self:Set("Language", Normalized, SaveImmediately)
end

function Preferences:IsFirstLaunch()
	return self._firstLaunch == true
end

function Preferences:Snapshot()
	return copyTable(self._values)
end

function Preferences:GetLastError()
	return self._lastError
end

function Preferences:Save()
	local WriteFile = getGlobalFunction("writefile")
	if type(WriteFile) ~= "function" then
		-- In an ordinary Roblox client this is expected. The in-memory store is
		-- still active for this session, so this is not treated as a fatal error.
		return false, "writefile is unavailable; preferences remain in memory."
	end

	local Contents = encodeFile(self._values)
	local Success, ErrorMessage = pcall(WriteFile, self._fileName, Contents)
	if not Success then
		self._lastError = tostring(ErrorMessage)
		return false, self._lastError
	end

	self._lastError = nil
	return true
end

function Preferences:OnChanged(Callback)
	if type(Callback) ~= "function" then
		return nil, "Preference listener must be a function."
	end

	self._listenerId = self._listenerId + 1
	local Id = self._listenerId
	self._listeners[Id] = Callback
	local Owner = self

	local Connection = {}
	function Connection:Disconnect()
		if self._disconnected then
			return
		end
		self._disconnected = true
		Owner._listeners[Id] = nil
	end

	-- Keep the implementation independent from Roblox's RBXScriptConnection.
	-- The closure owns the real listener id and is safe to call repeatedly.
	function Connection:Destroy()
		self:Disconnect()
	end

	return Connection
end

function Preferences:Destroy()
	self._listeners = {}
end

-- Lowercase aliases are convenient for UI modules.  PascalCase remains the
-- primary API to match Roblox conventions.
Preferences.create = Preferences.new
Preferences.get = Preferences.Get
Preferences.set = Preferences.Set
Preferences.getLanguage = Preferences.GetLanguage
Preferences.setLanguage = Preferences.SetLanguage
Preferences.isFirstLaunch = Preferences.IsFirstLaunch
Preferences.snapshot = Preferences.Snapshot
Preferences.getLastError = Preferences.GetLastError
Preferences.save = Preferences.Save
Preferences.onChanged = Preferences.OnChanged

return Preferences
