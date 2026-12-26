local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent
local FFlagBuildExperienceModelPicker = require(BuildExperience.Flags.FFlagBuildExperienceModelPicker)
local FFlagBuildExperiencePromptQueue = require(BuildExperience.Flags.FFlagBuildExperiencePromptQueue)
local FFlagSendTemplateContextWithPrompt = require(BuildExperience.Flags.FFlagSendTemplateContextWithPrompt)

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local SharedFlags = require(parent.SharedFlags)
local Signals = require(parent.Signals)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local FFlagBuildExperiencePromptFailureTelemetry = SharedFlags.FFlagBuildExperiencePromptFailureTelemetry
local FFlagBuildExperienceLibrary = SharedFlags.FFlagBuildExperienceLibrary
local FFlagBuildExperienceManageDevProduct = require(BuildExperience.Flags.FFlagBuildExperienceManageDevProduct)
local FFlagBuildExperienceManageGamePass = SharedFlags.FFlagBuildExperienceManageGamePass
local FFlagBuildExperienceManageSubscription = SharedFlags.FFlagBuildExperienceManageSubscription

local chatTypes = require(script.Parent.chatTypes)
local chatConstants = require(script.Parent.chatConstants)
local beginBuildModelSend = require(script.Parent.beginBuildModelSend)
local askUserController = require(script.Parent.askUserController)
local clientDataModelController = require(script.Parent.clientDataModelController)
local clientLogsController = require(script.Parent.clientLogsController)
local localToolOverlay = require(script.Parent.localToolOverlay)
local ftuxChipSelection = require(script.Parent.ftuxChipSelection)
local isWaitingOnUserInput = require(script.Parent.isWaitingOnUserInput)
local proposePlanController = require(script.Parent.proposePlanController)

local askManageDevProductController =
	if FFlagBuildExperienceManageDevProduct then require(script.Parent.askManageDevProductController) else nil

local v = FFlagBuildExperienceManageGamePass and FFlagBuildExperienceManageDevProduct

local askManageGamePassController = if v then require(script.Parent.askManageGamePassController) else nil

local v2 = FFlagBuildExperienceManageSubscription and FFlagBuildExperienceManageDevProduct
local v3 = v or v2

local askManageSubscriptionController = if v2 then require(script.Parent.askManageSubscriptionController) else nil

local unifiedMonetizationTool = require(script.Parent.unifiedMonetizationTool)
local createPromptLifecycleTelemetry = require(BuildExperience.Telemetry.createPromptLifecycleTelemetry)
local getAttachmentEventParameters = require(BuildExperience.Telemetry.getAttachmentEventParameters)
local FFlagBuildChatPromptAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatPromptAttachmentTelemetry)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local FFlagBuildExperienceHistoryPollTelemetry = SharedFlags.FFlagBuildExperienceHistoryPollTelemetry
local FFlagBuildExperienceChatOpenId = require(BuildExperience.Flags.FFlagBuildExperienceChatOpenId)

local FFlagBuildExperiencePaywallBlockTelemetry = require(BuildExperience.Flags.FFlagBuildExperiencePaywallBlockTelemetry)

local FFlagBuildExperiencePromptIsInExperienceTelemetry = require(BuildExperience.Flags.FFlagBuildExperiencePromptIsInExperienceTelemetry)

local StudioAskUserTool = CreatorAgentChat.StudioAskUserTool
local StudioClientDataModelTools = CreatorAgentChat.StudioClientDataModelTools
local StudioClientLogsTool = CreatorAgentChat.StudioClientLogsTool
local StudioProposePlanTool = CreatorAgentChat.StudioProposePlanTool
local StudioManageDevProductTool = CreatorAgentChat.StudioManageDevProductTool
local StudioManageGamePassTool = CreatorAgentChat.StudioManageGamePassTool
local StudioManageSubscriptionTool = CreatorAgentChat.StudioManageSubscriptionTool
local Debug = CreatorAgentChat.debug
local TurnStateReducer = CreatorAgentChat.TurnStateReducer

local ErrorCodes = CreatorAgentChat.ErrorCodes

