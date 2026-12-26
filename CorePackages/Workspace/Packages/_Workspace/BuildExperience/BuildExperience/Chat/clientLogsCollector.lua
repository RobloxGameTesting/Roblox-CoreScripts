local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local HttpService = game:GetService("HttpService")
local LogService = game:GetService("LogService")
local MemStorageService = game:GetService("MemStorageService")
local Players = game:GetService("Players")

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)

local FFlagBuildExperienceAskForLogsSeverityRetention = require(BuildExperience.Flags.FFlagBuildExperienceAskForLogsSeverityRetention)

local StudioClientLogsTool = CreatorAgentChat.StudioClientLogsTool

game:DefineFastInt("MyStatsExperienceAskForLogsMaxEntries", 100)

local function getDefaultMaxEntriesPerSource(): number -- 6 equivalent calls inferred from this helper
	return math.max(0, game:GetFastInt("MyStatsExperienceAskForLogsMaxEntries"))
end

local dict = {
	[Enum.MessageType.MessageOutput.Value] = "Output",
	[Enum.MessageType.MessageInfo.Value] = "Information",
	[Enum.MessageType.MessageWarning.Value] = "Warning",
	[Enum.MessageType.MessageError.Value] = "Error",
}

local dict2 = {
	[Enum.MessageType.MessageOutput.Value] = 0,
	[Enum.MessageType.MessageInfo.Value] = 1,
	[Enum.MessageType.MessageWarning.Value] = 2,
	[Enum.MessageType.MessageError.Value] = 3,
}

local function getMessageTypeValue(value) -- 2 equivalent calls inferred from this helper
	if typeof(value) == "EnumItem" then
		return value.Value
	end
	if typeof(value) == "number" then
		return value
	end
	return nil
end

local function getMessageTypeLabel(value) -- 1 equivalent call inferred from this helper
	local messageTypeValue = getMessageTypeValue(value) -- inferred equivalent call
	if messageTypeValue ~= nil then
		return dict[messageTypeValue] or tostring(messageTypeValue)
	end
	if typeof(value) == "EnumItem" then
		return value.Name
	end
	if typeof(value) == "string" and value ~= "" then
		return value
	end
	return nil
end

local function encodeContext(value): string? -- 1 equivalent call inferred from this helper
	if typeof(value) ~= "table" or next(value) == nil then
		return nil
	end

	return HttpService:JSONEncode(value)
end

local function getSeverityRank(item) -- 4 equivalent calls inferred from this helper
	local messageTypeValue = item.messageTypeValue
	if messageTypeValue == nil then
		return 0
	end
	return dict2[messageTypeValue] or 0
end

local function trimToCapBySeverity(list, p: number)
	while p < #list do
		local index = 1
		local severityRank = getSeverityRank(list[1]) -- inferred equivalent call
		for i = 2, #list do
			local severityRank2 = getSeverityRank(list[i]) -- inferred equivalent call
			if severityRank2 < severityRank then
				severityRank = severityRank2
				index = i
			end
		end
		table.remove(list, index)
	end
end

local function selectRetainedBySeverity(list, p: number)
	local retainedBySeverity = {}
	if p <= 0 then
		return retainedBySeverity
	end

	local len = #list
	if p >= len then
		table.move(list, 1, len, 1, retainedBySeverity)
		return retainedBySeverity
	end

	local counts = {}
	for _, item in list do
		local severityRank = getSeverityRank(item) -- inferred equivalent call
		counts[severityRank] = (counts[severityRank] or 0) + 1
	end

	local foundIndex = 0
	local v = p
	for i = 3, 0, -1 do
		local count = counts[i] or 0
		if count < v then
			v -= count
		else
			foundIndex = i
			break
		end
	end

	local v2 = (counts[foundIndex] or 0) - v
	for _, item in list do
		local severityRank = getSeverityRank(item) -- inferred equivalent call
		if severityRank > foundIndex then
			table.insert(retainedBySeverity, item)
		elseif severityRank == foundIndex then
			if v2 > 0 then
				v2 -= 1
			else
				table.insert(retainedBySeverity, item)
			end
		end
	end

	return retainedBySeverity
end

local function pushCapped(list, logEntry, p: number) -- 3 equivalent calls inferred from this helper
	if p <= 0 then
		return
	end
	table.insert(list, logEntry)
	if p < #list then
		if FFlagBuildExperienceAskForLogsSeverityRetention then
			trimToCapBySeverity(list, p)
		else
			table.remove(list, 1)
		end
	end
end

