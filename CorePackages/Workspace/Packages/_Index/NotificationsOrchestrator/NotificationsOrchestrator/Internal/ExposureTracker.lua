local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local NotificationsOrchestrator = script:FindFirstAncestor("NotificationsOrchestrator")
local parent = NotificationsOrchestrator.Parent

local SignalsUtils = require(parent.SignalsUtils)
local createSessionScopedSignal = SignalsUtils.createSessionScopedSignal
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore

local safeAppStorageService = require(parent.AvatarExperienceCommon).Lib.SafeAppStorageService

local FIntNotificationsOrchestratorExposureTrackerVersion = require(NotificationsOrchestrator.Flags.FIntNotificationsOrchestratorExposureTrackerVersion)
local Types = require(NotificationsOrchestrator.Types)

local sessionScopedSignal, fn = createSessionScopedSignal({})

local function currentUserId() -- 2 equivalent calls inferred from this helper
	local currentUserId2 = LocalUserIdStore.getCurrentUserId(false)
	if currentUserId2 ~= "" then
		return currentUserId2
	end
	local localPlayer = Players.LocalPlayer
	if localPlayer ~= nil and localPlayer.UserId > 0 then
		return tostring(localPlayer.UserId)
	end

	return "default_userid"
end

local function systemNow(): number
	return os.time()
end

local fn2 = systemNow

local function now() -- 2 equivalent calls inferred from this helper
	return fn2()
end

local function currentVersionKey(): string -- 2 equivalent calls inferred from this helper
	return tostring(FIntNotificationsOrchestratorExposureTrackerVersion)
end

local function emptyRecord() -- 1 equivalent call inferred from this helper
	return {
		count = 0,
		lastShownAt = 0,
		shownAt = {},
	}
end

local function decodeShownAt(shownAt)
	if typeof(shownAt) ~= "table" then
		return {}
	end
	local result = {}
	for _, item in shownAt do
		if typeof(item) == "number" then
			table.insert(result, item)
		end
	end
	return result
end

local function decodeRecord(count)
	if typeof(count) == "number" then
		return {
			count = count,
			lastShownAt = 0,
			shownAt = {},
		}
	end
	if typeof(count) ~= "table" then
		return nil
	end

	return {
		count = if typeof(count.count) == "number" then count.count else 0,
		lastShownAt = if typeof(count.lastShownAt) == "number" then count.lastShownAt else 0,
		shownAt = decodeShownAt(count.shownAt),
	}
end

local function decodeRecords(items)
	local records = {}
	for k, item in items do
		if typeof(k) == "string" then
			local record = decodeRecord(item)
			if record ~= nil then
				records[k] = record
			end
		end
	end
	return records
end

local function readTracker()
	local item = safeAppStorageService.getItem("NotificationsOrchestratorGlobalTracker")
	if item == "" then
		return {}
	end

	local success, result = pcall(function()
		return HttpService:JSONDecode(item)
	end)
	if not success or typeof(result) ~= "table" then
		return {}
	end

	local result2 = {}
	for k, v in result do
		if typeof(k) == "string" then
			result2[k] = v
		end
	end
	return result2
end

local function writeTracker(tracker) -- 2 equivalent calls inferred from this helper
	safeAppStorageService.setItem("NotificationsOrchestratorGlobalTracker", HttpService:JSONEncode(tracker))
	safeAppStorageService.flush()
end

local function dropOlderVersions(tracker) -- 1 equivalent call inferred from this helper
	local FIntNotificationsOrchestratorExposureTrackerVersion2 = FIntNotificationsOrchestratorExposureTrackerVersion
	local flag = false
	for k in tracker do
		local number = tonumber(k)
		if number ~= nil and number < FIntNotificationsOrchestratorExposureTrackerVersion2 then
			tracker[k] = nil
			flag = true
		end
	end
	return flag
end

local function loadTracker() -- 3 equivalent calls inferred from this helper
	local tracker = readTracker()
	if dropOlderVersions(tracker) then -- inferred equivalent call
		writeTracker(tracker) -- inferred equivalent call
	end

	return tracker