local Forbidden = ErrorCodes.Forbidden
local byError = {
	FreeTrialExhausted = "FreeTrialExhausted",
	DailyLimitReached = "DailyLimitReached",
	InsufficientRobuxBalance = "InsufficientRobuxBalance",
}

local byErrorCode = {
	[ErrorCodes.InvalidParams] = LocalizationStrings.CHAT_ERROR_INVALID_PARAMS,
	[ErrorCodes.Unauthorized] = LocalizationStrings.CHAT_ERROR_UNAUTHORIZED,
	[ErrorCodes.Forbidden] = LocalizationStrings.CHAT_ERROR_FORBIDDEN,
	[ErrorCodes.NotFound] = LocalizationStrings.CHAT_ERROR_NOT_FOUND,
	[ErrorCodes.Conflict] = LocalizationStrings.CHAT_ERROR_CONFLICT,
	[ErrorCodes.Gone] = LocalizationStrings.CHAT_ERROR_GONE,
	[ErrorCodes.UpstreamUnavailable] = LocalizationStrings.CHAT_ERROR_UPSTREAM_UNAVAILABLE,
	[ErrorCodes.InternalError] = LocalizationStrings.CHAT_ERROR_INTERNAL,
	[ErrorCodes.OutOfCredits] = LocalizationStrings.CHAT_ERROR_OUT_OF_CREDITS,
}

local function getPromptFailureComposerError(data) -- 3 equivalent calls inferred from this helper
	if data.isContentPolicy then
		return LocalizationStrings.CHAT_POLICY_REJECTION
	end
	if data.setupStage == "missing_project" then
		return LocalizationStrings.CHAT_MISSING_PROJECT
	end
	if data.errorCode ~= nil then
		local entry = byErrorCode[data.errorCode]
		if entry ~= nil then
			return entry
		end
	end
	return LocalizationStrings.CHAT_DEFAULT_FAILURE
end

local function getToolResultFailureComposerError(errorCode: number?)
	return getPromptFailureComposerError({ -- inferred equivalent call
		errorCode = errorCode,
		outOfCreditsReason = nil,
		isContentPolicy = errorCode == Forbidden,
		setupStage = nil,
	})
end

local function getOutOfCreditsReason(err: string?) -- 1 equivalent call inferred from this helper
	if err == nil then
		return nil
	end
	return byError[err]
end

local function parseQueueConflictReason(errorCode: number?, err: string?) -- 1 equivalent call inferred from this helper
	if errorCode ~= ErrorCodes.Conflict and errorCode ~= ErrorCodes.Forbidden or err == nil then
		return nil
	end
	return string.match(err, "^queued prompt refused: ([%w_]+)$")
end

local function resolvePromptFailure(data, data2)
	if data == nil then
		if data2 == nil then
			return nil
		end
		return {
			errorCode = data2.errorCode,
			outOfCreditsReason = nil,
			isContentPolicy = false,
			setupStage = data2.stage,
			requestFailure = if FFlagBuildExperiencePromptFailureTelemetry then data2.requestFailure else nil,
			fundingReason = if FFlagBuildExperiencePaywallBlockTelemetry then data2.fundingReason else nil,
			fundingDetails = if FFlagBuildExperiencePaywallBlockTelemetry then data2.fundingDetails else nil,
		}
	end
	if data.status ~= "failed" then
		return nil
	end

	local queueConflictReason
	if FFlagBuildExperiencePromptQueue then
		queueConflictReason = parseQueueConflictReason(data.errorCode, data.error) -- inferred equivalent call
	end

	return {
		errorCode = data.errorCode,
		outOfCreditsReason = if data.errorCode == ErrorCodes.OutOfCredits
			then (if FFlagBuildExperienceModelPicker then data.fundingReason else nil) or getOutOfCreditsReason(data.error) -- inferred equivalent call
			else nil,

		isContentPolicy = data.errorCode == Forbidden and queueConflictReason == nil,
		queueConflictReason = queueConflictReason,
		requestFailure = if FFlagBuildExperiencePromptFailureTelemetry then data.requestFailure else nil,
		fundingDetails = if FFlagBuildExperiencePaywallBlockTelemetry then data.fundingDetails else nil,
	}
end

