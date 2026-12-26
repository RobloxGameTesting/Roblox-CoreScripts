local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)

local chatTypes = require(script.Parent.chatTypes)
local chatConstants = require(script.Parent.chatConstants)
local localToolOverlay = require(script.Parent.localToolOverlay)
local toolControllerUtils = require(script.Parent.toolControllerUtils)

local StudioProposePlanTool = CreatorAgentChat.StudioProposePlanTool
local Debug = CreatorAgentChat.debug
local awaitRequestState = toolControllerUtils.awaitRequestState
local getToolCallOrder = toolControllerUtils.getToolCallOrder

local function buildOptimisticPlanTool(p) -- 2 equivalent calls inferred from this helper
	return {
		toolCallId = p.toolCallId,
		callOrder = p.proposal.callOrder or 0,
		isAccepted = p.proposal.isAccepted,
		feedbackText = p.proposal.feedbackText,
	}
end

local function createPlanProposalSync(callback, callback2, callback3) -- 1 equivalent call inferred from this helper
	local lastToolCallId
	local lastValue
	local flag = false

	return function(p): boolean
		local planInTurnState, toolCallId, v, turnId, referenceId = StudioProposePlanTool.findPlanInTurnState(p, callback3())
		if planInTurnState == nil or toolCallId == nil then
			if flag then
				Debug.log("info", "present_plan proposal cleared", {
					turn = Debug.formatTurnState(p),
				})
				flag = false
				lastToolCallId = nil
				lastValue = nil
				callback(nil)
				callback2(nil)
			end
			return false
		end

		flag = true
		if toolCallId ~= lastToolCallId or v ~= lastValue then
			lastToolCallId = toolCallId
			lastValue = v
			local v2 = {
				sessionId = p.sessionId,
				toolCallId = toolCallId,
				turnId = turnId,
				referenceId = referenceId,
				proposal = {
					title = planInTurnState.title,
					textContent = planInTurnState.textContent,
					summary = planInTurnState.summary,
					toolCallId = toolCallId,
					callOrder = getToolCallOrder(p, toolCallId),
					isAccepted = false,
				},
				submitted = false,
			}
			callback2(v2)
			callback(v2.proposal)
			Debug.log("info", "present_plan proposal displayed", {
				toolCallId = toolCallId,
				turnId = turnId,
				referenceId = referenceId,
				turn = Debug.formatTurnState(p),
			})
		end
		return true
	end
end

