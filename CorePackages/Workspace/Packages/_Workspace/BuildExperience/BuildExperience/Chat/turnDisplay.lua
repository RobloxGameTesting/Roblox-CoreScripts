local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local StudioAskUserTool = CreatorAgentChat.StudioAskUserTool
local StudioProposePlanTool = CreatorAgentChat.StudioProposePlanTool

local function parseEmittedTimeMillis(emittedTime: string?) -- 2 equivalent calls inferred from this helper
	if typeof(emittedTime) ~= "string" or emittedTime == "" then
		return nil
	end
	local dateTime = DateTime.fromIsoDate(emittedTime)
	return if dateTime ~= nil then dateTime.UnixTimestampMillis else nil
end

local function toolCallIsLocalPrompt(toolCall): boolean -- 1 equivalent call inferred from this helper
	return StudioProposePlanTool.extractPlanFromToolCall(toolCall) ~= nil
		or StudioAskUserTool.extractQuestionsFromToolCall(toolCall) ~= nil
end

local function getLocalToolWaitSeconds(data)
	local eventMetaBySequenceId = data.eventMetaBySequenceId
	if eventMetaBySequenceId == nil then
		return 0
	end

	local sum = 0
	for i, activitySlot in data.activitySlots do
		if activitySlot.kind ~= "tool_call" then
			continue
		end

		local toolCall = data.toolCalls[activitySlot.toolCallId]
		if toolCall == nil or not toolCallIsLocalPrompt(toolCall) then -- inferred equivalent call
			continue
		end

		local v = i - 1
		local entry = eventMetaBySequenceId[v]
		local entry2 = eventMetaBySequenceId[v + 1]
		local emittedTimeMillis = parseEmittedTimeMillis(if entry then entry.emittedTime else nil) -- inferred equivalent call
		local emittedTimeMillis2 = parseEmittedTimeMillis(if entry2 then entry2.emittedTime else nil) -- inferred equivalent call
		if emittedTimeMillis ~= nil and emittedTimeMillis2 ~= nil and emittedTimeMillis < emittedTimeMillis2 then
			sum += emittedTimeMillis2 - emittedTimeMillis
		end
	end

	return sum / 1000
end

local function isActiveToolActivity(item): boolean -- 1 equivalent call inferred from this helper
	if item.kind ~= "tool_call" then
		return false
	end
	return item.status == "pending" or item.status == "in_progress" or item.status == nil
end

local function countToolCalls(items) -- 1 equivalent call inferred from this helper
	local count = 0
	for _, item in items do
		if item.kind == "tool_call" then
			count += 1
		end
	end
	return count
end

local function getSummaryToolActivity(list, kind: string)
	if kind == "active" then
		for i = #list, 1, -1 do
			local item = list[i]
			if isActiveToolActivity(item) then -- inferred equivalent call
				return item
			end
		end
	elseif countToolCalls(list) == 1 then -- inferred equivalent call
		for _, item in list do
			if item.kind == "tool_call" then
				return item
			end
		end
	end
	return nil
end

local function getAskUserActivityLabel(p: number, p2: number?)
	if p2 == 0 then
		return LocalizationStrings.CHAT_QUESTION_COMPOSER_ANSWER
	end
	if p == 1 then
		return LocalizationStrings.CHAT_QUESTION_SINGLE
	end
	return LocalizationStrings.CHAT_QUESTION_MULTIPLE
end

return {
	ASSISTANT_STOPPED_TEXT = LocalizationStrings.CHAT_ASSISTANT_STOPPED,
	countToolCalls = countToolCalls,
	getAskUserActivityLabel = getAskUserActivityLabel,
	getLocalToolWaitSeconds = getLocalToolWaitSeconds,
	getSummaryToolActivity = getSummaryToolActivity,
}