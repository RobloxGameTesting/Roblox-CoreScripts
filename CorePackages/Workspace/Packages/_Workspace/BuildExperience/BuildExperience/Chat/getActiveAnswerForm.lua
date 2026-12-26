local BuildExperience = script:FindFirstAncestor("BuildExperience")
local CreatorAgentChat = require(BuildExperience.Parent.DataHydration.CreatorAgentChat)
local chatTypes = require(script.Parent.chatTypes)

local function getActiveAnswerForm(data, p, p2)
	if data == nil or data.isDone then
		return nil
	end
	for toolCallId, v in p.askUserByToolCallId do
		local toolCall = data.toolCalls[toolCallId]
		if toolCall == nil or p2.onAnswerSelectedByToolCallId[toolCallId] == nil then
			continue
		end
		local questionsFromToolCall = CreatorAgentChat.StudioAskUserTool.extractQuestionsFromToolCall(toolCall)
		if questionsFromToolCall ~= nil and questionsFromToolCall[v.currentIndex] ~= nil then
			local selection = v.selections[v.currentIndex]
			local draft = if v.drafts then v.drafts[questionsFromToolCall[v.currentIndex].id] else nil
			assert(draft ~= nil, "Active answer form requires a question draft")
			return {
				draft = draft,
				sessionId = data.sessionId,
				question = questionsFromToolCall[v.currentIndex],
				toolCallId = toolCallId,
				questionIndex = v.currentIndex,
				questionCount = #questionsFromToolCall,
				selectedOptionId = if selection ~= nil then selection.selectedOptionId else nil,
				isSubmitting = v.isSubmitting == true,
			}
		end
	end
	return nil
end

return getActiveAnswerForm