local function createProposePlanController(p, byToolCallId, data, callback)
	local currentPlanFlow
	local onPlanAcceptedImpl

	local function setPlanFlow(planFlow) -- 2 equivalent calls inferred from this helper
		currentPlanFlow = planFlow
	end

	local function recoverFailedSubmission(state, p: string?, p2: number?)
		state.submitted = false
		if callback == nil then
			return
		end

		state.proposal = {
			title = state.proposal.title,
			textContent = state.proposal.textContent,
			summary = state.proposal.summary,
			toolCallId = state.proposal.toolCallId,
			callOrder = state.proposal.callOrder,
			isAccepted = false,
			feedbackText = nil,
		}
		data.setPlanTool(buildOptimisticPlanTool(state)) -- inferred equivalent call
		callback(p, p2)
	end

	local function submitPlanResult(data2, content, resultKind: string, p2: string?)
		Debug.log("info", "present_plan tool_result submitting", {
			sessionId = data2.sessionId,
			toolCallId = data2.toolCallId,
			turnId = data2.turnId,
			referenceId = data2.referenceId,
			resultKind = resultKind,
		})
		local startTime = os.clock()
		local submitActiveToolResult = p.submitActiveToolResult(content, false, data2.turnId, data2.referenceId)
		if submitActiveToolResult == nil then
			Debug.log("warn", "present_plan tool_result submit aborted (no active session)", {
				toolCallId = data2.toolCallId,
				resultKind = resultKind,
			})
			recoverFailedSubmission(data2, p2, nil)
			return
		end

		local result = awaitRequestState(
			submitActiveToolResult.state,
			os.clock() + chatConstants.CAS_RPC_TIMEOUT_SECONDS
		)
		local durationMs = math.floor((os.clock() - startTime) * 1000 + 0.5)
		if result.status ~= "succeeded" then
			recoverFailedSubmission(data2, p2, result.errorCode)
			Debug.log("warn", "present_plan tool_result submit failed", {
				sessionId = data2.sessionId,
				toolCallId = data2.toolCallId,
				turnId = data2.turnId,
				referenceId = data2.referenceId,
				durationMs = durationMs,
				state = Debug.formatRequestState(result),
				resultKind = resultKind,
			})
			return
		end

		Debug.log("info", "present_plan tool_result submitted", {
			sessionId = data2.sessionId,
			toolCallId = data2.toolCallId,
			turnId = data2.turnId,
			referenceId = data2.referenceId,
			durationMs = durationMs,
			resultKind = resultKind,
		})
		byToolCallId[data2.toolCallId] = true
		data.markSubmitted(data2.toolCallId)
		data.removePlanAction(data2.toolCallId)
		setPlanFlow(nil) -- inferred equivalent call
	end

	local function submitPlanAccepted(currentPlanFlow) -- 1 equivalent call inferred from this helper
		submitPlanResult(currentPlanFlow, StudioProposePlanTool.formatAcceptedContent(), "accept", nil)
	end

	local function submitPlanFeedback(currentPlanFlow, feedbackText: string) -- 1 equivalent call inferred from this helper
		submitPlanResult(
			currentPlanFlow,
			StudioProposePlanTool.formatFeedbackContent(feedbackText),
			"feedback",
			feedbackText
		)
	end

	local function setCurrentPlanProposal(proposal)
		if proposal ~= nil then
			local currentPlanFlow2 = currentPlanFlow
			if currentPlanFlow2 ~= nil then
				data.setPlanTool(buildOptimisticPlanTool(currentPlanFlow2)) -- inferred equivalent call
				data.setPlanAction(currentPlanFlow2.toolCallId, onPlanAcceptedImpl)
			end
			return
		end

		local currentPlanFlow2 = currentPlanFlow
		if currentPlanFlow2 ~= nil then
			data.removePlanTool(currentPlanFlow2.toolCallId)
			data.removePlanAction(currentPlanFlow2.toolCallId)
		end
	end

	local function getSubmittedToolCallIds()
		return byToolCallId
	end

	local planProposalSync = createPlanProposalSync(setCurrentPlanProposal, setPlanFlow, getSubmittedToolCallIds) -- inferred equivalent call

	function onPlanAcceptedImpl()
		local currentPlanFlow2 = currentPlanFlow
		if currentPlanFlow2 == nil or currentPlanFlow2.submitted then
			return
		end

		currentPlanFlow2.submitted = true
		currentPlanFlow2.proposal = {
			title = currentPlanFlow2.proposal.title,
			textContent = currentPlanFlow2.proposal.textContent,
			summary = currentPlanFlow2.proposal.summary,
			toolCallId = currentPlanFlow2.proposal.toolCallId,
			callOrder = currentPlanFlow2.proposal.callOrder,
			isAccepted = true,
			feedbackText = nil,
		}
		setCurrentPlanProposal(currentPlanFlow2.proposal)
		task.spawn(function()
			submitPlanAccepted(currentPlanFlow2) -- inferred equivalent call
		end)
	end

	local function trySubmitComposerText(feedbackText: string): boolean
		local currentPlanFlow2 = currentPlanFlow
		if currentPlanFlow2 == nil or currentPlanFlow2.submitted then
			return false
		end

		currentPlanFlow2.submitted = true
		currentPlanFlow2.proposal = {
			title = currentPlanFlow2.proposal.title,
			textContent = currentPlanFlow2.proposal.textContent,
			summary = currentPlanFlow2.proposal.summary,
			toolCallId = currentPlanFlow2.proposal.toolCallId,
			callOrder = currentPlanFlow2.proposal.callOrder,
			isAccepted = false,
			feedbackText = feedbackText,
		}
		setCurrentPlanProposal(currentPlanFlow2.proposal)
		task.spawn(function()
			submitPlanFeedback(currentPlanFlow2, feedbackText) -- inferred equivalent call
		end)
		return true
	end

	local function stopPendingPlan(): boolean
		local currentPlanFlow2 = currentPlanFlow
		if currentPlanFlow2 == nil or currentPlanFlow2.submitted then
			return false
		end
		currentPlanFlow2.submitted = true
		setPlanFlow(nil) -- inferred equivalent call
		data.removePlanTool(currentPlanFlow2.toolCallId)
		data.removePlanAction(currentPlanFlow2.toolCallId)
		return true
	end

	return {
		syncPlanProposal = planProposalSync,
		stopPendingPlan = stopPendingPlan,
		trySubmitComposerText = trySubmitComposerText,
	}
end

return createProposePlanController