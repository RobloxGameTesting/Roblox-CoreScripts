local types = require(script.Parent.types)
local HttpService = game:GetService("HttpService")

local byResponseType = {
	single_select = "single_select",
	multi_select = "multi_select",
	free_text = "free_text",
}

local v = {
	name = "ask_user",
	inputSchema = {
		type = "array",
		items = {
			type = "object",
			required = { "question", "options" },
			properties = {
				question = { type = "string" },
				responseType = {
					type = "string",
					enum = { "single_select", "multi_select", "free_text" },
				},
				options = {
					type = "array",
					items = {
						type = "object",
						required = { "optionText" },
						properties = {
							optionText = { type = "string" },
							clarificationText = { type = "string" },
						},
					},
				},
			},
		},
	},
}

local function valueLooksLikeToolName(text): boolean -- 4 equivalent calls inferred from this helper
	return typeof(text) == "string" and string.lower(text) == "ask_user"
end

local function getQuestionsPayload(rawInput) -- 1 equivalent call inferred from this helper
	if typeof(rawInput) ~= "table" then
		return nil
	end

	if typeof(rawInput[1]) == "table" then
		return rawInput
	end

	if typeof(rawInput.questions) == "table" then
		return rawInput.questions
	end

	if typeof(rawInput.data) == "table" then
		return rawInput.data
	end

	return nil
end

local function resolveResponseType(responseType, len: number) -- 1 equivalent call inferred from this helper
	local v = if typeof(responseType) == "string" then byResponseType[responseType] else nil

	if v == nil then
		return len > 0 and "single_select" or "free_text"
	end

	return v
end

