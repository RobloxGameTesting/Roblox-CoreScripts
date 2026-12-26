local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local FFlagBuildExperienceDevProductRecovery = require(BuildExperience.Flags.FFlagBuildExperienceDevProductRecovery)

local FFlagBuildExperienceMonetizationFailureCauses = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationFailureCauses)
local HttpClient = require(parent.HttpClient)
local Promise = require(parent.Promise)

local chatTypes = require(script.Parent.chatTypes)
local chatConstants = require(script.Parent.chatConstants)
local localToolOverlay = require(script.Parent.localToolOverlay)
local toolControllerUtils = require(script.Parent.toolControllerUtils)
local monetizationFailureCauses = require(BuildExperience.utils.monetizationFailureCauses)

local Debug = CreatorAgentChat.debug

local options = {
	outcome = "unverified",
	errorMessage = "The request timed out and its outcome is unknown. List again before retrying.",
}

local function describeRejection(p) -- 3 equivalent calls inferred from this helper
	if typeof(p) == "table" and typeof(p.errorMessage) == "string" then
		return p.errorMessage
	end
	return tostring(p)
end

local function awaitPromise(object, timeout: number?) -- 2 equivalent calls inferred from this helper
	local success, result = object:timeout(timeout or chatConstants.CAS_RPC_TIMEOUT_SECONDS, options):await()
	if success then
		if result ~= nil then
			return result, nil, nil
		end
		return nil, "The request returned no result.", nil
	end
	if result == nil then
		return nil, "The request returned no result.", nil
	end
	return nil, describeRejection(result), result -- inferred equivalent call
end

local function detailCodeForFailure(action: string, data): string -- 1 equivalent call inferred from this helper
	if typeof(data) == "table" and data.outcome == "unverified" then
		return "outcome_unknown"
	end
	return action .. "_failed"
end

local function isRetryableFailure(action: string, result, data): boolean -- 1 equivalent call inferred from this helper
	if result ~= nil or typeof(data) ~= "table" then
		return false
	end
	if data.retryable == true then
		return true
	end
	local cause = data.cause
	return action == "create" and data.outcome == "failed" and typeof(cause) == "table" and cause.responseCode == 429
end