local function addFundingTelemetryParameters(
	failureTelemetryParameters,
	modelTier: string?,
	requiredRobux: number?,
	availableRobux: number?
) -- 3 equivalent calls inferred from this helper
	if modelTier ~= nil then
		failureTelemetryParameters.modelTier = modelTier
	end
	if requiredRobux ~= nil then
		failureTelemetryParameters.requiredRobux = tostring(requiredRobux)
	end
	if availableRobux ~= nil then
		failureTelemetryParameters.availableRobux = tostring(availableRobux)
	end
end

local function getPromptFailureTelemetryParameters(promptFailure)
	local promptFailureTelemetryParameters = {
		isContentPolicy = tostring(promptFailure.isContentPolicy),
	}
	if promptFailure.errorCode ~= nil then
		promptFailureTelemetryParameters.errorCode = tostring(promptFailure.errorCode)
	end
	if promptFailure.outOfCreditsReason ~= nil then
		promptFailureTelemetryParameters.outOfCreditsReason = promptFailure.outOfCreditsReason
	elseif FFlagBuildExperiencePaywallBlockTelemetry and promptFailure.fundingReason ~= nil then
		promptFailureTelemetryParameters.outOfCreditsReason = promptFailure.fundingReason
	end
	if promptFailure.setupStage ~= nil then
		promptFailureTelemetryParameters.setupStage = promptFailure.setupStage
	end
	if FFlagBuildExperiencePaywallBlockTelemetry then
		local fundingDetails = promptFailure.fundingDetails
		if fundingDetails ~= nil then
			addFundingTelemetryParameters( -- inferred equivalent call
				promptFailureTelemetryParameters,
				fundingDetails.model,
				fundingDetails.requiredRobux,
				fundingDetails.availableRobux
			)
		end
	end

	return promptFailureTelemetryParameters
end

local function getAdmissionFailureTelemetryParameters(data, errorCopyKey: string, elapsedMs: number)
	local admissionFailureTelemetryParameters = {
		isContentPolicy = "false",
		admissionFailure = if data ~= nil then data.kind else "error",
		errorCopyKey = errorCopyKey,
		elapsedMs = tostring(elapsedMs),
		receivedResponse = "false",
		stalled = tostring(elapsedMs >= chatConstants.PROMPT_STALL_SECONDS * 1000),
	}
	if data == nil then
		admissionFailureTelemetryParameters.failureKind = CreatorAgentChat.RequestFailureKind.Unknown
		return admissionFailureTelemetryParameters
	end
	if data.errorCode ~= nil then
		admissionFailureTelemetryParameters.errorCode = tostring(data.errorCode)
	end
	if data.reason ~= nil then
		admissionFailureTelemetryParameters.outOfCreditsReason = data.reason
	end
	local blockDetails = data.blockDetails
	local setupError = data.setupError
	if blockDetails ~= nil then
		addFundingTelemetryParameters( -- inferred equivalent call
			admissionFailureTelemetryParameters,
			blockDetails.modelTier,
			blockDetails.requiredRobux,
			blockDetails.availableRobux
		)
	elseif setupError ~= nil and setupError.fundingDetails ~= nil then
		local fundingDetails = setupError.fundingDetails
		addFundingTelemetryParameters( -- inferred equivalent call
			admissionFailureTelemetryParameters,
			fundingDetails.model,
			fundingDetails.requiredRobux,
			fundingDetails.availableRobux
		)
	end
	if setupError ~= nil and setupError.stage ~= nil then
		admissionFailureTelemetryParameters.setupStage = setupError.stage
	end
	local requestFailure = if setupError ~= nil then setupError.requestFailure else nil
	if requestFailure ~= nil then
		admissionFailureTelemetryParameters.failureKind = requestFailure.kind
		if requestFailure.httpStatusCode ~= nil then
			admissionFailureTelemetryParameters.httpStatusCode = tostring(requestFailure.httpStatusCode)
		end
	elseif data.kind == "setup" or data.kind == "quota" then
		admissionFailureTelemetryParameters.failureKind = CreatorAgentChat.RequestFailureKind.Unknown
	end
	return admissionFailureTelemetryParameters
end

