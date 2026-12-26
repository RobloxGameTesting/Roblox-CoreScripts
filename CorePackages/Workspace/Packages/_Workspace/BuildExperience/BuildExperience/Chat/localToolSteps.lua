local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)

local chatTypes = require(script.Parent.chatTypes)
local FFlagBuildExperienceDevProductRecovery = require(BuildExperience.Flags.FFlagBuildExperienceDevProductRecovery)

local function getAnswerTexts(answeredPrompt)
	local answerTexts = {}
	if answeredPrompt.customResponseText ~= nil then
		table.insert(answerTexts, answeredPrompt.customResponseText)
		return answerTexts
	end
	local selectedOptionId = answeredPrompt.selectedOptionId
	for _, option in answeredPrompt.question.options do
		local v
		if typeof(selectedOptionId) == "table" then
			v = table.find(selectedOptionId, option.id) ~= nil
		else
			v = selectedOptionId == option.id
		end
		if v then
			table.insert(answerTexts, option.title)
		end
	end
	return answerTexts
end

local function getAnswers(data)
	local answers = {}
	if data.isActive then
		return answers
	end
	local answeredPrompts = data.answeredPrompts or {}
	if data.answerStackPrompt ~= nil then
		answeredPrompts = { data.answerStackPrompt }
	end
	for _, answeredPrompt in answeredPrompts do
		table.insert(answers, { question = answeredPrompt.question.question, answers = getAnswerTexts(answeredPrompt) })
	end
	return answers
end

local function keepsCard(p): boolean
	if p.isActive then
		return true
	end
	if p.planProposal ~= nil then
		return p.planProposal.feedbackText ~= nil
	end
	return false
end

local function fromSegments(items)
	local v = { isWaiting = false }
	local answers = {}
	for _, item in items do
		if item.isActive then
			v.isWaiting = true
		end
		for _, answer in getAnswers(item) do
			table.insert(answers, answer)
		end
		local planProposal = item.planProposal
		if planProposal ~= nil and not item.isActive then
			v.plan = planProposal
		end
	end
	if #answers > 0 then
		v.answers = answers
	end
	return v
end

local function fromDevProduct(devProduct, p, flag: boolean, flag2: boolean)
	local devProductProposal = if p ~= nil then p.devProductProposal else nil
	if p == nil or devProductProposal == nil then
		local isWaiting = flag and not flag2
		return { isWaiting = isWaiting, devProduct = if isWaiting then nil else devProduct }
	end
	if p.isActive then
		return { isWaiting = true }
	end
	local isWaiting = devProductProposal.isApproved == true
		and (if FFlagBuildExperienceDevProductRecovery then devProductProposal.isPending == true else not flag2)
	return {
		isWaiting = isWaiting,
		devProduct = devProduct,
		isFailed = if not isWaiting and devProductProposal.hasError == true then true else nil,
	}
end

local function areFieldsEqual(devProduct, devProduct2): boolean
	if devProduct == devProduct2 then
		return true
	end
	if devProduct == nil or devProduct2 == nil then
		return false
	end
	for k, v in devProduct do
		if devProduct2[k] ~= v then
			return false
		end
	end
	for k in devProduct2 do
		if devProduct[k] == nil then
			return false
		end
	end
	return true
end

local function areStepsEqual(a, b): boolean
	if a == b then
		return true
	end
	if a == nil or b == nil then
		return false
	end
	for k, value in a do
		local entry = b[k]
		if entry == nil or value.isWaiting ~= entry.isWaiting or value.isFailed ~= entry.isFailed then
			return false
		end
		if not areFieldsEqual(value.devProduct, entry.devProduct) then
			return false
		end
		local plan, plan2 = value.plan, entry.plan
		if
			plan ~= plan2
			and (
				plan == nil
				or plan2 == nil
				or plan.title ~= plan2.title
				or plan.summary ~= plan2.summary
				or plan.textContent ~= plan2.textContent
				or plan.isDefaultTitle ~= plan2.isDefaultTitle
			)
		then
			return false
		end

		local answers, answers2 = value.answers, entry.answers
		if (answers == nil) ~= (answers2 == nil) then
			return false
		end
		if answers ~= nil and answers2 ~= nil then
			if #answers ~= #answers2 then
				return false
			end
			for k2, answer in answers do
				local answer2 = answers2[k2]

				if
					answer.question ~= answer2.question
					or table.concat(answer.answers, "\n") ~= table.concat(answer2.answers, "\n")
				then
					return false
				end
			end
		end
	end
	for k in b do
		if a[k] == nil then
			return false
		end
	end
	return true
end

local function getPlanBody(data)
	local list = {}
	if data.isDefaultTitle ~= true and data.title ~= "" then
		table.insert(list, data.title)
	end
	if data.summary ~= nil and data.summary ~= "" then
		table.insert(list, data.summary)
	end
	return {
		text = if #list > 0 then table.concat(list, "\n\n") else nil,
		markdown = if data.textContent ~= "" then data.textContent else nil,
	}
end

local function getPromptToolName(player)
	if player == nil then
		return nil
	end

	if CreatorAgentChat.StudioAskUserTool.toolCallLooksLikeAskUser(player) then
		return CreatorAgentChat.StudioAskUserTool.TOOL_NAME
	end
	if CreatorAgentChat.StudioProposePlanTool.toolCallLooksLikeProposePlan(player) then
		return CreatorAgentChat.StudioProposePlanTool.TOOL_NAME
	end
	return nil
end

local dict = {
	manage_developer_product = "manage_developer_product",
	manage_game_pass = "manage_game_pass",
	manage_subscription = "manage_subscription",
	manage_monetization = "manage_monetization",
}

local function getProductToolName(data)
	local rawInput = data.rawInput
	local names = { data.title, data.kind }
	if typeof(rawInput) == "table" then
		table.insert(names, rawInput.name)
		table.insert(names, rawInput.toolName)
	end
	for _, text in names do
		if typeof(text) == "string" and dict[string.lower(text)] ~= nil then
			return dict[string.lower(text)]
		end
	end
	return nil
end

local function getDevProductToolName(data)
	local productToolName = if data ~= nil then getProductToolName(data) else nil
	if productToolName == nil or data == nil or typeof(data.rawInput) ~= "table" then
		return nil
	end
	local action = data.rawInput.action
	if typeof(action) ~= "string" or string.lower(action) == "list" then
		return nil
	end
	return productToolName
end

return {
	areStepsEqual = areStepsEqual,
	getPlanBody = getPlanBody,
	getPromptToolName = getPromptToolName,
	getDevProductToolName = getDevProductToolName,
	fromSegments = fromSegments,
	fromDevProduct = fromDevProduct,
	keepsCard = keepsCard,
}