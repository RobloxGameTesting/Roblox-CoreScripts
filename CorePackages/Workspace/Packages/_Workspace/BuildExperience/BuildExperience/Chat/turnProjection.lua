local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local chatTypes = require(script.Parent.chatTypes)
local turnDisplay = require(script.Parent.turnDisplay)
local FFlagBuildExperienceManageDevProduct = require(BuildExperience.Flags.FFlagBuildExperienceManageDevProduct)
local FFlagBuildAgentAdCampaignCard = require(BuildExperience.Flags.FFlagBuildAgentAdCampaignCard)
local FFlagBuildExperienceToolDisplaySummary = require(BuildExperience.Flags.FFlagBuildExperienceToolDisplaySummary)
local getToolDisplaySummary = require(script.Parent.toolDisplaySummary).getToolDisplaySummary
local FFlagBuildExperienceStepList = require(BuildExperience.Flags.FFlagBuildExperienceStepList)
local stepSentences = if FFlagBuildExperienceStepList then require(script.Parent.stepSentences) else nil
local localToolSteps = if FFlagBuildExperienceStepList then require(script.Parent.localToolSteps) else nil
local devProductCall = if FFlagBuildExperienceStepList then require(script.Parent.devProductCall) else nil
local FFlagBuildExperienceThoughtStatus = CreatorAgentChat.FFlagBuildExperienceThoughtStatus
local getThoughtHeading = require(script.Parent.thoughtHeading).getThoughtHeading
local splitThought = require(script.Parent.thoughtHeading).splitThought

local PublishToolUtils = CreatorAgentChat.PublishToolUtils

local adCampaignEligibilityTool =
	if FFlagBuildAgentAdCampaignCard then require(BuildExperience.Chat.adCampaignEligibilityTool) else nil

local StudioAskUserTool = CreatorAgentChat.StudioAskUserTool
local StudioProposePlanTool = CreatorAgentChat.StudioProposePlanTool

local ASSISTANT_STOPPED_TEXT = turnDisplay.ASSISTANT_STOPPED_TEXT
local countToolCalls = turnDisplay.countToolCalls
local getAskUserActivityLabel = turnDisplay.getAskUserActivityLabel
local getLocalToolWaitSeconds = turnDisplay.getLocalToolWaitSeconds
local getSummaryToolActivity = turnDisplay.getSummaryToolActivity

local v = {
	submittedToolCallIds = {},
	askUserByToolCallId = {},
	planByToolCallId = {},
	devProductByToolCallId = {},
}

local function contentBlocksToText(items): string
	local texts = {}
	for _, item in items do
		if item.type == "text" and typeof(item.text) == "string" then
			table.insert(texts, item.text)
		end
	end
	return table.concat(texts)
end

local function getAssistantMessageTexts(p)
	local assistantMessageTexts = {}
	for _, key in p.assistantMessageOrder do
		local assistantMessage = p.assistantMessages[key]
		if assistantMessage ~= nil then
			local assistantMessageText = contentBlocksToText(assistantMessage)
			if assistantMessageText ~= "" then
				table.insert(assistantMessageTexts, assistantMessageText)
			end
		end
	end
	return assistantMessageTexts
end