local function getHistoryPollDropTelemetryParameters(data) -- 2 equivalent calls inferred from this helper
	local historyPollDropTelemetryParameters = {
		pollTrigger = data.pollTrigger,
		appliedFromThisPoll = tostring(data.appliedFromThisPoll),
	}
	if data.priorSequenceId ~= nil then
		historyPollDropTelemetryParameters.priorSequenceId = tostring(data.priorSequenceId)
	end
	return historyPollDropTelemetryParameters
end

local function addPromptFailureTelemetryParameters(promptFailureTelemetryParameters, promptFailure) -- 1 equivalent call inferred from this helper
	local requestFailure = promptFailure.requestFailure
	if requestFailure ~= nil then
		promptFailureTelemetryParameters.failureKind = requestFailure.kind
		if requestFailure.httpStatusCode ~= nil then
			promptFailureTelemetryParameters.httpStatusCode = tostring(requestFailure.httpStatusCode)
		end
	end

	promptFailureTelemetryParameters.errorCopyKey = getPromptFailureComposerError(promptFailure) -- inferred equivalent call
end

local function addLifecycleTelemetryParameters(failureTelemetryParameters, lifecycleParameters) -- 2 equivalent calls inferred from this helper
	for k, lifecycleParameter in lifecycleParameters do
		failureTelemetryParameters[k] = lifecycleParameter
	end
end

local function getAgentTurnFailureTelemetryParameters(data) -- 2 equivalent calls inferred from this helper
	local agentTurnFailureTelemetryParameters = { status = data.status }

	if data.stopReason ~= nil then
		agentTurnFailureTelemetryParameters.stopReason = data.stopReason
	end

	if data.errorCode ~= nil then
		agentTurnFailureTelemetryParameters.errorCode = tostring(data.errorCode)
	end

	return agentTurnFailureTelemetryParameters
end

local set = {
	agent_message = true,
	agent_message_chunk = true,
	tool_call_update = true,
	tool_call_content_chunk = true,
}

local set2 = {
	tool_call_update = true,
	tool_call_content_chunk = true,
}

local function trackPromptActivity(player, promptLifecycleTelemetry, getOptimisticLocalTools)
	local emptyTurnState = TurnStateReducer.createEmptyTurnState("", nil)
	local hasResponse = false
	local isWaitingOnUser = false
	local lastTurnHandle
	local fn

	local function reportActivity() -- 2 equivalent calls inferred from this helper
		promptLifecycleTelemetry.markActivity({
			hasResponse = hasResponse,
			isWaitingOnUser = isWaitingOnUser,
		})
	end

	local function onUpdate(p, sequenceNumber: number?)
		if set[p.sessionUpdate] == true then
			hasResponse = true
		end
		if set2[p.sessionUpdate] == true then
			emptyTurnState = TurnStateReducer.applySessionUpdate(emptyTurnState, p, { sequenceNumber = sequenceNumber })
			isWaitingOnUser = isWaitingOnUserInput(emptyTurnState, getOptimisticLocalTools(false).submittedToolCallIds)
		end
		reportActivity() -- inferred equivalent call
	end

	local effect = Signals.createEffect(function(p)
		local turnHandle = player.getTurnHandle(p)
		local submittedToolCallIds = getOptimisticLocalTools(p).submittedToolCallIds
		if turnHandle ~= nil and turnHandle ~= lastTurnHandle and turnHandle.onUpdate ~= nil then
			lastTurnHandle = turnHandle
			fn = turnHandle.onUpdate(onUpdate)
		end

		local waitingOnUserInput = isWaitingOnUserInput(emptyTurnState, submittedToolCallIds)
		if waitingOnUserInput ~= isWaitingOnUser then
			isWaitingOnUser = waitingOnUserInput
			reportActivity() -- inferred equivalent call
		end
	end)

	return function()
		effect()
		if fn ~= nil then
			fn()
			fn = nil
		end
	end
end

local function isAgentTurnFailure(p): boolean -- 2 equivalent calls inferred from this helper
	return p.status == "failed" or p.stopReason == "error"
end

local function formatSetupErrorMessage(setupError) -- 1 equivalent call inferred from this helper
	return getPromptFailureComposerError({ -- inferred equivalent call
		errorCode = setupError.errorCode,
		isContentPolicy = false,
		setupStage = setupError.stage,
	})
end

