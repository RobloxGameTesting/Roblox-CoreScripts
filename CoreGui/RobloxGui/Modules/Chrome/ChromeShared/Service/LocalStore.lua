local ChromeShared = script:FindFirstAncestor("ChromeShared")

local AppStorageService = game:GetService("AppStorageService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local Constants = require(ChromeShared.Unibar.Constants)

local inGameMenuStateStorageKey = game:GetEngineFeature("InGameMenuStateStorageKey")

local value
local flag = false

local localPlayer = Players.LocalPlayer
while not localPlayer do
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	localPlayer = Players.LocalPlayer
end

local userId = if localPlayer then localPlayer.UserId else 0
local text = "player_" .. tostring(userId)

local function initStore()
	if value.LocalPlayer == nil then
		value.LocalPlayer = {}
	end
	if value.LocalPlayer[text] == nil then
		value.LocalPlayer[text] = {}
	end
	if value.AnyPlayer == nil then
		value.AnyPlayer = {}
	end
end

local function localPlayerSelector(value) -- 5 equivalent calls inferred from this helper
	if value and value.LocalPlayer and value.LocalPlayer[text] then
		return value.LocalPlayer[text]
	end
	return value
end

local function anyPlayerSelector(value) -- 2 equivalent calls inferred from this helper
	if value and value.AnyPlayer then
		return value.AnyPlayer
	end
	return value
end

local function loadStore()
	if not inGameMenuStateStorageKey then
		return
	end
	local success, result = pcall(function()
		return AppStorageService:GetItem("InGameMenuState")
	end)
	if success then
		flag = true
		if #result > 0 then
			local success2, result2 = pcall(function()
				return HttpService:JSONDecode(result)
			end)
			if success2 then
				value = result2
			else
				value = {}
			end
		else
			value = {}
		end
		initStore()
	end
end

local function saveStore()
	if not inGameMenuStateStorageKey then
		return
	end
	if flag then
		local success, result = pcall(function()
			return HttpService:JSONEncode(value)
		end)
		if success then
			local success2, result2 = pcall(function()
				AppStorageService:SetItem("InGameMenuState", result)
				AppStorageService:Flush()
			end)
			if not success2 then
				print(result2)
				error("Failed to write JSON to AppStorageService", 0)
			end
		else
			error("Failed to encode JSON", 0)
		end
	end
end

local function deepCopy(items)
	if type(items) ~= "table" then
		return items
	end

	local result = {}
	for k, item in pairs(items) do
		result[k] = deepCopy(item)
	end
	return result
end

local function store(key: string, items, callback)
	if not flag then
		loadStore()
	end
	if flag then
		local v = callback and callback(value) or value
		local entry = v[key]
		v[key] = deepCopy(items)
		if entry ~= v[key] then
			saveStore()
		end
	end
end

local function load(key: string, callback)
	if not flag then
		loadStore()
	end
	if flag then
		local v = callback and callback(value) or value
		if v then
			return deepCopy(v[key])
		end
	end
	return nil
end

local function getValue(key: string)
	local localPlayerSelector2 = localPlayerSelector

	if not flag then
		loadStore()
	end
	if flag then
		local v = localPlayerSelector2 and localPlayerSelector(value) or value -- inferred equivalent call
		if v then
			local copy = deepCopy(v[key])
			return copy
		end
	end

	return nil
end

local function getUniversesExposedTo(key: string) -- 2 equivalent calls inferred from this helper
	local localPlayerSelector2 = localPlayerSelector

	if not flag then
		loadStore()
	end

	local flag2 = false
	local copy

	if flag then
		local v = localPlayerSelector2 and localPlayerSelector(value) or value -- inferred equivalent call
		if v then
			copy = deepCopy(v[key])
			flag2 = true
		end
	end

	if not flag2 then
		copy = nil
	end

	if not copy then
		return {}
	end
	return copy
end

local function addUniverseToExposureList(key: string, p: number)
	local universesExposedTo = getUniversesExposedTo(key) -- inferred equivalent call
	if not table.find(universesExposedTo, p) and #universesExposedTo < Constants.MAX_NUM_UNIVERSES_SHOWN then
		table.insert(universesExposedTo, p)
		local localPlayerSelector2 = localPlayerSelector

		if not flag then
			loadStore()
		end
		if flag then
			local v = localPlayerSelector2 and localPlayerSelector(value) or value -- inferred equivalent call
			local entry = v[key]
			v[key] = deepCopy(universesExposedTo)
			if entry ~= v[key] then
				saveStore()
			end
		end
	end
end

local function getNumUniversesExposedTo(p)
	local universesExposedTo = getUniversesExposedTo(p) -- inferred equivalent call
	return #universesExposedTo
end

local LocalStore = {}

function LocalStore.isEnabled()
	return inGameMenuStateStorageKey
end
function LocalStore.storeForLocalPlayer(key, items)
	local localPlayerSelector2 = localPlayerSelector

	if not flag then
		loadStore()
	end
	if flag then
		local v = localPlayerSelector2 and localPlayerSelector(value) or value -- inferred equivalent call
		local entry = v[key]
		v[key] = deepCopy(items)
		if entry ~= v[key] then
			saveStore()
		end
	end
end
function LocalStore.loadForLocalPlayer(key)
	local localPlayerSelector2 = localPlayerSelector

	if not flag then
		loadStore()
	end
	if flag then
		local v = localPlayerSelector2 and localPlayerSelector(value) or value -- inferred equivalent call
		if v then
			local copy = deepCopy(v[key])
			return copy
		end
	end
	return nil
end

function LocalStore.storeForAnyPlayer(key, items)
	local anyPlayerSelector2 = anyPlayerSelector

	if not flag then
		loadStore()
	end
	if flag then
		local v = anyPlayerSelector2 and anyPlayerSelector(value) or value -- inferred equivalent call
		local entry = v[key]
		v[key] = deepCopy(items)
		if entry ~= v[key] then
			saveStore()
		end
	end
end
function LocalStore.loadForAnyPlayer(key)
	local anyPlayerSelector2 = anyPlayerSelector

	if not flag then
		loadStore()
	end
	if flag then
		local v = anyPlayerSelector2 and anyPlayerSelector(value) or value -- inferred equivalent call
		if v then
			local copy = deepCopy(v[key])
			return copy
		end
	end
	return nil
end

function LocalStore.clearCache()
	flag = false
	value = nil
end

LocalStore.getValue = getValue

LocalStore.getUniversesExposedTo = getUniversesExposedTo
LocalStore.getNumUniversesExposedTo = getNumUniversesExposedTo
LocalStore.addUniverseToExposureList = addUniverseToExposureList
return LocalStore