local HttpService = game:GetService("HttpService")
local types = require(script.Parent.types)

local set = {
	present_plan = true,
	propose_plan = true,
}

local v = {
	name = "present_plan",
	inputSchema = {
		type = "object",
		required = { "content" },
		properties = {
			content = { type = "string" },
			summary = { type = "string" },
			title = { type = "string" },
		},
	},
}

local function valueLooksLikeToolName(text): boolean -- 4 equivalent calls inferred from this helper
	return typeof(text) == "string" and set[string.lower(text)] == true
end

local function getRawInputContent(rawInput)
	if typeof(rawInput) == "string" then
		return rawInput, nil, nil
	end

	if typeof(rawInput) ~= "table" then
		return nil, nil, nil
	end

	local content = rawInput.content
	if typeof(content) ~= "string" or content == "" then
		return nil, nil, nil
	end

	local title = if typeof(rawInput.title) == "string" and rawInput.title ~= "" then rawInput.title else nil
	local summary = if typeof(rawInput.summary) == "string" and rawInput.summary ~= "" then rawInput.summary else nil
	return content, title, summary
end

local function toolCallLooksLikeProposePlan(toolCall) -- 1 equivalent call inferred from this helper
	if valueLooksLikeToolName(toolCall.kind) or valueLooksLikeToolName(toolCall.title) then -- inferred equivalent call
		return true
	end

	local rawInput = toolCall.rawInput
	if typeof(rawInput) == "table" then
		return valueLooksLikeToolName(rawInput.name) or valueLooksLikeToolName(rawInput.toolName) -- inferred equivalent call
	end

	return false
end

local function extractPlanFromToolCall(toolCall)
	if not toolCallLooksLikeProposePlan(toolCall) then -- inferred equivalent call
		return nil
	end

	local rawInputContent, title, summary = getRawInputContent(toolCall.rawInput)
	if rawInputContent == nil then
		return nil
	end

	return {
		title = title or "Proposed Plan",
		isDefaultTitle = if title == nil then true else nil,
		textContent = rawInputContent,
		summary = summary,
	}
end

local function decodePersistedToolResultText(text: string) -- 1 equivalent call inferred from this helper
	local success, result = pcall(HttpService.JSONDecode, HttpService, text)
	if not success or typeof(result) ~= "table" then
		return nil
	end

	return if typeof(result.text) == "string" then result.text else nil
end

local function getPersistedToolResultText(toolCall): string?
	if toolCall.content == nil then
		return nil
	end

	local persistedToolResultTexts = {}
	for _, v in toolCall.content do
		if v.type ~= "content" or v.content == nil then
			continue
		end
		local content = v.content
		if content.type ~= "text" or typeof(content.text) ~= "string" then
			continue
		end
		local persistedToolResultText = decodePersistedToolResultText(content.text) -- inferred equivalent call
		if persistedToolResultText ~= nil and persistedToolResultText ~= "" then
			table.insert(persistedToolResultTexts, persistedToolResultText)
		end
	end

	return if #persistedToolResultTexts > 0 then table.concat(persistedToolResultTexts) else nil
end

local function findPlanInTurnState(p, dict)
	local keys = {}
	for key in p.toolCalls do
		table.insert(keys, key)
	end
	table.sort(keys)

	for _, key in keys do
		if dict and dict[key] then
			continue
		end
		local toolCall = p.toolCalls[key]
		if toolCall.status == "completed" or toolCall.status == "failed" or toolCall.status == "cancelled" then
			continue
		end
		if getPersistedToolResultText(toolCall) ~= nil then
			continue
		end

		local planFromToolCall = extractPlanFromToolCall(toolCall)
		if planFromToolCall ~= nil then
			return planFromToolCall, key, toolCall.rawInput, toolCall.turnId, toolCall.referenceId
		end
	end

	return nil, nil, nil, nil, nil
end

local function getToolCallOrder(p, toolCallId: string)
	if p.activityItems ~= nil then
		for k, activityItem in p.activityItems do
			if activityItem.kind == "tool_call" and activityItem.toolCallId == toolCallId then
				return k
			end
		end
	end

	local keys = {}
	for key in p.toolCalls do
		table.insert(keys, key)
	end
	table.sort(keys)
	for k, key in keys do
		if key == toolCallId then
			return k
		end
	end

	return 0
end

local function decodePlanResult(persistedToolResultText: string) -- 1 equivalent call inferred from this helper
	local success, result = pcall(HttpService.JSONDecode, HttpService, persistedToolResultText)
	if not success or typeof(result) ~= "table" then
		return nil
	end

	if typeof(result.accepted) ~= "boolean" then
		return nil
	end
	if result.feedbackText ~= nil and typeof(result.feedbackText) ~= "string" then
		return nil
	end
	return result
end

local function getCompletedPlansFromTurnState(p)
	local completedPlans = {}
	local toolCallIds = {}
	for toolCallId in p.toolCalls do
		table.insert(toolCallIds, toolCallId)
	end
	table.sort(toolCallIds)

	for _, toolCallId in toolCallIds do
		local toolCall = p.toolCalls[toolCallId]
		local planFromToolCall = extractPlanFromToolCall(toolCall)
		local persistedToolResultText = getPersistedToolResultText(toolCall)
		local planResult = if persistedToolResultText ~= nil then decodePlanResult(persistedToolResultText) else nil -- inferred equivalent call
		if planFromToolCall ~= nil and planResult ~= nil then
			table.insert(completedPlans, {
				title = planFromToolCall.title,
				isDefaultTitle = planFromToolCall.isDefaultTitle,
				textContent = planFromToolCall.textContent,
				summary = planFromToolCall.summary,
				toolCallId = toolCallId,
				callOrder = getToolCallOrder(p, toolCallId),
				isAccepted = planResult.accepted,
				feedbackText = planResult.feedbackText,
			})
		end
	end

	return completedPlans
end

local function formatAcceptedContent()
	return {
		text = HttpService:JSONEncode({ accepted = true }),
	}
end

local function formatFeedbackContent(feedbackText: string)
	return {
		text = HttpService:JSONEncode({
			accepted = false,
			feedbackText = feedbackText,
		}),
	}
end

return {
	TOOL_NAME = "present_plan",
	DEFAULT_PLAN_TITLE = "Proposed Plan",
	LOCAL_TOOL_DEFINITION = v,
	toolCallLooksLikeProposePlan = toolCallLooksLikeProposePlan,
	extractPlanFromToolCall = extractPlanFromToolCall,
	findPlanInTurnState = findPlanInTurnState,
	getCompletedPlansFromTurnState = getCompletedPlansFromTurnState,
	formatAcceptedContent = formatAcceptedContent,
	formatFeedbackContent = formatFeedbackContent,
}