local function createLocalToolControllers(data, p, callback)
	local v4 = {}
	local result = localToolOverlay()
	local result2 = askUserController(data, v4, result, p)

	local result3 = proposePlanController(data, v4, result, p)

	local result4 = clientLogsController(data, v4, callback)

	local result5 = clientDataModelController(data, v4, callback)
	local v5 = if askManageDevProductController ~= nil
		then askManageDevProductController(
			data,
			v4,
			result,
			p,
			unifiedMonetizationTool.toolsByKind.developerProduct
		)
		else nil

	local list = {}
	if v then
		table.insert(list, askManageGamePassController(data, v4, result, p))
	end

	if v2 then
		table.insert(list, askManageSubscriptionController(data, v4, result, p))
	end

	return {
		getOptimisticLocalTools = result.getOptimisticLocalTools,
		getLocalToolActions = result.getLocalToolActions,
		hasDisplayedAnswerStack = result2.hasDisplayedAnswerStack,
		syncFromTurnState = function(p)
			result2.syncAnswerStack(p)
			result3.syncPlanProposal(p)
			result4.syncClientLogsRequest(p)
			result5.syncClientDataModelRequests(p)
			if v5 ~= nil then
				v5.syncManageDevProductRequests(p)
			end
			if v3 then
				for _, item in list do
					item.syncRequests(p)
				end
			end
		end,
		trySubmitComposerText = function(p: string)
			if v3 then
				if
					result2.trySubmitComposerText(p)
					or result3.trySubmitComposerText(p)
					or v5 ~= nil and v5.trySubmitComposerText(p)
				then
					return true
				end
				for _, item in list do
					if item.trySubmitComposerText(p) then
						return true
					end
				end
				return false
			end
			return result2.trySubmitComposerText(p)
				or result3.trySubmitComposerText(p)
				or v5 ~= nil and v5.trySubmitComposerText(p)
		end,

		trySubmitAnswerText = result2.trySubmitAnswerText,
		stopPending = function()
			result2.stopPendingAnswer()
			result3.stopPendingPlan()
			result5.revokePending()
			if v5 ~= nil then
				v5.stopPending()
			end
			if v3 then
				for _, item in list do
					item.stopPending()
				end
			end
		end,
	}
end

