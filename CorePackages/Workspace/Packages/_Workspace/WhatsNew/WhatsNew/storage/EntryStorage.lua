local WhatsNew = script:FindFirstAncestor("WhatsNew")
local parent = WhatsNew.Parent
local AppCommonLib = require(parent.AppCommonLib)
local Types = require(WhatsNew.Types)
local AppStorageService = game:GetService("AppStorageService")
local HttpService = game:GetService("HttpService")
local AppStorageJsonCacheUtils = AppCommonLib.Utils.AppStorageJsonCacheUtils

local appStorageJsonCacheUtils = AppStorageJsonCacheUtils.new(AppStorageService)

local function getOrCreateStoredEntry(entries, key: string) -- 1 equivalent call inferred from this helper
	local entry = entries[key]
	if type(entry) ~= "table" then
		entry = {}
		entries[key] = entry
	end
	return entry
end

local function emptyDeviceData() -- 3 equivalent calls inferred from this helper
	return { entries = {} }
end

local function normalizeDeviceData(p) -- 3 equivalent calls inferred from this helper
	if type(p.entries) ~= "table" then
		p.entries = {}
	end
	return p
end

local function deepClone(entries)
	local result = {}
	if type(entries) == "table" then
		for k, entry in entries do
			if type(entry) == "table" then
				result[k] = deepClone(entry)
			else
				result[k] = entry
			end
		end
	end
	return result
end

local function readDeviceData() -- 2 equivalent calls inferred from this helper
	local cachedJson = appStorageJsonCacheUtils:getCachedJsonForKey("WhatsNewEntries")
	if type(cachedJson) == "table" then
		return cachedJson
	end
	return nil
end

local function cloneStoredDeviceData(deviceData) -- 2 equivalent calls inferred from this helper
	local storedDeviceData = { entries = deepClone(deviceData.entries) }
	normalizeDeviceData(storedDeviceData) -- inferred equivalent call
	return storedDeviceData
end

local function writeDeviceData(value): boolean
	local success, result = pcall(function()
		return HttpService:JSONEncode(value)
	end)
	if not success or type(result) ~= "string" then
		warn(`WhatsNew EntryStorage: failed to encode storage: {result}`)
		return false
	end

	local success2, result2 = pcall(function()
		AppStorageService:SetItem("WhatsNewEntries", result)
		AppStorageService:Flush()
	end)
	if not success2 then
		warn(`WhatsNew EntryStorage: failed to persist storage: {result2}`)
		return false
	end

	appStorageJsonCacheUtils:getCachedJsonForKey("WhatsNewEntries", true)
	return true
end

local function getDeviceData() -- 1 equivalent call inferred from this helper
	local deviceData = readDeviceData() -- inferred equivalent call
	if deviceData == nil then
		return emptyDeviceData() -- inferred equivalent call
	end

	return cloneStoredDeviceData(deviceData) -- inferred equivalent call
end

local function updateDeviceData(callback)
	local deviceData = readDeviceData() -- inferred equivalent call
	local v = if deviceData then cloneStoredDeviceData(deviceData) else emptyDeviceData() -- inferred equivalent call
	normalizeDeviceData(v) -- inferred equivalent call
	local value = callback(v)
	if value == nil then
		return
	end
	normalizeDeviceData(value) -- inferred equivalent call

	writeDeviceData(value)
end

local function toSnapshot(entries)
	local snapshot = {}
	if type(entries) ~= "table" then
		return snapshot
	end

	for k, entry in entries do
		if type(entry) == "table" then
			snapshot[k] = {
				seen = entry.seen,
				optOutCount = 0,
				adopted = false,
			}
		end
	end

	return snapshot
end

local EntryStorage = {}
EntryStorage.STORAGE_KEY = "WhatsNewEntries"

function EntryStorage.clearJsonCacheForTests()
	appStorageJsonCacheUtils._jsonDecodeCache = {}
end
function EntryStorage.clearForTests()
	writeDeviceData(emptyDeviceData()) -- inferred equivalent call
	appStorageJsonCacheUtils._jsonDecodeCache = {}
end
function EntryStorage.getEntries()
	local deviceData = getDeviceData() -- inferred equivalent call
	return toSnapshot(deviceData.entries)
end

function EntryStorage.markSeen(p: string, seen: string)
	updateDeviceData(function(p2)
		local entries = p2.entries
		getOrCreateStoredEntry(entries, p).seen = seen -- inferred equivalent call
		return p2
	end)
end

return EntryStorage