local function toLogEntry(value, value2, value3, value4)
	local message = if typeof(value) == "string" then value else tostring(value or "")
	local timestamp = if typeof(value3) == "number" then value3 else nil
	return {
		message = message,
		messageType = getMessageTypeLabel(value2), -- inferred equivalent call
		messageTypeValue = getMessageTypeValue(value2), -- inferred equivalent call
		timestamp = timestamp,
		contextJson = encodeContext(value4), -- inferred equivalent call
	}
end

local list = {}
local serverMessageOutConnection
local serverContextOutConnection
local flag = false
local maxEntriesPerSource = getDefaultMaxEntriesPerSource() -- inferred equivalent call
local messageOutConnection
local playerRemovingConnection
local count = 0
local debounce = false
local fn
local fn2

local function collectClientLogs(logService, maxEntriesPerSource: number?)
	local v = maxEntriesPerSource or getDefaultMaxEntriesPerSource() -- inferred equivalent call
	local logHistory = (logService or LogService):GetLogHistory()

	local clientLogs = {}
	for _, value in logHistory do
		if typeof(value) == "table" then
			pushCapped(clientLogs, toLogEntry(value.message, value.messageType, value.timestamp, value.context), v) -- inferred equivalent call
		end
	end
	return clientLogs
end

local function trimServerLogs(maxEntriesPerSource: number)
	if FFlagBuildExperienceAskForLogsSeverityRetention then
		trimToCapBySeverity(list, maxEntriesPerSource)
		return
	end
	while maxEntriesPerSource < #list do
		table.remove(list, 1)
	end
end

local function stopServerLogCollection(flag2: boolean?)
	if serverMessageOutConnection ~= nil then
		serverMessageOutConnection:Disconnect()
		serverMessageOutConnection = nil
	end
	if serverContextOutConnection ~= nil then
		serverContextOutConnection:Disconnect()
		serverContextOutConnection = nil
	end
	if messageOutConnection ~= nil then
		messageOutConnection:Disconnect()
		messageOutConnection = nil
	end
	if playerRemovingConnection ~= nil then
		playerRemovingConnection:Disconnect()
		playerRemovingConnection = nil
	end
	count += 1
	debounce = false
	fn = nil
	flag = false
	if flag2 == true then
		list = {}
	end
end

local function startServerLogCollection(options): boolean
	local options2 = options or {}
	if (options2.dataModel or game).GameId == 0 then
		return false
	end
	if flag then
		return true
	end

	local logService = options2.logService or LogService
	maxEntriesPerSource = options2.maxEntriesPerSource or getDefaultMaxEntriesPerSource() -- inferred equivalent call
	trimServerLogs(maxEntriesPerSource)

	serverMessageOutConnection = logService.ServerMessageOut:Connect(
		function(value, value2, value3, value4)
			pushCapped(list, toLogEntry(value, value2, value3, value4), maxEntriesPerSource) -- inferred equivalent call
			if fn ~= nil then
				fn()
			end
		end
	)

	serverContextOutConnection = logService.ServerContextOut:Connect(function(data)
		if typeof(data) ~= "table" or data._structuredContext == nil then
			return
		end

		pushCapped( -- inferred equivalent call
			list,
			toLogEntry(data._message, data._messageType, data._timestamp, data._structuredContext),
			maxEntriesPerSource
		)

		if fn ~= nil then
			fn()
		end
	end)

	logService:RequestServerOutput()

	flag = true
	if fn2 ~= nil then
		fn2(options2)
	end
	return true
end

