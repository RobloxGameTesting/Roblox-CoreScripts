local OnPlatformSurveys = script:FindFirstAncestor("OnPlatformSurveys")
local parent = OnPlatformSurveys.Parent

local SharedFlags = require(parent.SharedFlags)
local FFlagInlineSurveyBranching = SharedFlags.FFlagInlineSurveyBranching
local FFlagInlineSurveyChoiceTextEntry = SharedFlags.FFlagInlineSurveyChoiceTextEntry

local InlineQuestionType = require(OnPlatformSurveys.Enums.InlineQuestionType)
local InlineSurveyTypes = require(OnPlatformSurveys.Types.InlineSurveyTypes)

local v = {}
local v2 = {}

local function trim(text: string): string -- 2 equivalent calls inferred from this helper
	return (text:gsub("^%s*(.-)%s*$", "%1"))
end

local function isAnswerComplete(item, p): boolean -- 2 equivalent calls inferred from this helper
	if item.type == InlineQuestionType.Text then
		return true
	elseif item.type == InlineQuestionType.MultipleChoiceSingle then
		return p.choiceIds ~= nil and #p.choiceIds == 1
	elseif item.type == InlineQuestionType.MultipleChoiceMulti then
		return p.choiceIds ~= nil and #p.choiceIds >= 1
	end
	return false
end

local function buildChoiceTexts(options)
	local choiceTexts = options.choiceTexts
	if choiceTexts == nil then
		return nil
	end
	local byChoiceId = {}
	local flag = false
	for _, choiceId in options.choiceIds or v2 do
		local trimmed = trim(choiceTexts[choiceId] or "") -- inferred equivalent call
		if trimmed ~= "" then
			byChoiceId[choiceId] = trimmed
			flag = true
		end
	end
	return if flag then byChoiceId else nil
end

local function buildResponse(item, options)
	local v

	if item.type == InlineQuestionType.Text then
		local text = trim(options.text or "") -- inferred equivalent call
		v = if text ~= "" then { text = text } else nil
	else
		local choiceIds = options.choiceIds or {}
		if #choiceIds == 0 then
			return nil
		end
		v = {
			choiceIds = choiceIds,
			choiceTexts = if FFlagInlineSurveyChoiceTextEntry then buildChoiceTexts(options) else nil,
		}
	end

	return v
end

local function buildSubmitPayload(surveyId: string, items, byQuestionId, idempotencyKey: string, p)
	local answers = {}
	for _, item in items do
		local response = buildResponse(item, byQuestionId[item.questionId] or v)
		if response ~= nil then
			table.insert(answers, {
				questionId = item.questionId,
				type = item.type,
				response = response,
			})
		end
	end
	return {
		surveyId = surveyId,
		idempotencyKey = idempotencyKey,
		answers = answers,
		finished = if p ~= nil then p.finished else nil,
	}
end

local function canSubmitAll(items, mergedCurrentAnswer): boolean
	for _, item in items do
		if item.required == true and not isAnswerComplete(item, mergedCurrentAnswer[item.questionId] or v) then -- inferred equivalent call
			return false
		end
	end

	return true
end

local function mergeCurrentAnswerIntoBatch(p, item, p2) -- 1 equivalent call inferred from this helper
	local clone = table.clone(p)
	if item ~= nil then
		clone[item.questionId] = p2
	end
	return clone
end

local function indexOfQuestion(items, nextQuestionId: string) -- 1 equivalent call inferred from this helper
	for k, item in items do
		if item.questionId == nextQuestionId then
			return k
		end
	end
	return nil
end

local function resolveNextQuestionId(item, p)
	local choiceIds = p.choiceIds
	if item.choices ~= nil and choiceIds ~= nil and #choiceIds > 0 then
		local choiceId = choiceIds[1]
		for _, choice in item.choices do
			if choice.id == choiceId then
				return choice.next or item.next
			end
		end
	end

	return item.next
end

local function resolveNextIndex(list, key: number, p) -- 2 equivalent calls inferred from this helper
	local item = list[key]
	if item == nil then
		return nil
	end
	local nextQuestionId = resolveNextQuestionId(item, p)
	if nextQuestionId ~= nil then
		if nextQuestionId == InlineSurveyTypes.NEXT_END then
			return nil
		end
		local k = indexOfQuestion(list, nextQuestionId) -- inferred equivalent call
		if k ~= nil then
			return k
		end
	end

	local v = key + 1
	return if v <= #list then v else nil
end

local function getVisitedQuestions(visitedQuestions, mergedCurrentAnswer)
	local visitedQuestions2 = {}
	local set = {}
	local v3 = if #visitedQuestions > 0 then 1 else nil
	while v3 ~= nil and not set[v3] do
		set[v3] = true
		local visitedQuestion = visitedQuestions[v3]
		table.insert(visitedQuestions2, visitedQuestion)
		v3 = resolveNextIndex(visitedQuestions, v3, mergedCurrentAnswer[visitedQuestion.questionId] or v) -- inferred equivalent call
	end
	return visitedQuestions2
end

local function isLastQuestion(list, key: number, from): boolean -- 1 equivalent call inferred from this helper
	if not FFlagInlineSurveyBranching then
		return key >= #list
	end
	return resolveNextIndex(list, key, from) == nil -- inferred equivalent call
end

local function canAdvance(list, key: number, p, p2)
	local item = list[key]
	if item == nil then
		return false
	elseif isLastQuestion(list, key, p2) then -- inferred equivalent call
		local mergedCurrentAnswer = mergeCurrentAnswerIntoBatch(p, item, p2) -- inferred equivalent call
		local items = if FFlagInlineSurveyBranching then getVisitedQuestions(list, mergedCurrentAnswer) else list
		return canSubmitAll(items, mergedCurrentAnswer)
	end
	return item.required ~= true or isAnswerComplete(item, p2) -- inferred equivalent call
end

local function toggleChoice(p, p2: string, enabled: boolean)
	if not enabled then
		return { p2 }
	end

	local result = {}
	local flag = false
	for _, choiceId in p.choiceIds or v2 do
		if choiceId == p2 then
			flag = true
		else
			table.insert(result, choiceId)
		end
	end
	if not flag then
		table.insert(result, p2)
	end
	return result
end

return {
	isAnswerComplete = isAnswerComplete,
	buildSubmitPayload = buildSubmitPayload,
	canSubmitAll = canSubmitAll,
	canAdvance = canAdvance,
	resolveNextIndex = resolveNextIndex,
	getVisitedQuestions = getVisitedQuestions,
	isLastQuestion = isLastQuestion,
	mergeCurrentAnswerIntoBatch = mergeCurrentAnswerIntoBatch,
	toggleChoice = toggleChoice,
}