local function getFinalAssistantMessageText(p)
	local assistantMessageTexts = getAssistantMessageTexts(p)
	return assistantMessageTexts[#assistantMessageTexts]
end

local function makeTurnKey(data, data2) -- 1 equivalent call inferred from this helper
	if data2.turnKey ~= nil then
		return data2.turnKey
	end

	local sessionId = data2.sessionId or (if data ~= nil then data.sessionId else "pending-session")
	local sequenceId
	if data2.turnFeedbackIds ~= nil and typeof(data2.turnFeedbackIds) ~= "function" then
		sequenceId = data2.turnFeedbackIds.sequenceId
	end

	return if sequenceId ~= nil then `{sessionId}:{sequenceId}` else sessionId
end

local function makeSegmentKey(p: string, ...): string
	local texts = { p }
	for _, v in { ... } do
		table.insert(texts, tostring(v))
	end
	return table.concat(texts, ":")
end

local function getSortedActivitySlotIndexes(data) -- 2 equivalent calls inferred from this helper
	local sortedActivitySlotIndexes = {}
	for sortedActivitySlotIndex in data.activitySlots do
		table.insert(sortedActivitySlotIndexes, sortedActivitySlotIndex)
	end
	table.sort(sortedActivitySlotIndexes)
	return sortedActivitySlotIndexes
end

local function makeTurnActivityItem(data, activitySlot)
	if FFlagBuildExperienceThoughtStatus and activitySlot.kind == "thought" then
		return { kind = "thought", text = activitySlot.text }
	elseif activitySlot.kind == "tool_call" then
		local toolCall = data.toolCalls[activitySlot.toolCallId]
		return {
			kind = "tool_call",
			toolCallId = activitySlot.toolCallId,
			title = if toolCall then toolCall.title else nil,
			status = if toolCall then toolCall.status else nil,
			displaySummary = if FFlagBuildExperienceToolDisplaySummary and toolCall
				then getToolDisplaySummary(toolCall.title, toolCall.rawInput)
				else nil,
		}
	end

	return nil
end

local function makeAgentMessageSegment(segmentKey: string, text: string, isError: boolean?, errorCode: number?) -- 5 equivalent calls inferred from this helper
	if text == "" then
		return nil
	end
	return {
		kind = "agent_message",
		key = segmentKey,
		text = text,
		isError = isError,
		errorCode = errorCode,
	}
end

local function hasHeadedThought(activityItems): boolean
	for _, activityItem in activityItems do
		if activityItem.kind == "thought" and splitThought(activityItem.text).title ~= nil then
			return true
		end
	end
	return false
end

local function makeCompletedActivitySummary(activityItems, segmentKey: string, flag: boolean, localToolSteps)
	if #activityItems == 0 then
		return nil
	end

	if
		FFlagBuildExperienceThoughtStatus
		and countToolCalls(activityItems) == 0
		and (not FFlagBuildExperienceStepList or not hasHeadedThought(activityItems))
	then
		return nil
	end

	return {
		kind = "activity_summary",
		key = segmentKey,
		summaryKind = "completed",
		summaryToolActivity = getSummaryToolActivity(activityItems, "completed"),

		activityItems = activityItems,
		actionCount = countToolCalls(activityItems),

		isLoading = FFlagBuildExperienceStepList and flag,
		localToolSteps = localToolSteps,
	}
end

local function getLatestThoughtHeading(turnActivityItems)
	for i = #turnActivityItems, 1, -1 do
		local turnActivityItem = turnActivityItems[i]
		if turnActivityItem.kind == "thought" then
			return getThoughtHeading(turnActivityItem.text)
		end
	end
	return nil
end

local function getRunningThoughtHeading(turnActivityItems, localToolSteps)
	for i = #turnActivityItems, 1, -1 do
		local turnActivityItem = turnActivityItems[i]
		if turnActivityItem.kind == "tool_call" then
			if localToolSteps ~= nil and localToolSteps[turnActivityItem.toolCallId] ~= nil then
				return nil
			end
			if not stepSentences.isActiveCall(turnActivityItem) then
				return nil
			end
		elseif turnActivityItem.kind == "thought" then
			local title = splitThought(turnActivityItem.text).title
			if title ~= nil then
				return title
			end
		end
	end
	return nil
end

local function getItemsNamingTheHeader(activityItems, localToolSteps)
	if localToolSteps == nil then
		return activityItems
	end
	local activityItems2 = {}
	for _, activityItem in activityItems do
		local localToolStep = if activityItem.kind == "tool_call" then localToolSteps[activityItem.toolCallId] else nil
		if localToolStep == nil or localToolStep.isWaiting then
			table.insert(activityItems2, activityItem)
		end
	end
	return activityItems2
end

local function makeActiveActivitySummary(
	activityItems,
	isLoading: boolean,
	segmentKey: string,
	p: string?,
	isWaitingForLocalTool: boolean?,
	p2: string?,
	localToolSteps,
	flag: boolean?
)
	if #activityItems == 0 and not isLoading then
		return nil
	end

	local hasItemsNamingTheHeader = FFlagBuildExperienceStepList
		and #getItemsNamingTheHeader(activityItems, localToolSteps) > 0
	if hasItemsNamingTheHeader and isWaitingForLocalTool ~= true then
		p = nil
	end

	local summaryToolActivity
	if p == nil then
		summaryToolActivity = getSummaryToolActivity(
			if FFlagBuildExperienceStepList then getItemsNamingTheHeader(activityItems, localToolSteps) else activityItems,
			"active"
		)
	end
	local label = p

	local hasDisplaySummary = FFlagBuildExperienceToolDisplaySummary
		and summaryToolActivity ~= nil
		and summaryToolActivity.kind == "tool_call"
		and summaryToolActivity.displaySummary ~= nil
	if FFlagBuildExperienceThoughtStatus and label == nil and p2 ~= nil and not hasDisplaySummary then
		label = p2
		summaryToolActivity = nil
	end
	if label == nil and summaryToolActivity == nil then
		label = LocalizationStrings.CHAT_ASSISTANT_LOADING
	end
	return {
		kind = "activity_summary",
		key = segmentKey,
		summaryKind = "active",
		label = label,
		summaryToolActivity = summaryToolActivity,
		activityItems = activityItems,
		isLoading = isLoading,
		isWaitingForLocalTool = isWaitingForLocalTool,
		localToolSteps = localToolSteps,
		hasLabelOverride =
			if FFlagBuildExperienceStepList then p ~= nil or flag == true and not hasItemsNamingTheHeader else nil,

		ignoresEarlierSteps = if FFlagBuildExperienceStepList then flag else nil,
	}
end

local function countActionsInSegments(segments)
	local sum = 0
	for _, segment in segments do
		if segment.kind == "activity_summary" then
			sum += segment.actionCount or countToolCalls(segment.activityItems)
		end
	end
	return sum
end

local function getAnsweredPromptsByToolCallId(data)
	local answeredPrompts = {}
	for _, v in StudioAskUserTool.getAnsweredPromptsFromTurnState(data) do
		if v.toolCallId ~= nil then
			local toolCallId = v.toolCallId
			if answeredPrompts[toolCallId] == nil then
				answeredPrompts[toolCallId] = {}
			end
			table.insert(answeredPrompts[toolCallId], v)
		end
	end
	return answeredPrompts
end

local function getCompletedPlansByToolCallId(data)
	local completedPlansByToolCallId = {}
	for _, completedPlan in StudioProposePlanTool.getCompletedPlansFromTurnState(data) do
		if completedPlan.toolCallId ~= nil then
			completedPlansByToolCallId[completedPlan.toolCallId] = completedPlan
		end
	end
	return completedPlansByToolCallId
end

local function makeClientToolSegment(
	p: string,
	toolCallId: string,
	callOrder: number,
	currentIndex: number,
	isActive: boolean,
	answerStackPrompt,
	planProposal,
	devProductProposal
) -- 6 equivalent calls inferred from this helper
	return {
		kind = "client_tool",
		key = makeSegmentKey(p, "client-tool", toolCallId, currentIndex),
		toolCallId = toolCallId,
		callOrder = callOrder,
		isActive = isActive,
		answerStackPrompt = answerStackPrompt,
		planProposal = planProposal,
		devProductProposal = devProductProposal,
	}
end

local function makeAnswersSegment(p: string, toolCallId: string, answeredPrompts) -- 2 equivalent calls inferred from this helper
	local clientToolSegment = makeClientToolSegment(p, toolCallId, answeredPrompts[1].callOrder or 0, 1, false) -- inferred equivalent call
	clientToolSegment.answeredPrompts = answeredPrompts
	return clientToolSegment
end

local function projectAskUserSegments(data, userId: string, toolCallId: string, answeredPrompts, p)
	local toolCall = data.toolCalls[toolCallId]
	if toolCall == nil then
		return {}
	end

	local clientToolSegments = {}
	local answeredPrompt = answeredPrompts[toolCallId]
	if answeredPrompt ~= nil and #answeredPrompt > 0 then
		return { makeAnswersSegment(userId, toolCallId, answeredPrompt) } -- inferred equivalent call
	end

	local questionsFromToolCall = StudioAskUserTool.extractQuestionsFromToolCall(toolCall)
	local entry = p.askUserByToolCallId[toolCallId]
	if questionsFromToolCall == nil or entry == nil then
		return clientToolSegments
	end

	for currentIndex, question in questionsFromToolCall do
		local selection = entry.selections[currentIndex]
		local flag = currentIndex == entry.currentIndex and not p.submittedToolCallIds[toolCallId]
		if flag then
			table.insert(
				clientToolSegments,
				makeClientToolSegment(userId, toolCallId, entry.callOrder, currentIndex, true, { -- inferred equivalent call
					question = question,
					selectedOptionId = if selection ~= nil then selection.selectedOptionId else nil,
					customResponseText = if selection ~= nil then selection.customResponseText else nil,
					toolCallId = toolCallId,
					callOrder = entry.callOrder,
					isLastQuestion = currentIndex >= #questionsFromToolCall,
				})
			)
			break
		elseif selection == nil then
			break
		end
		table.insert(
			clientToolSegments,
			makeClientToolSegment(userId, toolCallId, entry.callOrder, currentIndex, false, { -- inferred equivalent call
				question = question,
				selectedOptionId = selection.selectedOptionId,
				customResponseText = selection.customResponseText,
				toolCallId = toolCallId,
				callOrder = entry.callOrder,
				isLastQuestion = currentIndex >= #questionsFromToolCall,
			})
		)
	end

	if p.submittedToolCallIds[toolCallId] and not entry.isSubmitting and #clientToolSegments > 0 then
		local answerStackPrompts = {}
		for _, clientToolSegment in clientToolSegments do
			table.insert(answerStackPrompts, clientToolSegment.answerStackPrompt)
		end

		return { makeAnswersSegment(userId, toolCallId, answerStackPrompts) } -- inferred equivalent call
	end

	return clientToolSegments
end

local function projectPlanSegments(data, p: string, toolCallId: string, completedPlans, p2)
	local toolCall = data.toolCalls[toolCallId]
	if toolCall == nil then
		return {}
	end

	local completedPlan = completedPlans[toolCallId]
	if completedPlan ~= nil then
		return {
			makeClientToolSegment(p, toolCallId, completedPlan.callOrder or 0, 1, false, nil, completedPlan), -- inferred equivalent call
		}
	end

	local entry = p2.planByToolCallId[toolCallId]
	local planFromToolCall = StudioProposePlanTool.extractPlanFromToolCall(toolCall)
	if planFromToolCall == nil or entry == nil then
		return {}
	end

	local planProposal = {
		title = planFromToolCall.title,
		isDefaultTitle = planFromToolCall.isDefaultTitle,
		textContent = planFromToolCall.textContent,
		summary = planFromToolCall.summary,
		toolCallId = toolCallId,
		callOrder = entry.callOrder,
		isAccepted = entry.isAccepted,
		feedbackText = entry.feedbackText,
	}
	local isActive = entry.isAccepted ~= true and entry.feedbackText == nil and not p2.submittedToolCallIds[toolCallId]
	return { makeClientToolSegment(p, toolCallId, entry.callOrder, 1, isActive, nil, planProposal) } -- inferred equivalent call
end

local function projectDevProductSegments(data, p: string, toolCallId: string, p2)
	local toolCall = data.toolCalls[toolCallId]
	if toolCall == nil then
		return {}
	end

	local devProductProposal = p2.devProductByToolCallId[toolCallId]
	if devProductProposal == nil then
		return {}
	end

	local isActive = devProductProposal.isApproved ~= true
		and devProductProposal.isRejected ~= true
		and not p2.submittedToolCallIds[toolCallId]
	return { makeClientToolSegment( -- inferred equivalent call
			p, toolCallId, devProductProposal.callOrder, 1, isActive, nil, nil, devProductProposal
		) }
end

local function projectLocalToolSegments(data, turnKey: string, toolCallId: string, answeredPrompts, completedPlans, p)
	local projectAskUserSegments2 = projectAskUserSegments(data, turnKey, toolCallId, answeredPrompts, p)
	if #projectAskUserSegments2 > 0 then
		return projectAskUserSegments2
	end

	local projectPlanSegments2 = projectPlanSegments(data, turnKey, toolCallId, completedPlans, p)
	if #projectPlanSegments2 > 0 then
		return projectPlanSegments2
	end
	if FFlagBuildExperienceManageDevProduct then
		return projectDevProductSegments(data, turnKey, toolCallId, p)
	end
	return {}
end

local function getActiveAskUserActivityLabel(data, toolCallId: string, p)
	local entry = p.askUserByToolCallId[toolCallId]
	local toolCall = data.toolCalls[toolCallId]
	if entry == nil or toolCall == nil then
		return nil
	end

	if p.submittedToolCallIds[toolCallId] then
		return LocalizationStrings.CHAT_ASSISTANT_LOADING
	end

	local questionsFromToolCall = StudioAskUserTool.extractQuestionsFromToolCall(toolCall)
	if questionsFromToolCall == nil then
		return nil
	end

	local entry2 = questionsFromToolCall[entry.currentIndex]
	local len = if entry2 ~= nil then #entry2.options else nil
	return getAskUserActivityLabel(#questionsFromToolCall, len)
end

local function isDevProductCall(toolCall) -- 1 equivalent call inferred from this helper
	return FFlagBuildExperienceStepList
		and FFlagBuildExperienceManageDevProduct
		and localToolSteps.getDevProductToolName(toolCall) ~= nil
end

local function getDevProductStep(toolCall, p, activeCall: boolean, flag: boolean)
	local fields = devProductCall.getFields(toolCall)

	if fields == nil and p == nil and toolCall.status == "completed" then
		return { isWaiting = false, isFailed = true }
	end
	return localToolSteps.fromDevProduct(fields, p, activeCall, flag)
end

local function projectWorkSegments(data, turnKey: string, p, flag: boolean)
	local result = {}
	local turnActivityItems = {}
	local activeAskUserActivityLabel
	local flag2 = false

	local v = if FFlagBuildExperienceStepList then {} else nil
	local v2 = if FFlagBuildExperienceStepList then {} else nil
	local v3
	local answeredPrompts = getAnsweredPromptsByToolCallId(data)
	local completedPlans = getCompletedPlansByToolCallId(data)

	local v4

	local function flushActivity(flag3: boolean, p: number?)
		local v5 = if FFlagBuildExperienceStepList then v4 else nil
		local segmentKey = makeSegmentKey(
			turnKey,
			(v5 ~= nil or not flag3) and "activity" or "activity-trailing",
			v5 or p or #result + 1
		)

		local localToolSteps
		if FFlagBuildExperienceStepList and v ~= nil and next(v) ~= nil then
			localToolSteps = v
		end

		local activitySummary
		if flag and flag3 then
			activitySummary = makeActiveActivitySummary(
				turnActivityItems,
				true,
				segmentKey,
				activeAskUserActivityLabel,
				flag2,
				if FFlagBuildExperienceStepList then getRunningThoughtHeading(turnActivityItems, localToolSteps) elseif FFlagBuildExperienceThoughtStatus then getLatestThoughtHeading(turnActivityItems) else nil,
				localToolSteps,
				v3
			)
		else
			activitySummary = makeCompletedActivitySummary(
				turnActivityItems,
				segmentKey,
				FFlagBuildExperienceStepList and flag,
				localToolSteps
			)
		end

		if activitySummary ~= nil then
			table.insert(result, activitySummary)
		end
		if FFlagBuildExperienceStepList and v2 ~= nil then
			for _, v6 in v2 do
				table.insert(result, v6)
			end
			v2 = {}
			v = {}
		end

		if
			FFlagBuildExperienceStepList
			and activitySummary ~= nil
			and #getItemsNamingTheHeader(turnActivityItems, localToolSteps) > 0
		then
			v3 = nil
		end
		turnActivityItems = {}
		v4 = nil
		activeAskUserActivityLabel = nil
		flag2 = false
	end

	local text = contentBlocksToText(data.pendingAgentMessageContent)
	local flag3 = false
	local function emitPendingAgentMessage()
		flag3 = true
		if text == "" then
			return
		end
		flushActivity(false, data.pendingAgentMessageSequenceIndex)
		local agentMessageSegment = makeAgentMessageSegment( -- inferred equivalent call
			if data.pendingAgentMessageSequenceIndex ~= nil then makeSegmentKey(
				turnKey,
				"agent-message",
				data.pendingAgentMessageSequenceIndex
			) else makeSegmentKey(turnKey, "pending-agent-message"),
			text
		)
		if agentMessageSegment ~= nil then
			table.insert(result, agentMessageSegment)
		end
	end

	for _, sortedActivitySlotIndex in getSortedActivitySlotIndexes(data) do -- inferred equivalent call
		local pendingAgentMessageSequenceIndex = data.pendingAgentMessageSequenceIndex

		if
			FFlagBuildExperienceThoughtStatus
			and not flag3
			and pendingAgentMessageSequenceIndex ~= nil
			and sortedActivitySlotIndex > pendingAgentMessageSequenceIndex
		then
			emitPendingAgentMessage()
		end

		local activitySlot = data.activitySlots[sortedActivitySlotIndex]
		if activitySlot.kind == "agent_message" then
			flushActivity(false, sortedActivitySlotIndex)

			local agentMessageSegment = makeAgentMessageSegment( -- inferred equivalent call
				makeSegmentKey(turnKey, "agent-message", sortedActivitySlotIndex),
				activitySlot.text
			)
			if agentMessageSegment ~= nil then
				table.insert(result, agentMessageSegment)
			end
		elseif FFlagBuildExperienceThoughtStatus and activitySlot.kind == "thought" then
			local turnActivityItem = makeTurnActivityItem(data, activitySlot)
			if turnActivityItem ~= nil then
				table.insert(turnActivityItems, turnActivityItem)
				v4 = v4 or sortedActivitySlotIndex
			end
		elseif activitySlot.kind == "tool_call" then
			local projectLocalToolSegments2 = projectLocalToolSegments(
				data,
				turnKey,
				activitySlot.toolCallId,
				answeredPrompts,
				completedPlans,
				p
			)
			local toolCall = if FFlagBuildExperienceStepList then data.toolCalls[activitySlot.toolCallId] else nil
			local devProductCall = isDevProductCall(toolCall) -- inferred equivalent call

			local v5 = FFlagBuildExperienceStepList
				and #projectLocalToolSegments2 == 0
				and (devProductCall or localToolSteps.getPromptToolName(toolCall) ~= nil)
			local turnActivityItem
			if FFlagBuildExperienceStepList and (v5 or #projectLocalToolSegments2 > 0) then
				turnActivityItem = makeTurnActivityItem(data, activitySlot)
			end

			if turnActivityItem ~= nil then
				local toolName
				if devProductCall then
					toolName = localToolSteps.getDevProductToolName(toolCall)
				else
					toolName = localToolSteps.getPromptToolName(toolCall)
				end
				if toolName ~= nil and turnActivityItem.kind == "tool_call" then
					turnActivityItem.title = toolName
				end
				table.insert(turnActivityItems, turnActivityItem)
				v4 = v4 or sortedActivitySlotIndex

				local v6 = v

				local v7
				if devProductCall then
					v7 = getDevProductStep(
						toolCall,
						projectLocalToolSegments2[1],
						flag and stepSentences.isActiveCall(turnActivityItem),
						p.submittedToolCallIds[activitySlot.toolCallId] == true
					)
				elseif #projectLocalToolSegments2 > 0 then
					v7 = localToolSteps.fromSegments(projectLocalToolSegments2)
				else
					v7 = { isWaiting = stepSentences.isActiveCall(turnActivityItem) }
				end

				v6[activitySlot.toolCallId] = v7

				if v7.isFailed == true and turnActivityItem.kind == "tool_call" then
					turnActivityItem.status = "failed"
				end

				local list = {}
				for _, projectLocalToolSegment in projectLocalToolSegments2 do
					if projectLocalToolSegment.isActive then
						flag2 = true
					end
					if localToolSteps.keepsCard(projectLocalToolSegment) then
						table.insert(if v7.isWaiting then v2 else list, projectLocalToolSegment)
					end
				end

				if flag then
					activeAskUserActivityLabel = getActiveAskUserActivityLabel(data, activitySlot.toolCallId, p)
					v3 = true
				end
				if #list > 0 then
					flushActivity(false, sortedActivitySlotIndex)
					for _, item in list do
						table.insert(result, item)
					end
				end
			elseif #projectLocalToolSegments2 > 0 then
				flushActivity(false, sortedActivitySlotIndex)
				for _, projectLocalToolSegment in projectLocalToolSegments2 do
					table.insert(result, projectLocalToolSegment)
					if projectLocalToolSegment.isActive then
						flag2 = true
					end
				end
				if flag then
					local turnActivityItem2 = makeTurnActivityItem(data, activitySlot)
					if turnActivityItem2 ~= nil then
						table.insert(turnActivityItems, turnActivityItem2)
					end

					activeAskUserActivityLabel = getActiveAskUserActivityLabel(data, activitySlot.toolCallId, p)
					if FFlagBuildExperienceStepList then
						v3 = true
					end
				end
			else
				local turnActivityItem2 = makeTurnActivityItem(data, activitySlot)
				if turnActivityItem2 ~= nil then
					table.insert(turnActivityItems, turnActivityItem2)
					v4 = v4 or sortedActivitySlotIndex
				end
			end
		end
	end

	if not FFlagBuildExperienceThoughtStatus or not flag3 then
		emitPendingAgentMessage()
	end

	flushActivity(true, nil)
	return result
end

local function makeTurnWorkSegment(
	turnKey: string,
	segments,
	eventMetaBySequenceId,
	startSequenceId: number?,
	endSequenceId: number?,
	localToolWaitSeconds: number?
) -- 1 equivalent call inferred from this helper
	if #segments == 0 then
		return nil
	end
	local actionCount = countActionsInSegments(segments)
	local CHAT_TURN_ACTIVITY
	local workedDurationSeconds
	if eventMetaBySequenceId ~= nil and startSequenceId ~= nil and endSequenceId ~= nil then
		local entry = eventMetaBySequenceId[startSequenceId]
		local entry2 = eventMetaBySequenceId[endSequenceId]
		local emittedTime = if entry ~= nil then entry.emittedTime else nil
		local emittedTime2 = if entry2 ~= nil then entry2.emittedTime else nil
		local dateTime
		if emittedTime ~= nil and emittedTime ~= "" then
			dateTime = DateTime.fromIsoDate(emittedTime)
		end

		local dateTime2
		if emittedTime2 ~= nil and emittedTime2 ~= "" then
			dateTime2 = DateTime.fromIsoDate(emittedTime2)
		end

		if dateTime ~= nil and dateTime2 ~= nil then
			local v = (dateTime2.UnixTimestampMillis - dateTime.UnixTimestampMillis) / 1000
			workedDurationSeconds = if localToolWaitSeconds ~= nil then math.max(0, v - localToolWaitSeconds) else v
		end
	end
	if workedDurationSeconds == nil and actionCount == 0 then
		CHAT_TURN_ACTIVITY = LocalizationStrings.CHAT_TURN_ACTIVITY
	end
	return {
		kind = "turn_work",
		key = makeSegmentKey(turnKey, "work"),
		label = CHAT_TURN_ACTIVITY,
		segments = segments,
		actionCount = actionCount,
		workedDurationSeconds = workedDurationSeconds,
	}
end

local function addTerminalAssistantMessageSegments(list, data, turnKey: string)
	for k, assistantMessageText in getAssistantMessageTexts(data) do
		local agentMessageSegment = makeAgentMessageSegment( -- inferred equivalent call
			makeSegmentKey(turnKey, "terminal-agent-message", k),
			assistantMessageText
		)
		if agentMessageSegment ~= nil then
			table.insert(list, agentMessageSegment)
		end
	end
end

local function addAgentAdCampaignCardSegments(list, data, turnKey: string)
	local toolCallIdSet = {}
	for _, sortedActivitySlotIndex in getSortedActivitySlotIndexes(data) do -- inferred equivalent call
		local activitySlot = data.activitySlots[sortedActivitySlotIndex]
		if activitySlot.kind ~= "tool_call" then
			continue
		end
		local toolCall = data.toolCalls[activitySlot.toolCallId]
		if
			not adCampaignEligibilityTool.isCompletedEligibilityToolCall(toolCall)
			or toolCallIdSet[toolCall.toolCallId]
		then
			continue
		end
		toolCallIdSet[toolCall.toolCallId] = true
		local completedEligibility = adCampaignEligibilityTool.decodeCompletedEligibility(toolCall)
		local cardOffers = adCampaignEligibilityTool.getCardOffers(completedEligibility)

		table.insert(list, {
			kind = "agent_ad_campaign_card",
			key = makeSegmentKey(turnKey, "ad-campaign", toolCall.toolCallId),
			toolCallId = toolCall.toolCallId,
			availableCreditsSnapshot =
				if completedEligibility ~= nil then completedEligibility.freeCreditsRemaining else 0,
			offers = cardOffers,
			shouldCheckCampaignStatus = completedEligibility == nil or cardOffers ~= nil,
		})
	end
end

local function projectTurnSegments(data, data2, p)
	local turnKey = makeTurnKey(data, data2) -- inferred equivalent call
	local list = {}
	local result = projectWorkSegments(data, turnKey, p, not data.isDone)
	local localToolWaitSeconds = getLocalToolWaitSeconds(data)
	local turnWorkSegment = makeTurnWorkSegment(
		turnKey,
		result,
		data.eventMetaBySequenceId,
		data2.startSequenceId,
		data2.endSequenceId,
		localToolWaitSeconds
	)
	if turnWorkSegment ~= nil then
		table.insert(list, turnWorkSegment)
	end

	addTerminalAssistantMessageSegments(list, data, turnKey)
	if FFlagBuildAgentAdCampaignCard then
		addAgentAdCampaignCardSegments(list, data, turnKey)
	end
	if data.status == "failed" or data.stopReason == "error" then
		local CHAT_ASSISTANT_RESPONSE_FAILED = LocalizationStrings.CHAT_ASSISTANT_RESPONSE_FAILED
		local errorCode = data.errorCode
		local agentMessageSegment = makeAgentMessageSegment( -- inferred equivalent call
			makeSegmentKey(turnKey, "failure"),
			CHAT_ASSISTANT_RESPONSE_FAILED,
			true,
			errorCode
		)
		if agentMessageSegment ~= nil then
			table.insert(list, agentMessageSegment)
		end
	elseif data.status == "cancelled" or data.stopReason == "cancelled" then
		local agentMessageSegment = makeAgentMessageSegment( -- inferred equivalent call
			makeSegmentKey(turnKey, "cancelled"),
			ASSISTANT_STOPPED_TEXT
		)
		if agentMessageSegment ~= nil then
			table.insert(list, agentMessageSegment)
		end
	end

	if data.isDone and PublishToolUtils.includesPublishPlaceTool(data) and data2.showPlaytestCta == true then
		table.insert(list, {
			kind = "playtest_cta",
			key = makeSegmentKey(turnKey, "playtest-cta"),
		})
	end

	return list
end

local function projectLoadingTurnSegments(data)
	local v

	if data ~= nil then
		if data.turnKey ~= nil then
			v = data.turnKey
		else
			local sessionId = data.sessionId or "pending-session"
			local sequenceId
			if data.turnFeedbackIds ~= nil and typeof(data.turnFeedbackIds) ~= "function" then
				sequenceId = data.turnFeedbackIds.sequenceId
			end

			v = if sequenceId ~= nil then `{sessionId}:{sequenceId}` else sessionId
		end
	else
		v = "loading"
	end
	local activeActivitySummary = makeActiveActivitySummary({}, true, makeSegmentKey(v, "activity-trailing"), nil)
	local activeActivitySummaries = {}
	if activeActivitySummary ~= nil then
		table.insert(activeActivitySummaries, activeActivitySummary)
	end
	local turnWorkSegment = makeTurnWorkSegment(v, activeActivitySummaries) -- inferred equivalent call
	return if turnWorkSegment ~= nil then { turnWorkSegment } else {}
end

local function projectSetupErrorSegments(text: string, data)
	local v

	if data ~= nil then
		if data.turnKey ~= nil then
			v = data.turnKey
		else
			local sessionId = data.sessionId or "pending-session"
			local sequenceId
			if data.turnFeedbackIds ~= nil and typeof(data.turnFeedbackIds) ~= "function" then
				sequenceId = data.turnFeedbackIds.sequenceId
			end

			v = if sequenceId ~= nil then `{sessionId}:{sequenceId}` else sessionId
		end
	else
		v = "setup-error"
	end
	return {
		{
			kind = "agent_message",
			key = makeSegmentKey(v, "setup-error"),
			text = text,
		},
	}
end

local function projectActiveTurnSegments(data, options)
	return projectTurnSegments(
		data,
		options or {},
		if options and options.optimisticLocalTools then options.optimisticLocalTools else v
	)
end

return {
	getFinalAssistantMessageText = getFinalAssistantMessageText,
	projectActiveTurnSegments = projectActiveTurnSegments,
	projectLoadingTurnSegments = projectLoadingTurnSegments,
	projectSetupErrorSegments = projectSetupErrorSegments,
}