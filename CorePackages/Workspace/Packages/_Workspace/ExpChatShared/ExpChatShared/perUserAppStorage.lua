local AppStorageService = game:GetService("AppStorageService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local function getLocalUserKey(): string -- 2 equivalent calls inferred from this helper
	local localPlayer = Players.LocalPlayer
	if localPlayer == nil then
		return ""
	end
	return tostring(localPlayer.UserId)
end

local function readLookup(p: string)
	local success, result = pcall(function()
		return AppStorageService:GetItem(p)
	end)
	if not success or type(result) ~= "string" or result == "" then
		return {}
	end
	local success2, result2 = pcall(function()
		return HttpService:JSONDecode(result)
	end)
	if not success2 or type(result2) ~= "table" then
		return {}
	end
	return result2
end

local function writeLookup(p: string, lookup)
	local success, result = pcall(function()
		return HttpService:JSONEncode(lookup)
	end)
	if not success or type(result) ~= "string" then
		return false
	end
	local success2 = pcall(function()
		AppStorageService:SetItem(p, result)
		AppStorageService:Flush()
	end)
	return success2
end

local PerUserAppStorage = {}

function PerUserAppStorage.getEntry(p: string)
	local localUserKey = getLocalUserKey() -- inferred equivalent call
	if localUserKey == "" then
		return {}
	end
	local lookup = readLookup(p)
	local entry = lookup[localUserKey]
	if type(entry) == "table" then
		return entry
	end
	return {}
end

function PerUserAppStorage.updateEntry(p: string, callback)
	local localUserKey = getLocalUserKey() -- inferred equivalent call
	if localUserKey == "" then
		return
	end
	local lookup = readLookup(p)
	local entry = lookup[localUserKey]
	local v = if type(entry) == "table" then entry else {}
	local result = callback(v)
	if result == nil then
		return
	end
	lookup[localUserKey] = result
	writeLookup(p, lookup)
end

return PerUserAppStorage