local function getCollectedServerLogs(maxEntriesPerSource: number?)
	local v = maxEntriesPerSource or getDefaultMaxEntriesPerSource() -- inferred equivalent call

	if FFlagBuildExperienceAskForLogsSeverityRetention then
		return selectRetainedBySeverity(list, v)
	end

	local result = {}
	local start = math.max(1, #list - v + 1)
	for i = start, #list do
		table.insert(result, list[i])
	end
	return result
end

local function getLogSnapshotKey(id: number): string -- 2 equivalent calls inferred from this helper
	return `BuildExperiencePlaytestLogs:{id}`
end

local function writeLogSnapshot(memStorageService, logSnapshotKey: string, value) -- 1 equivalent call inferred from this helper
	local success, result = pcall(HttpService.JSONEncode, HttpService, value)
	if not success or typeof(result) ~= "string" then
		return
	end
	pcall(memStorageService.SetItem, memStorageService, logSnapshotKey, result)
end

fn2 = function(data)
	local dataModel = data.dataModel or game
	local gameId = dataModel.GameId
	local placeId = dataModel.PlaceId
	local placeVersion = dataModel.PlaceVersion

	if typeof(gameId) ~= "number" or gameId == 0 or typeof(placeId) ~= "number" or typeof(placeVersion) ~= "number" then
		return
	end

	local logService = data.logService or LogService
	local memStorageService = data.memStorageService or MemStorageService
	local playersService = data.playersService or Players
	local maxEntriesPerSource = data.maxEntriesPerSource or getDefaultMaxEntriesPerSource() -- inferred equivalent call

	local logSnapshotKey = getLogSnapshotKey(gameId) -- inferred equivalent call
	count += 1
	local thisCount = count
	debounce = false
	pcall(memStorageService.SetItem, memStorageService, logSnapshotKey, "")

	local function persistNow()
		if thisCount ~= count then
			return
		end
		local success, result = pcall(collectClientLogs, logService, maxEntriesPerSource)
		if not success then
			return
		end
		writeLogSnapshot(memStorageService, logSnapshotKey, { -- inferred equivalent call
			schemaVersion = 1,
			universeId = gameId,
			placeId = placeId,
			placeVersion = placeVersion,
			clientLogs = result,
			serverLogs = getCollectedServerLogs(maxEntriesPerSource),
		})
	end

	local function scheduleWrite()
		if thisCount ~= count or debounce then
			return
		end
		debounce = true
		local function writeAfterDelay()
			if thisCount ~= count then
				return
			end
			debounce = false
			persistNow()
		end
		if data.schedule ~= nil then
			data.schedule(1, writeAfterDelay)
		else
			task.delay(1, writeAfterDelay)
		end
	end

	fn = scheduleWrite
	messageOutConnection = logService.MessageOut:Connect(scheduleWrite)
	local localPlayer = playersService.LocalPlayer
	playerRemovingConnection = playersService.PlayerRemoving:Connect(function(player)
		if player == localPlayer then
			persistNow()
		end
	end)
	scheduleWrite()
end

local function readLogSnapshot(data)
	local universeId = data.universeId
	local placeId = data.placeId
	if typeof(universeId) ~= "number" or universeId == 0 or typeof(placeId) ~= "number" then
		return nil
	end

	local memStorageService = data.memStorageService or MemStorageService
	local success, item = pcall(memStorageService.GetItem, memStorageService, getLogSnapshotKey(universeId)) -- inferred equivalent call
	if not success or typeof(item) ~= "string" or item == "" then
		return nil
	end

	local success2, result = pcall(HttpService.JSONDecode, HttpService, item)
	if not success2 or typeof(result) ~= "table" then
		return nil
	end

	if
		result.schemaVersion ~= 1
		or result.universeId ~= universeId
		or result.placeId ~= placeId
		or typeof(result.placeVersion) ~= "number"
		or typeof(result.clientLogs) ~= "table"
		or typeof(result.serverLogs) ~= "table"
	then
		return nil
	end
	return result
end

local function logsAreStale(placeVersion, minimumPlaceVersion: number?): boolean -- 2 equivalent calls inferred from this helper
	return minimumPlaceVersion ~= nil and (typeof(placeVersion) ~= "number" or placeVersion < minimumPlaceVersion)
end

local function collectToolResultContent(options)
	local options2 = options or {}
	local dataModel = options2.dataModel or game
	if dataModel.GameId == 0 then
		local logSnapshot = readLogSnapshot(options2)
		if logSnapshot ~= nil then
			if logsAreStale(logSnapshot.placeVersion, options2.minimumPlaceVersion) then -- inferred equivalent call
				return StudioClientLogsTool.formatStaleLogsContent()
			end
			return StudioClientLogsTool.formatLogsContent(logSnapshot.clientLogs, logSnapshot.serverLogs)
		end
		return StudioClientLogsTool.formatNotInGameContent()
	end
	if logsAreStale(dataModel.PlaceVersion, options2.minimumPlaceVersion) then -- inferred equivalent call
		return StudioClientLogsTool.formatStaleLogsContent()
	end

	local maxEntriesPerSource = options2.maxEntriesPerSource or getDefaultMaxEntriesPerSource() -- inferred equivalent call
	startServerLogCollection(options2)
	return StudioClientLogsTool.formatLogsContent(
		collectClientLogs(options2.logService, maxEntriesPerSource),
		getCollectedServerLogs(maxEntriesPerSource)
	)
end

return {
	startServerLogCollection = startServerLogCollection,
	stopServerLogCollection = stopServerLogCollection,
	collectToolResultContent = collectToolResultContent,
}