end

local function recordsForCurrentUser(tracker)
	local entry = tracker[currentVersionKey()] -- inferred equivalent call
	if typeof(entry) ~= "table" then
		return {}
	end
	local items = entry[currentUserId()] -- inferred equivalent call
	if typeof(items) ~= "table" then
		return {}
	end
	return decodeRecords(items)
end

local function readPersistedRecords() -- 2 equivalent calls inferred from this helper
	return recordsForCurrentUser(loadTracker()) -- inferred equivalent call
end

local function writePersistedRecords(persistedRecords)
	local tracker = loadTracker() -- inferred equivalent call
	local key = currentVersionKey() -- inferred equivalent call
	local dict = {}
	local entry = tracker[key]
	if typeof(entry) == "table" then
		for k, v in entry do
			if typeof(k) == "string" then
				dict[k] = v
			end
		end
	end
	dict[currentUserId()] = persistedRecords -- inferred equivalent call
	tracker[key] = dict
	writeTracker(tracker) -- inferred equivalent call
end

local function initialize() -- 1 equivalent call inferred from this helper
	loadTracker() -- inferred equivalent call
end

local function snapshot(data) -- 4 equivalent calls inferred from this helper
	if data == nil then
		return emptyRecord() -- inferred equivalent call
	end
	return {
		count = data.count,
		lastShownAt = data.lastShownAt,
		shownAt = table.clone(data.shownAt),
	}
end

local function retainRecent(shownAt, p: number, seconds: number) -- 2 equivalent calls inferred from this helper
	local difference = p - seconds
	local result = {}
	for _, item in shownAt do
		if item >= difference then
			table.insert(result, item)
		end
	end
	return result
end

local function record(key, value)
	local lastShownAt = now() -- inferred equivalent call
	if value == "session" then
		local clone = table.clone(sessionScopedSignal(false))
		local entry = clone[key]
		clone[key] = {
			count = (if entry ~= nil then entry.count else 0) + 1,
			lastShownAt = lastShownAt,
			shownAt = {},
		}
		fn(clone)
		return
	end
	local persistedRecords = readPersistedRecords() -- inferred equivalent call
	local persistedRecord = persistedRecords[key]
	local persistedRecord2 = if persistedRecord ~= nil then snapshot(persistedRecord) else snapshot(nil) -- inferred equivalent call
	persistedRecord2.count += 1
	persistedRecord2.lastShownAt = lastShownAt
	if typeof(value) == "table" and value.kind == "rolling" then
		table.insert(persistedRecord2.shownAt, lastShownAt)
		persistedRecord2.shownAt = retainRecent(persistedRecord2.shownAt, lastShownAt, value.seconds) -- inferred equivalent call
	end
	persistedRecords[key] = persistedRecord2
	writePersistedRecords(persistedRecords)
end

local function getExposure(key, kind: string) -- 1 equivalent call inferred from this helper
	if kind == "session" then
		return snapshot(sessionScopedSignal(false)[key]) -- inferred equivalent call
	end
	return snapshot(readPersistedRecords()[key]) -- inferred equivalent call
end

local function getCount(p, p2)
	local exposure = getExposure(p, p2) -- inferred equivalent call
	if typeof(p2) == "table" and p2.kind == "rolling" then
		return #retainRecent(exposure.shownAt, now(), p2.seconds) -- inferred equivalent call
	end
	return exposure.count
end

local function setNowForTesting(nowForTesting) -- 1 equivalent call inferred from this helper
	fn2 = nowForTesting or systemNow
end

local function resetForTesting()
	fn({})
	setNowForTesting() -- inferred equivalent call
end

initialize() -- inferred equivalent call

return {
	record = record,
	getExposure = getExposure,
	getCount = getCount,
	now = now,
	initialize = initialize,
	setNowForTesting = setNowForTesting,
	resetForTesting = resetForTesting,
	STORAGE_KEY = "NotificationsOrchestratorGlobalTracker",
}