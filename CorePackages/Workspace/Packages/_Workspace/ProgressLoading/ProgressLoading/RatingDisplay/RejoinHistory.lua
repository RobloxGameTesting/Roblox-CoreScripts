local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local ExperienceGuidelines = require(parent.DataHydration.ExperienceGuidelines)
local RatingDisplayControllerTypes = require(script.Parent.RatingDisplayControllerTypes)

local FIntIarcRejoinWindowDays = require(ProgressLoading.Flags.FIntIarcRejoinWindowDays)
local FIntIarcRejoinMaxGamesPerUser = require(ProgressLoading.Flags.FIntIarcRejoinMaxGamesPerUser)
local FIntIarcRejoinMaxUsersPerDevice = require(ProgressLoading.Flags.FIntIarcRejoinMaxUsersPerDevice)

local function hasStorageKey() -- 2 equivalent calls inferred from this helper
	return require(ProgressLoading.Flags.EngineFeatureIarcRejoinHistoryStorageKey)
end

local function emptyHistory() -- 2 equivalent calls inferred from this helper
	return { v = 1, users = {} }
end

local function readHistory()
	local success, result = pcall(function()
		local HttpService = game:GetService("HttpService")
		local iarcRejoinHistory = game:GetService("AppStorageService"):GetItem("IarcRejoinHistory")
		if iarcRejoinHistory == nil or iarcRejoinHistory == "" then
			return emptyHistory() -- inferred equivalent call
		end
		return HttpService:JSONDecode(iarcRejoinHistory)
	end)
	if not success or type(result) ~= "table" or result.v ~= 1 or type(result.users) ~= "table" then
		return nil, false
	end

	for k, user in result.users do
		if type(user) ~= "table" then
			result.users[k] = nil
		else
			for k2, v in user do
				if type(v) ~= "table" then
					user[k2] = nil
				end
			end
		end
	end
	return result, true
end

local function writeHistory(history) -- 1 equivalent call inferred from this helper
	local success = pcall(function()
		local HttpService = game:GetService("HttpService")
		local AppStorageService = game:GetService("AppStorageService")
		AppStorageService:SetItem("IarcRejoinHistory", HttpService:JSONEncode(history))
		AppStorageService:Flush()
	end)
	return success
end

local function removeOldest(items, p: number, callback)
	local list = {}
	for key, item in items do
		table.insert(list, { key = key, t = callback(item) })
	end
	if p >= #list then
		return
	end
	table.sort(list, function(a, b)
		return a.t < b.t
	end)
	for i = 1, #list - p do
		items[list[i].key] = nil
	end
end

local function entryTime(item) -- 1 equivalent call inferred from this helper
	return if type(item.t) == "number" then item.t else 0
end

local function latestTime(items)
	local maxValue = 0
	for _, item in items do
		maxValue = math.max(maxValue, entryTime(item)) -- inferred equivalent call
	end
	return maxValue
end

local function evictOldest(history, text: string) -- 1 equivalent call inferred from this helper
	removeOldest(history.users[text], math.max(1, FIntIarcRejoinMaxGamesPerUser), entryTime)
	removeOldest(history.users, math.max(1, FIntIarcRejoinMaxUsersPerDevice), latestTime)
end

local set = {
	universeId = true,
	widthPx = true,
	heightPx = true,
	aspectRatio = true,
	contentSource = true,
}

local serialize

local function serializeList(items): string
	local list = {}
	for _, item in items do
		table.insert(list, serialize(item))
	end
	table.sort(list)
	return "[" .. table.concat(list, ",") .. "]"
end

local function serializeMap(items): string
	local texts = {}
	for k, item in items do
		local text = tostring(k)
		if not set[text] then
			table.insert(texts, `{#text}:{text}={serialize(item)}`)
		end
	end
	table.sort(texts)
	return "{" .. table.concat(texts, ",") .. "}"
end

function serialize(list)
	if type(list) ~= "table" then
		local text = tostring(list)
		return `{type(list)}{#text}:{text}`
	end

	return if #list > 0 then serializeList(list) else serializeMap(list)
end

local function fingerprint(list): string
	local EncodingService = game:GetService("EncodingService")
	local stringHash = EncodingService:ComputeStringHash(serialize(list), Enum.HashAlgorithm.Sha256)
	return string.format(string.rep("%02x", 8), string.byte(stringHash, 1, 8))
end

local function evaluate(p: number, p2: number, r: string, p3: number, flag: boolean?)
	if p <= 0 then
		return { skip = false, reason = "NoUser" }
	elseif not hasStorageKey() then -- inferred equivalent call
		return { skip = false, reason = "NoStorageKey" }
	end
	local history, v = readHistory()
	if not v or history == nil then
		return { skip = false, reason = "StorageError" }
	end
	local user = history.users[tostring(p)]
	local v2 = user and user[tostring(p2)]
	if type(v2) ~= "table" then
		return { skip = false, reason = "NoEntry" }
	end

	local t = v2.t
	local daysSinceRecorded = if type(t) == "number" then math.floor((p3 - t) / 86400) else nil

	local ratingChanged = v2.r ~= r
	local function show(reason) -- 5 equivalent calls inferred from this helper
		return { skip = false, reason = reason, daysSinceRecorded = daysSinceRecorded, ratingChanged = ratingChanged }
	end

	if ratingChanged and not flag then
		return show("FingerprintChanged") -- inferred equivalent call
	elseif FIntIarcRejoinWindowDays == 0 then
		return show("WindowDisabled") -- inferred equivalent call
	elseif FIntIarcRejoinWindowDays > 0 then
		if type(t) ~= "number" then
			return show("Expired") -- inferred equivalent call
		elseif t > p3 then
			return show("ClockSkew") -- inferred equivalent call
		elseif p3 - t > FIntIarcRejoinWindowDays * 86400 then
			return show("Expired") -- inferred equivalent call
		end
	end
	return { skip = true, reason = "Skipped", daysSinceRecorded = daysSinceRecorded, ratingChanged = ratingChanged }
end

local function record(p: number, value: number, r: string, t: number)
	if p <= 0 or not hasStorageKey() then -- inferred equivalent call
		return false
	end

	local history = readHistory() or emptyHistory() -- inferred equivalent call
	local text = tostring(p)
	local user = history.users[text] or {}
	history.users[text] = user
	user[tostring(value)] = { r = r, t = t }
	evictOldest(history, text) -- inferred equivalent call
	return writeHistory(history) -- inferred equivalent call
end

return {
	STORAGE_KEY = "IarcRejoinHistory",
	fingerprint = fingerprint,
	evaluate = evaluate,
	record = record,
}