local function createLiveAssistantTurn(
	data,
	prompt,
	callback,
	p,
	callback2,
	callback3,
	callback4,
	sendConfiguration,
	expectedSessionId: string?,
	isCancelled,
	p2,
	data2,
	p3
)
	local localToolControllers = createLocalToolControllers(data, p, callback2)
	local universeId = data.universeId

	local chatOpenId = if FFlagBuildExperienceChatOpenId
		then CreatorAgentChat.chatOpenTelemetry.getChatOpenIdForUniverse(universeId)
		else nil

	local localTools = {
		StudioAskUserTool.LOCAL_TOOL_DEFINITION,
		StudioProposePlanTool.LOCAL_TOOL_DEFINITION,
		StudioClientLogsTool.LOCAL_TOOL_DEFINITION,
	}
	table.insert(localTools, StudioClientDataModelTools.SEARCH_LOCAL_TOOL_DEFINITION)
	table.insert(localTools, StudioClientDataModelTools.INSPECT_LOCAL_TOOL_DEFINITION)
	if unifiedMonetizationTool.localToolDefinition ~= nil then
		table.insert(localTools, unifiedMonetizationTool.localToolDefinition)
	else
		if FFlagBuildExperienceManageDevProduct then
			table.insert(localTools, StudioManageDevProductTool.LOCAL_TOOL_DEFINITION)
		end
		if v then
			table.insert(localTools, StudioManageGamePassTool.LOCAL_TOOL_DEFINITION)
		end
		if v2 then
			table.insert(localTools, StudioManageSubscriptionTool.LOCAL_TOOL_DEFINITION)
		end
	end

	local promptMeta = {
		_roblox = {
			application = "build-on-mobile",
			localTools = localTools,
			providerConfig = { universeId = universeId },
			ftux = if FFlagSendTemplateContextWithPrompt then p2 else nil,
		},
	}

	if
		FFlagBuildExperiencePromptQueue
		and data2 ~= nil
		and data2.queueMarker == true
		and data.getQueueCapability ~= nil
		and CreatorAgentChat.ServerQueue.serverQueueMode.isActive(data.getQueueCapability(false), false)
	then
		promptMeta._roblox.queue = CreatorAgentChat.ServerQueue.QUEUE_CLIENT_MARKER
		if data2 ~= nil and data2.queueClaimId ~= nil then
			promptMeta._roblox.queueClaim = { claimId = data2.queueClaimId }
		end
	end

	local promptLifecycleTelemetry = if FFlagBuildExperiencePromptFailureTelemetry
		then createPromptLifecycleTelemetry(function()
			return {
				universeId = universeId,
				placeId = data.placeId,
				conversationId = data.getCasSessionId(),
				chatOpenId = chatOpenId,
			}
		end, if FFlagBuildChatPromptAttachmentTelemetry then p3 else nil)
		else nil

	local function onDroppedChatMessage(messageId: number, data3)
		local v = {
			universeId = universeId,
			placeId = data.placeId,
			conversationId = data.getCasSessionId(),
			chatOpenId = chatOpenId,
			messageId = messageId,
		}
		sendBuildExperienceEvent(
			"DROPPED_CHAT_MESSAGE",
			v,
			if FFlagBuildExperienceHistoryPollTelemetry and data3 ~= nil then getHistoryPollDropTelemetryParameters(data3) else nil -- inferred equivalent call
		)
	end

	local flag = false
	local function handleReceived(turnId: number?)
		if not flag then
			local v = {
				universeId = universeId,
				placeId = data.placeId,
				conversationId = data.getCasSessionId(),
				chatOpenId = chatOpenId,
				turnId = turnId,
			}
			local v4

			if FFlagBuildExperiencePromptIsInExperienceTelemetry then
				v4 = { isInExperience = game.GameId == 0 and "false" or "true" }
			else
				v4 = nil
			end

			sendBuildExperienceEvent("SEND_PROMPT_RECIEVED", v, v4)
		end

		if callback3 ~= nil then
			callback3(turnId)
		end
	end

	local onAccepted = if FFlagBuildExperienceLibrary and callback4 ~= nil
		then function()
			flag = true

			local v = {
				universeId = universeId,
				placeId = data.placeId,
				conversationId = data.getCasSessionId(),
				chatOpenId = chatOpenId,
			}
			local v4

			if FFlagBuildExperiencePromptIsInExperienceTelemetry then
				v4 = { isInExperience = game.GameId == 0 and "false" or "true" }
			else
				v4 = nil
			end

			sendBuildExperienceEvent("SEND_PROMPT_RECIEVED", v, v4)

			callback4()
		end
		else nil

	local result
	local fn

	local function finishPromptTelemetry(promptLifecycleTelemetry) -- 2 equivalent calls inferred from this helper
		if fn ~= nil then
			fn()
			fn = nil
		end

		promptLifecycleTelemetry.finish()
	end

	local function completeTurn(data3)
		local promptFailure = resolvePromptFailure(data3, result.getSetupError(false))
		if promptFailure ~= nil then
			Debug.log("info", "prompt send failed", {
				errorCode = promptFailure.errorCode,
				isContentPolicy = promptFailure.isContentPolicy,
				setupStage = promptFailure.setupStage,
				universeId = universeId,
				placeId = data.placeId,
			})

			local promptFailureTelemetryParameters = getPromptFailureTelemetryParameters(promptFailure)
			if FFlagBuildExperiencePromptFailureTelemetry and promptLifecycleTelemetry ~= nil then
				addPromptFailureTelemetryParameters(promptFailureTelemetryParameters, promptFailure) -- inferred equivalent call
				addLifecycleTelemetryParameters( -- inferred equivalent call
					promptFailureTelemetryParameters,
					promptLifecycleTelemetry.getLifecycleParameters()
				)
			end
			if FFlagBuildExperiencePromptIsInExperienceTelemetry then
				promptFailureTelemetryParameters.isInExperience = game.GameId == 0 and "false" or "true"
			end

			sendBuildExperienceEvent("SEND_PROMPT_FAILED", {
				universeId = universeId,
				placeId = data.placeId,
				conversationId = data.getCasSessionId(),
				chatOpenId = chatOpenId,
			}, promptFailureTelemetryParameters)
		elseif
			FFlagBuildExperiencePromptFailureTelemetry
			and promptLifecycleTelemetry ~= nil
			and data3 ~= nil
			and isAgentTurnFailure(data3) -- inferred equivalent call
		then
			local agentTurnFailureTelemetryParameters = getAgentTurnFailureTelemetryParameters(data3) -- inferred equivalent call
			addLifecycleTelemetryParameters( -- inferred equivalent call
				agentTurnFailureTelemetryParameters,
				promptLifecycleTelemetry.getLifecycleParameters()
			)
			if FFlagBuildExperiencePromptIsInExperienceTelemetry then
				agentTurnFailureTelemetryParameters.isInExperience = game.GameId == 0 and "false" or "true"
			end

			sendBuildExperienceEvent("AGENT_TURN_FAILED", {
				universeId = universeId,
				placeId = data.placeId,
				conversationId = data.getCasSessionId(),
				chatOpenId = chatOpenId,
			}, agentTurnFailureTelemetryParameters)
		end

		if FFlagBuildExperiencePromptFailureTelemetry and promptLifecycleTelemetry ~= nil then
			finishPromptTelemetry(promptLifecycleTelemetry) -- inferred equivalent call
		end

		if FFlagBuildExperiencePromptQueue and data2 ~= nil and data2.onCompleted ~= nil then
			data2.onCompleted(data3, promptFailure)
		end
		callback(promptFailure)
	end

	local state = {
		prompt = prompt,
		promptMeta = promptMeta,
		onDroppedChatMessage = onDroppedChatMessage,
		onReceived = handleReceived,
		onAccepted = onAccepted,
		onCompleted = completeTurn,
	}
	if FFlagBuildExperienceModelPicker then
		state.sendConfiguration = sendConfiguration
		state.expectedSessionId = expectedSessionId
		state.isCancelled = isCancelled
	end
	result = data.sendPrompt(state)

	local function getSetupErrorText(p)
		local setupError = result.getSetupError(p)
		if setupError ~= nil then
			return formatSetupErrorMessage(setupError) -- inferred equivalent call
		end
		return nil
	end

	local function start()
		if FFlagBuildExperiencePromptFailureTelemetry and promptLifecycleTelemetry ~= nil then
			promptLifecycleTelemetry.start()
			if fn == nil then
				fn = trackPromptActivity(result, promptLifecycleTelemetry, localToolControllers.getOptimisticLocalTools)
			end
		end

		result.start()
	end

	local function stop()
		localToolControllers.stopPending()
		result.stop()
	end

	return {
		getOptimisticLocalTools = localToolControllers.getOptimisticLocalTools,
		getLocalToolActions = localToolControllers.getLocalToolActions,
		getSetupErrorText = getSetupErrorText,
		start = start,
		stop = stop,
		reportUserStop = if FFlagBuildExperiencePromptFailureTelemetry and promptLifecycleTelemetry ~= nil
			then promptLifecycleTelemetry.reportUserStop
			else nil,

		hasPromptGoneOut = if FFlagBuildExperiencePromptQueue
			then function(): boolean
				return result.getTurnHandle(false) ~= nil
			end
			else nil,

		detach = if FFlagBuildExperiencePromptFailureTelemetry and promptLifecycleTelemetry ~= nil
			then function()
				localToolControllers.stopPending()
				finishPromptTelemetry(promptLifecycleTelemetry) -- inferred equivalent call
			end
			else localToolControllers.stopPending,
		syncFromTurnState = localToolControllers.syncFromTurnState,
		trySubmitComposerText = localToolControllers.trySubmitComposerText,
		trySubmitAnswerText = localToolControllers.trySubmitAnswerText,
	}