local function createMonetizationToolController(data, p, dict, data2, callback)
	local tool = data.tool
	local TOOL_NAME = tool.TOOL_NAME
	local v
	local requestInTurnStateSet = {}
	local generation = 0
	local dict2 = {}
	local count = 0

	local function isGenerationCurrent(p: number): boolean -- 3 equivalent calls inferred from this helper
		return generation == p
	end

	local function isFlowCurrent(p) -- 7 equivalent calls inferred from this helper
		return v == p and isGenerationCurrent(p.generation) -- inferred equivalent call
	end

	local function isAutomaticWorkCurrent(p: number, p2: number) -- 4 equivalent calls inferred from this helper
		return isGenerationCurrent(p) and count == p2 -- inferred equivalent call
	end

	local function awaitReply(submitActiveToolResult, p: string) -- 2 equivalent calls inferred from this helper
		local timeout = HttpClient.asPromise(submitActiveToolResult):timeout(chatConstants.CAS_RPC_TIMEOUT_SECONDS)
		dict2[timeout] = p
		local status, result = timeout:awaitStatus()
		dict2[timeout] = nil
		return status, result
	end

	local function cancelReplies(p: string?)
		for k, v in table.clone(dict2) do
			if p == nil or v == p then
				dict2[k] = nil
				k:cancel()
			end
		end
	end

	local function invalidateAutomaticWork() -- 3 equivalent calls inferred from this helper
		count += 1
		for k in requestInTurnStateSet do
			dict[k] = nil
		end
		table.clear(requestInTurnStateSet)
		cancelReplies("automatic")
	end

	local function invalidateAsyncWork() -- 3 equivalent calls inferred from this helper
		generation += 1
		invalidateAutomaticWork() -- inferred equivalent call
		cancelReplies("afterDecision")
	end

	local function proposalFromFlow(data3, isApproved: boolean, isRejected: boolean)
		local input = data3.input
		local result = {
			toolCallId = data3.toolCallId,
			callOrder = data3.callOrder,
			action = input.action,
			name = input.name,
			description = input.description,
			priceInRobux = input.priceInRobux,
			itemKind = data.itemKind,
			itemId = data.itemIdOf(input),
			isApproved = isApproved,
			isRejected = isRejected,
			isPending = if FFlagBuildExperienceDevProductRecovery then data3.isPending else nil,
			hasError =
				if FFlagBuildExperienceDevProductRecovery then data3.resultError ~= nil and not isRejected else nil,

			errorCause = FFlagBuildExperienceDevProductRecovery
				and FFlagBuildExperienceMonetizationFailureCauses
				and data3.resultError ~= nil
				and not isRejected
				and (
					monetizationFailureCauses.classify(data3.resultError)
					or data3.canRetry == true and "rateLimited"
				)
				or nil,

			canRetry = if FFlagBuildExperienceDevProductRecovery then data3.canRetry == true and not isRejected else nil,
		}
		if data.cardFields ~= nil then
			for k, v in data.cardFields(input) do
				result[k] = v
			end
		end
		return result
	end

	local function submitAutomaticResult(
		toolCallId: string,
		p2,
		formattedResultContent,
		flag: boolean,
		p3: number,
		p4: number
	)
		if not isAutomaticWorkCurrent(p3, p4) then -- inferred equivalent call
			return
		end

		local submitActiveToolResult = p.submitActiveToolResult(formattedResultContent, flag, p2.turnId, p2.referenceId)
		if submitActiveToolResult == nil then
			requestInTurnStateSet[toolCallId] = nil
			if isGenerationCurrent(p3) then -- inferred equivalent call
				dict[toolCallId] = nil
			end
			return
		end
		local status, v = awaitReply(submitActiveToolResult, "automatic") -- inferred equivalent call
		if not isAutomaticWorkCurrent(p3, p4) then -- inferred equivalent call
			return
		end
		requestInTurnStateSet[toolCallId] = nil
		if status == Promise.Status.Resolved then
			dict[toolCallId] = true
			return
		end
		dict[toolCallId] = nil
		Debug.log("warn", TOOL_NAME .. " automatic submit failed", {
			toolCallId = toolCallId,
			status = status,
			reason = describeRejection(v), -- inferred equivalent call
		})
	end

	local function runList(toolCallId: string, p2, p3: number, p4: number)
		if not isAutomaticWorkCurrent(p3, p4) then -- inferred equivalent call
			return
		end

		local v
		local message

		if p.universeId == nil then
			message = monetizationFailureCauses.MESSAGES.noUniverse
		else
			v, message = awaitPromise(data.list(p.universeId)) -- inferred equivalent call
		end
		if not isAutomaticWorkCurrent(p3, p4) then -- inferred equivalent call
			return
		end
		local v2 = { status = "ok", action = "list" }
		if v ~= nil then
			for k, v3 in v do
				v2[k] = v3
			end
		else
			v2 = {
				status = "error",
				action = "list",
				detailCode = "list_failed",
				message = message or "The list request failed.",
			}
		end
		local formattedResultContent, v3 = tool.formatResultContent(v2)
		submitAutomaticResult(
			toolCallId,
			p2,
			formattedResultContent,
			v3 or v == nil,
			p3,
			p4
		)
	end

	local function recoverFailedSubmission(state, p: string?, responseCode: number?)
		if not isFlowCurrent(state) then -- inferred equivalent call
			data2.removeDevProductAction(state.toolCallId)
			return
		end
		if not state.toolCallPresent then
			data2.removeDevProductTool(state.toolCallId)
			data2.removeDevProductAction(state.toolCallId)
			v = nil
			return
		end

		if
			FFlagBuildExperienceDevProductRecovery
			and FFlagBuildExperienceMonetizationFailureCauses
			and state.attempted
			and toolControllerUtils.isConversationGone(responseCode)
		then
			state.isPending = false
			state.canRetry = false
			dict[state.toolCallId] = true
			data2.markSubmitted(state.toolCallId)
			data2.setDevProductTool(proposalFromFlow(state, true, false))
			data2.removeDevProductAction(state.toolCallId)
			v = nil
			if callback ~= nil then
				callback(p, responseCode)
			end
			return
		end
		state.submitted = false
		if callback == nil then
			return
		end
		data2.setDevProductTool(proposalFromFlow(state, false, false))
		callback(p, responseCode)
	end

	local function submitResult(data, content, flag: boolean, p2: string?)
		if not isFlowCurrent(data) then -- inferred equivalent call
			return
		end
		local submitActiveToolResult = p.submitActiveToolResult(content, flag, data.turnId, data.referenceId)
		local status = "no session"
		local v2
		if submitActiveToolResult ~= nil then
			status, v2 = awaitReply(submitActiveToolResult, "afterDecision") -- inferred equivalent call
		end
		if not isFlowCurrent(data) then -- inferred equivalent call
			return
		elseif status ~= Promise.Status.Resolved then
			recoverFailedSubmission(
				data,
				p2,
				if typeof(v2) == "table" then v2.responseCode else nil
			)
			Debug.log("warn", TOOL_NAME .. " tool_result submit failed", {
				sessionId = data.sessionId,
				toolCallId = data.toolCallId,
				action = data.input.action,
				status = status,
				reason = describeRejection(v2), -- inferred equivalent call
			})
			return
		end

		dict[data.toolCallId] = true
		data2.markSubmitted(data.toolCallId)
		data2.removeDevProductAction(data.toolCallId)
		if v == data then
			v = nil
		end
	end

	local function submitApproval(state)
		if not isFlowCurrent(state) then -- inferred equivalent call
			return
		end
		if not state.attempted then
			state.attempted = true
			local result
			local resultError
			local data3, resultDetailCode
			if state.universeId == nil then
				resultError = monetizationFailureCauses.MESSAGES.noUniverse
			else
				local object = data.mutate(state.universeId, state.input)
				if object == nil then
					resultError = "The write was not sent."
				else
					result, resultError, data3 = awaitPromise( -- inferred equivalent call
						object,
						if state.input.imageAssetId ~= nil then chatConstants.CAS_RPC_TIMEOUT_SECONDS * 2 else nil
					)
				end
			end
			if not isFlowCurrent(state) then -- inferred equivalent call
				return
			end
			if result == nil and typeof(data3) == "table" then
				result = data3[data.resultKey]
			end
			if resultError ~= nil then
				resultDetailCode = detailCodeForFailure(state.input.action, data3) -- inferred equivalent call
			end
			state.result = result
			state.resultError = resultError
			state.resultDetailCode = resultDetailCode

			if
				FFlagBuildExperienceDevProductRecovery
				and FFlagBuildExperienceMonetizationFailureCauses
				and resultError ~= nil
				and isRetryableFailure(state.input.action, result, data3) -- inferred equivalent call
			then
				state.attempted = false
				state.submitted = false
				state.isPending = false
				state.canRetry = true
				data2.setDevProductTool(proposalFromFlow(state, false, false))
				return
			end
		end
		if FFlagBuildExperienceDevProductRecovery then
			state.isPending = false
			if data2.getOptimisticLocalTools(false).devProductByToolCallId[state.toolCallId] ~= nil then
				data2.setDevProductTool(proposalFromFlow(state, true, false))
			end
		end

		local v = { action = state.input.action }
		v[data.resultKey] = state.result
		if state.resultError == nil then
			v.status = "ok"
		else
			v.status = "error"
			v.detailCode = state.resultDetailCode
			v.message = state.resultError
		end
		local formattedResultContent, v2 = tool.formatResultContent(v)
		submitResult(state, formattedResultContent, v2 or state.resultError ~= nil, nil)
	end

	local function submitRejection(state, p: string?)
		if not isFlowCurrent(state) then -- inferred equivalent call
			return
		end
		if state.attempted then
			data2.setDevProductTool(proposalFromFlow(state, true, false))
			submitApproval(state)
			return
		end
		submitResult(state, tool.formatRejectionContent(state.input.action, p), false, p)
	end

	local function settle(state, isPending: boolean, p: string?): boolean
		if not isFlowCurrent(state) or state.submitted then -- inferred equivalent call
			return false
		end
		state.submitted = true
		if FFlagBuildExperienceDevProductRecovery then
			state.isPending = isPending
			state.canRetry = false
		end
		data2.setDevProductTool(proposalFromFlow(state, isPending, not isPending))
		task.spawn(function()
			if isPending then
				submitApproval(state)
			else
				submitRejection(state, p)
			end
		end)
		return true
	end

	local function clearMutationFlow() -- 3 equivalent calls inferred from this helper
		local v2 = v
		if v2 ~= nil then
			data2.removeDevProductTool(v2.toolCallId)
			data2.removeDevProductAction(v2.toolCallId)
		end
		v = nil
	end

	local function syncRequests(p2): boolean
		if v ~= nil then
			v.toolCallPresent = p2.toolCalls[v.toolCallId] ~= nil
		end
		for k in requestInTurnStateSet do
			if p2.toolCalls[k] == nil then
				invalidateAutomaticWork() -- inferred equivalent call
				break
			end
		end
		local requestInTurnState, v2, turnId, referenceId = tool.findRequestInTurnState(p2, dict)
		if requestInTurnState == nil then
			if v ~= nil and not v.submitted and not v.attempted then
				invalidateAsyncWork() -- inferred equivalent call
				clearMutationFlow() -- inferred equivalent call
			end
			return false
		end
		if requestInTurnStateSet[requestInTurnState] then
			return true
		end
		local v3 = { turnId = turnId, referenceId = referenceId }

		local input, message = tool.parseInput(v2)
		if input ~= nil and input.createAndGoLive == true then
			input = nil
			message = "createAndGoLive is not supported yet. Create without it and ask the creator to activate the product separately."
		end
		if input == nil then
			requestInTurnStateSet[requestInTurnState] = true
			local currentGeneration = generation
			local v4 = count
			task.spawn(function()
				local formattedResultContent = tool.formatResultContent({
					status = "error",
					action = "unknown",
					detailCode = "invalid_arguments",
					message = message,
				})
				submitAutomaticResult(requestInTurnState, v3, formattedResultContent, true, currentGeneration, v4)
			end)
			return true
		end

		if tool.getActionKind(input.action) == "read" then
			dict[requestInTurnState] = true
			requestInTurnStateSet[requestInTurnState] = true

			task.spawn(runList, requestInTurnState, v3, generation, count)
			return true
		end
		if v ~= nil and (v.submitted or v.attempted) then
			return true
		end

		if v == nil or requestInTurnState ~= v.toolCallId then
			if v ~= nil then
				invalidateAsyncWork() -- inferred equivalent call
				clearMutationFlow() -- inferred equivalent call
			end
			local v4 = {
				sessionId = p2.sessionId,
				toolCallId = requestInTurnState,
				callOrder = toolControllerUtils.getToolCallOrder(p2, requestInTurnState),
				turnId = turnId,
				referenceId = referenceId,
				universeId = p.universeId,
				input = input,
				submitted = false,
				attempted = false,
				toolCallPresent = true,
				isPending = false,
				generation = generation,
			}
			v = v4
			data2.setDevProductTool(proposalFromFlow(v4, false, false))
			data2.setDevProductAction(requestInTurnState, function()
				settle(v4, true, nil)
			end, function()
				settle(v4, false, nil)
			end)
			Debug.log("info", TOOL_NAME .. " proposal displayed", {
				toolCallId = requestInTurnState,
				turnId = turnId,
				action = input.action,
			})
		end
		return true
	end

	local function stopPending(): boolean
		local v2 = v
		if v2 ~= nil and (v2.submitted or v2.attempted) then
			local hasKey = next(requestInTurnStateSet) ~= nil
			if hasKey then
				invalidateAutomaticWork() -- inferred equivalent call
			end
			return hasKey
		end
		local flag = v ~= nil or next(requestInTurnStateSet) ~= nil or next(dict2) ~= nil
		if flag then
			invalidateAsyncWork() -- inferred equivalent call
		end
		if v2 ~= nil then
			v2.submitted = true
			dict[v2.toolCallId] = nil
			clearMutationFlow() -- inferred equivalent call
		end
		return flag
	end

	return {
		syncRequests = syncRequests,
		stopPending = stopPending,
		trySubmitComposerText = function(p: string)
			local state = v
			return state ~= nil and settle(state, false, p)
		end,
	}
end

return createMonetizationToolController