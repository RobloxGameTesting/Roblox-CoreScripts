local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)

local chatConstants = require(script.Parent.chatConstants)
local clientDataModelCollector = require(script.Parent.clientDataModelCollector)
local toolControllerUtils = require(script.Parent.toolControllerUtils)

local StudioClientDataModelTools = CreatorAgentChat.StudioClientDataModelTools
local Debug = CreatorAgentChat.debug

local function createClientDataModelController(p, dict, callback)
	local fn = callback or function(): boolean
		return true
	end
	local toolCallIdSet = {}

	local function clearPending(key: string) -- 4 equivalent calls inferred from this helper
		toolCallIdSet[key] = nil
		dict[key] = nil
	end

	local function collectResult(p)
		if p.toolName == StudioClientDataModelTools.SEARCH_TOOL_NAME then
			return clientDataModelCollector.searchClientDataModel(p.rawInput)
		end
		return clientDataModelCollector.inspectClientInstance(p.rawInput)
	end

	local function submitResult(data)
		if not fn() then
			clearPending(data.toolCallId) -- inferred equivalent call
			return
		end
		Debug.log("info", `{data.toolName} tool_result collecting`, {
			sessionId = data.sessionId,
			toolCallId = data.toolCallId,
			turnId = data.turnId,
			referenceId = data.referenceId,
		})

		local startTime = os.clock()
		local success, result = pcall(collectResult, data)
		if not success then
			result = {
				status = "collection_failed",
				message = "The client DataModel could not be inspected.",
			}
		end
		local formattedResultContent = StudioClientDataModelTools.formatResultContent(result)
		local collectDurationMs = math.floor((os.clock() - startTime) * 1000 + 0.5)

		if not fn() then
			clearPending(data.toolCallId) -- inferred equivalent call
			return
		end
		local submitActiveToolResult = p.submitActiveToolResult(
			formattedResultContent,
			false,
			data.turnId,
			data.referenceId
		)
		if submitActiveToolResult == nil then
			clearPending(data.toolCallId) -- inferred equivalent call
			Debug.log("warn", `{data.toolName} tool_result submit aborted (no active session)`, {
				toolCallId = data.toolCallId,
				collectDurationMs = collectDurationMs,
			})
			return
		end

		local startTime2 = os.clock()

		local result2 = toolControllerUtils.awaitRequestState(
			submitActiveToolResult.state,
			os.clock() + chatConstants.CAS_RPC_TIMEOUT_SECONDS
		)
		local submitDurationMs = math.floor((os.clock() - startTime2) * 1000 + 0.5)
		toolCallIdSet[data.toolCallId] = nil
		if result2.status == "succeeded" then
			Debug.log("info", `{data.toolName} tool_result submitted`, {
				sessionId = data.sessionId,
				toolCallId = data.toolCallId,
				turnId = data.turnId,
				referenceId = data.referenceId,
				collectDurationMs = collectDurationMs,
				submitDurationMs = submitDurationMs,
			})
			return
		end

		if result2.status == "pending" then
			submitActiveToolResult.dispose()
		else
			dict[data.toolCallId] = nil
		end
		Debug.log("warn", `{data.toolName} tool_result submit failed`, {
			sessionId = data.sessionId,
			toolCallId = data.toolCallId,
			turnId = data.turnId,
			referenceId = data.referenceId,
			collectDurationMs = collectDurationMs,
			submitDurationMs = submitDurationMs,
			state = Debug.formatRequestState(result2),
		})
	end

	local function syncRequest(p, toolName: string, requestInTurnState): boolean
		if not fn() then
			return false
		end
		local toolCallId, rawInput, turnId, referenceId = requestInTurnState(p, dict)
		if toolCallId == nil then
			return false
		end

		dict[toolCallId] = true
		toolCallIdSet[toolCallId] = true
		local data = {
			sessionId = p.sessionId,
			toolCallId = toolCallId,
			toolName = toolName,
			rawInput = rawInput,
			turnId = turnId,
			referenceId = referenceId,
		}
		Debug.log("info", "runtime client tool call accepted", {
			sessionId = data.sessionId,
			toolCallId = data.toolCallId,
			toolName = data.toolName,
			turnId = data.turnId,
			referenceId = data.referenceId,
			gameId = game.GameId,
			path = if typeof(rawInput) == "table" then rawInput.path else nil,
		})
		task.spawn(function()
			submitResult(data)
		end)
		return true
	end

	local function syncClientDataModelRequests(p)
		local result = syncRequest(
			p,
			StudioClientDataModelTools.SEARCH_TOOL_NAME,
			StudioClientDataModelTools.findSearchRequestInTurnState
		)
		local result2 = syncRequest(
			p,
			StudioClientDataModelTools.INSPECT_TOOL_NAME,
			StudioClientDataModelTools.findInspectRequestInTurnState
		)
		return result or result2
	end

	return {
		revokePending = function()
			for k in toolCallIdSet do
				clearPending(k) -- inferred equivalent call
			end
		end,
		syncClientDataModelRequests = syncClientDataModelRequests,
	}
end

return createClientDataModelController