end

local function createResumedAssistantTurn(data, p, callback, afterSequenceId: number?, p2, callback2)
	local localToolControllers = createLocalToolControllers(data, p2, callback2)

	local chatOpenId = if FFlagBuildExperienceChatOpenId
		then CreatorAgentChat.chatOpenTelemetry.getChatOpenIdForUniverse(data.universeId)
		else nil

	local signal = Signals.createSignal(nil)
	local function getSetupErrorText(p)
		return signal(p)
	end

	local done = false
	local flag = false
	local fn
	local effect

	local function cleanupObservers() -- 3 equivalent calls inferred from this helper
		if effect ~= nil then
			effect()
			effect = nil
		end
		if fn ~= nil then
			fn()
			fn = nil
		end
	end

	local function finish()
		if flag then
			return
		end
		flag = true
		cleanupObservers() -- inferred equivalent call
		if FFlagBuildExperiencePromptFailureTelemetry then
			local state = p.state(false)
			if isAgentTurnFailure(state) and state.requestId == nil then -- inferred equivalent call
				local agentTurnFailureTelemetryParameters = getAgentTurnFailureTelemetryParameters(state) -- inferred equivalent call
				agentTurnFailureTelemetryParameters.isResumedTurn = "true"
				if FFlagBuildExperiencePromptIsInExperienceTelemetry then
					agentTurnFailureTelemetryParameters.isInExperience = game.GameId == 0 and "false" or "true"
				end

				sendBuildExperienceEvent("AGENT_TURN_FAILED", {
					universeId = data.universeId,
					placeId = data.placeId,
					conversationId = data.getCasSessionId(),
					chatOpenId = chatOpenId,
				}, agentTurnFailureTelemetryParameters)
			end
		end

		callback(if FFlagBuildExperienceModelPicker then resolvePromptFailure(p.state(false), nil) else nil)
	end

	local done2 = false

	local reportUserStop = if FFlagBuildExperiencePromptFailureTelemetry
		then function()
			if flag or done2 then
				return
			end

			done2 = true

			sendBuildExperienceEvent("SEND_PROMPT_STOPPED", {
				universeId = data.universeId,
				placeId = data.placeId,
				conversationId = data.getCasSessionId(),
				chatOpenId = chatOpenId,
			}, {
				isResumedTurn = "true",
				isInExperience = if FFlagBuildExperiencePromptIsInExperienceTelemetry
					then game.GameId == 0 and "false" or "true"
					else nil,
			})
		end
		else nil

	local function start()
		if done then
			return
		end
		done = true
		local v = {
			onDroppedChatMessage = function(messageId: number, data2)
				local v = {
					universeId = data.universeId,
					placeId = data.placeId,
					conversationId = data.getCasSessionId(),
					chatOpenId = chatOpenId,
					messageId = messageId,
				}
				sendBuildExperienceEvent(
					"DROPPED_CHAT_MESSAGE",
					v,
					if FFlagBuildExperienceHistoryPollTelemetry and data2 ~= nil then getHistoryPollDropTelemetryParameters(data2) else nil -- inferred equivalent call
				)
			end,
		}
		if afterSequenceId ~= nil then
			v.afterSequenceId = afterSequenceId
		end
		fn = data.startPollingActiveTurn(v)

		effect = Signals.createEffect(function(p3)
			if p.state(p3).isDone then
				finish()
			end
		end)
	end

	return {
		getOptimisticLocalTools = localToolControllers.getOptimisticLocalTools,
		getLocalToolActions = localToolControllers.getLocalToolActions,
		getSetupErrorText = getSetupErrorText,
		start = start,
		stop = function()
			if FFlagBuildExperienceModelPicker then
				localToolControllers.stopPending()
				p.cancel()
				return
			end
			flag = true
			cleanupObservers() -- inferred equivalent call
			localToolControllers.stopPending()
			p.cancel()
		end,
		reportUserStop = reportUserStop,
		detach = function()
			flag = true
			cleanupObservers() -- inferred equivalent call
			localToolControllers.stopPending()
		end,
		syncFromTurnState = localToolControllers.syncFromTurnState,
		trySubmitComposerText = localToolControllers.trySubmitComposerText,
		trySubmitAnswerText = localToolControllers.trySubmitAnswerText,
	}
end

return {
	createLiveAssistantTurn = createLiveAssistantTurn,
	createResumedAssistantTurn = createResumedAssistantTurn,
	getPromptFailureComposerError = getPromptFailureComposerError,
	parseQueueConflictReason = parseQueueConflictReason,
	getToolResultFailureComposerError = getToolResultFailureComposerError,
	getAdmissionFailureTelemetryParameters = getAdmissionFailureTelemetryParameters,
}