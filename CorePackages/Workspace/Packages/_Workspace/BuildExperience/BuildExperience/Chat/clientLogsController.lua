local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)

local chatConstants = require(script.Parent.chatConstants)
local clientLogsCollector = require(script.Parent.clientLogsCollector)
local toolControllerUtils = require(script.Parent.toolControllerUtils)

local StudioClientLogsTool = CreatorAgentChat.StudioClientLogsTool
local Debug = CreatorAgentChat.debug
local awaitRequestState = toolControllerUtils.awaitRequestState

local function getClientLogsReason(p) -- 1 equivalent call inferred from this helper
	if typeof(p) ~= "table" then
		return nil
	end
	return if typeof(p.reason) == "string" and p.reason ~= "" then p.reason else nil
end

local function fetchLatestSavedVersion(placeId: number?): number?
	if placeId == nil then
		return nil
	end

	local PlaceVersionHistory = require(parent.DataHydration.PlaceVersionHistory)
	local success, result = PlaceVersionHistory.getPlaceVersionHistoryStore().fetchPageHistory(placeId):await()
	if not success or typeof(result) ~= "table" or typeof(result.placeVersions) ~= "table" then
		return nil
	end
	local placeVersion = result.placeVersions[1]
	if typeof(placeVersion) ~= "table" then
		return nil
	end
	return tonumber(placeVersion.version)
end

local function createClientLogsController(data, dict, callback)
	local function canHandleClientLogs() -- 2 equivalent calls inferred from this helper
		return callback == nil or callback()
	end

	local function submitClientLogsResult(data2)
		Debug.log("info", "ask_for_logs tool_result collecting", {
			sessionId = data2.sessionId,
			toolCallId = data2.toolCallId,
			turnId = data2.turnId,
			referenceId = data2.referenceId,
			reason = data2.reason,
		})

		local startTime = os.clock()

		local minimumPlaceVersion = fetchLatestSavedVersion(data.placeId)
		if not canHandleClientLogs() then -- inferred equivalent call
			dict[data2.toolCallId] = nil
			return
		end
		local toolResultContent = clientLogsCollector.collectToolResultContent({
			universeId = data.universeId,
			placeId = data.placeId,
			minimumPlaceVersion = minimumPlaceVersion,
		})
		local collectDurationMs = math.floor((os.clock() - startTime) * 1000 + 0.5)

		local submitActiveToolResult = data.submitActiveToolResult(
			toolResultContent,
			false,
			data2.turnId,
			data2.referenceId
		)
		if submitActiveToolResult == nil then
			Debug.log("warn", "ask_for_logs tool_result submit aborted (no active session)", {
				toolCallId = data2.toolCallId,
				collectDurationMs = collectDurationMs,
			})
			return
		end

		local startTime2 = os.clock()
		local result = awaitRequestState(
			submitActiveToolResult.state,
			os.clock() + chatConstants.CAS_RPC_TIMEOUT_SECONDS
		)
		local submitDurationMs = math.floor((os.clock() - startTime2) * 1000 + 0.5)
		if result.status ~= "succeeded" then
			Debug.log("warn", "ask_for_logs tool_result submit failed", {
				sessionId = data2.sessionId,
				toolCallId = data2.toolCallId,
				turnId = data2.turnId,
				referenceId = data2.referenceId,
				collectDurationMs = collectDurationMs,
				submitDurationMs = submitDurationMs,
				state = Debug.formatRequestState(result),
			})
			return
		end

		Debug.log("info", "ask_for_logs tool_result submitted", {
			sessionId = data2.sessionId,
			toolCallId = data2.toolCallId,
			turnId = data2.turnId,
			referenceId = data2.referenceId,
			collectDurationMs = collectDurationMs,
			submitDurationMs = submitDurationMs,
		})
	end

	local function syncClientLogsRequest(p): boolean
		if not canHandleClientLogs() then -- inferred equivalent call
			return false
		end

		local clientLogsRequestInTurnState, v, turnId, referenceId = StudioClientLogsTool.findClientLogsRequestInTurnState(
			p,
			dict
		)
		if clientLogsRequestInTurnState == nil then
			return false
		end

		dict[clientLogsRequestInTurnState] = true
		local data = {
			sessionId = p.sessionId,
			toolCallId = clientLogsRequestInTurnState,
			turnId = turnId,
			referenceId = referenceId,
			reason = getClientLogsReason(v), -- inferred equivalent call
		}
		task.spawn(function()
			submitClientLogsResult(data)
		end)
		return true
	end

	return { syncClientLogsRequest = syncClientLogsRequest }
end

return createClientLogsController