local function toAnswerQuestions(rawInput)
	local questionsPayload = getQuestionsPayload(rawInput) -- inferred equivalent call
	if typeof(questionsPayload) ~= "table" then
		return nil
	end

	local list = {}
	for k, value in questionsPayload do
		if typeof(value) == "table" and typeof(value.question) == "string" then
			local options = {}
			local options2 = value.options
			if typeof(options2) == "table" then
				for k2, option in options2 do
					if typeof(option) == "table" and typeof(option.optionText) == "string" then
						table.insert(options, {
							id = `q{k}-o{k2}`,
							title = option.optionText,
							description =
								if typeof(option.clarificationText) == "string" then option.clarificationText else "",
						})
					end
				end
			end

			table.insert(list, {
				id = `q{k}`,
				question = value.question,
				options = options,
				responseType = resolveResponseType(value.responseType, #options), -- inferred equivalent call
			})
		end
	end

	return if #list > 0 then list else nil
end

local function toolCallLooksLikeAskUser(toolCall) -- 1 equivalent call inferred from this helper
	if valueLooksLikeToolName(toolCall.kind) or valueLooksLikeToolName(toolCall.title) then -- inferred equivalent call
		return true
	end

	local rawInput = toolCall.rawInput
	if typeof(rawInput) == "table" then
		return valueLooksLikeToolName(rawInput.name) or valueLooksLikeToolName(rawInput.toolName) -- inferred equivalent call
	end

	return false
end

local function extractQuestionsFromToolCall(toolCall) -- 2 equivalent calls inferred from this helper
	local answerQuestions = toAnswerQuestions(toolCall.rawInput)
	if answerQuestions == nil then
		return nil
	elseif toolCallLooksLikeAskUser(toolCall) then -- inferred equivalent call
		return answerQuestions
	end

	return nil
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

local function findQuestionsInTurnState(p, dict)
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
		if getPersistedToolResultText(toolCall) == nil then
			local questionsFromToolCall = extractQuestionsFromToolCall(toolCall) -- inferred equivalent call
			if questionsFromToolCall ~= nil then
				return questionsFromToolCall, key, toolCall.rawInput, toolCall.turnId, toolCall.referenceId
			end
		end
	end
	return nil, nil, nil, nil, nil
end

local function formatToolResultText(items): string
	local answers = {}
	for _, item in items do
		local options = item.options
		if options ~= nil and #options > 0 then
			local selectedOptionId = {}
			local titles = {}
			for _, option in options do
				table.insert(selectedOptionId, option.id)
				table.insert(titles, option.title)
			end
			table.insert(answers, {
				questionId = item.question.id,
				selectedOptionId = selectedOptionId,
				content = table.concat(titles, ", "),
			})
		elseif item.option ~= nil then
			local option = item.option
			table.insert(answers, {
				questionId = item.question.id,
				selectedOptionId = option.id,
				content = option.title,
			})
		elseif item.customResponseText ~= nil then
			table.insert(answers, {
				questionId = item.question.id,
				content = item.customResponseText,
			})
		end
	end
	return HttpService:JSONEncode({ answers = answers })
end

local function formatToolResultContent(items)
	return { text = formatToolResultText(items) }
end

local function findSelectedOptionById(question, selectedOptionId: string?) -- 1 equivalent call inferred from this helper
	if selectedOptionId == nil then
		return nil
	end
	for _, option in question.options do
		if option.id == selectedOptionId then
			return option
		end
	end
	return nil
end

local function findSelectedOptionsByIds(question, selectedOptionId)
	local optionsById = {}
	for _, option in question.options do
		optionsById[option.id] = option
	end

	local options = {}
	for _, item in selectedOptionId do
		local option = optionsById[item]
		if option == nil then
			return nil
		end
		table.insert(options, option)
	end
	return options
end

local function normalizeSelectedOptionId(selectedOptionId)
	if typeof(selectedOptionId) == "string" then
		return selectedOptionId
	end
	if typeof(selectedOptionId) ~= "table" then
		return nil
	end

	local list = {}
	for _, value in selectedOptionId do
		if typeof(value) ~= "string" then
			return nil
		end
		table.insert(list, value)
	end
	return if #list > 0 then list else nil
end

local function getAnswersByQuestionId(persistedToolResultText: string)
	local answers = {}
	local success, result = pcall(HttpService.JSONDecode, HttpService, persistedToolResultText)
	if not success or typeof(result) ~= "table" then
		return answers
	end

	local answers2 = result.answers
	if typeof(answers2) ~= "table" then
		return answers
	end
	for _, answer in answers2 do
		if
			typeof(answer) == "table"
			and typeof(answer.questionId) == "string"
			and typeof(answer.content) == "string"
		then
			answers[answer.questionId] = {
				questionId = answer.questionId,
				selectedOptionId = normalizeSelectedOptionId(answer.selectedOptionId),
				content = answer.content,
			}
		end
	end
	return answers
end

local function getPromptFromToolResult(question, answer, toolCallId: string, callOrder: number)
	if answer == nil then
		return nil
	end

	local selectedOptionId = answer.selectedOptionId
	if typeof(selectedOptionId) == "table" then
		local selectedOptions = findSelectedOptionsByIds(question, selectedOptionId)
		if selectedOptions == nil then
			return nil
		end
		return {
			question = question,
			selectedOptionId = selectedOptionId,
			toolCallId = toolCallId,
			callOrder = callOrder,
		}
	end
	local selectedOption = findSelectedOptionById(question, selectedOptionId) -- inferred equivalent call
	if selectedOptionId ~= nil and selectedOption == nil then
		return nil
	end
	local content = if selectedOption == nil then answer.content else nil

	return {
		question = question,
		selectedOptionId = if selectedOption ~= nil then selectedOption.id else nil,
		customResponseText = content,
		toolCallId = toolCallId,
		callOrder = callOrder,
	}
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

local function getAnsweredPromptsFromTurnState(p)
	local prompts = {}
	local keys = {}
	for key in p.toolCalls do
		table.insert(keys, key)
	end
	table.sort(keys)

	for _, key in keys do
		local toolCall = p.toolCalls[key]
		local questionsFromToolCall = extractQuestionsFromToolCall(toolCall) -- inferred equivalent call
		local persistedToolResultText = getPersistedToolResultText(toolCall)
		if questionsFromToolCall ~= nil and persistedToolResultText ~= nil then
			local answers = getAnswersByQuestionId(persistedToolResultText)
			for _, question in questionsFromToolCall do
				local prompt = getPromptFromToolResult(
					question,
					answers[question.id],
					key,
					getToolCallOrder(p, key)
				)
				if prompt ~= nil then
					table.insert(prompts, prompt)
				end
			end
		end
	end

	return prompts
end

local function formatCancellationContent()
	return { text = "User cancelled answering the question" }
end

return {
	TOOL_NAME = "ask_user",
	LOCAL_TOOL_DEFINITION = v,
	CANCELLATION_TEXT = "User cancelled answering the question",
	toolCallLooksLikeAskUser = toolCallLooksLikeAskUser,
	extractQuestionsFromToolCall = extractQuestionsFromToolCall,
	findQuestionsInTurnState = findQuestionsInTurnState,
	formatToolResultText = formatToolResultText,
	formatToolResultContent = formatToolResultContent,
	getAnsweredPromptsFromTurnState = getAnsweredPromptsFromTurnState,
	formatCancellationContent = formatCancellationContent,
}