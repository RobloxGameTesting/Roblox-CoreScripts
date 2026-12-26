local types = require(script.Parent.types)
local StudioAskUserTool = require(script.Parent.StudioAskUserTool)
local StudioProposePlanTool = require(script.Parent.StudioProposePlanTool)
local SubagentTasks = require(script.Parent.SubagentTasks)

local function getAskItemKey(answerStackPrompt, p: number): string -- 1 equivalent call inferred from this helper
	return `ask-{answerStackPrompt.toolCallId or answerStackPrompt.question.id}-{answerStackPrompt.question.id}-{p}`
end

local function getPlanItemKey(planProposal): string -- 1 equivalent call inferred from this helper
	return `plan-{planProposal.toolCallId or planProposal.title}`
end

local function getSubagentTasksItemKey(): string -- 1 equivalent call inferred from this helper
	return "subagent-tasks"
end

local function getSubagentTasksCallOrder(p) -- 1 equivalent call inferred from this helper
	for k, activityItem in p.activityItems do
		if activityItem.kind == "tool_call" and activityItem.title == SubagentTasks.TOOL_NAME then
			return k
		end
	end
	return 0
end

local function sortClientToolItems(list) -- 1 equivalent call inferred from this helper
	table.sort(list, function(a, b): boolean
		if a.callOrder == b.callOrder then
			return a.key < b.key
		end
		return a.callOrder < b.callOrder
	end)
	return list
end

local function makeAskItem(answerStackPrompt, p: number, isActive: boolean, callback) -- 1 equivalent call inferred from this helper
	return {
		kind = "ask_user",
		key = getAskItemKey(answerStackPrompt, p), -- inferred equivalent call
		toolCallId = answerStackPrompt.toolCallId,
		callOrder = (answerStackPrompt.callOrder or p) * 1000 + p,
		isActive = isActive,
		answerStackPrompt = answerStackPrompt,
		onAnswerSelected = if isActive then callback else nil,
	}
end

local function makePlanItem(planProposal, isActive: boolean, callback) -- 1 equivalent call inferred from this helper
	return {
		kind = "plan",
		key = getPlanItemKey(planProposal), -- inferred equivalent call
		toolCallId = planProposal.toolCallId,
		callOrder = (planProposal.callOrder or 0) * 1000,
		isActive = isActive,
		planProposal = planProposal,
		onPlanAccepted = if isActive then callback else nil,
	}
end

local function makeSubagentTasksItem(subagentTaskState, subagentTasksCallOrder: number, isActive: boolean) -- 1 equivalent call inferred from this helper
	return {
		kind = "subagent_tasks",
		key = getSubagentTasksItemKey(), -- inferred equivalent call
		toolCallId = nil,
		callOrder = subagentTasksCallOrder * 1000,
		isActive = isActive,
		subagentTaskState = subagentTaskState,
	}
end

local function getCompletedItemsFromTurnState(p)
	local items = {}

	for k, answerStackPrompt in StudioAskUserTool.getAnsweredPromptsFromTurnState(p) do
		table.insert(items, makeAskItem(answerStackPrompt, k, false)) -- inferred equivalent call
	end

	for _, planProposal in StudioProposePlanTool.getCompletedPlansFromTurnState(p) do
		table.insert(items, makePlanItem(planProposal, false)) -- inferred equivalent call
	end

	local subagentTasks = SubagentTasks.fromTurnState(p)
	if subagentTasks ~= nil then
		table.insert(items, makeSubagentTasksItem(subagentTasks, getSubagentTasksCallOrder(p), false)) -- inferred equivalent call
	end
	return sortClientToolItems(items) -- inferred equivalent call
end

return {
	getAskItemKey = getAskItemKey,
	getPlanItemKey = getPlanItemKey,
	getSubagentTasksItemKey = getSubagentTasksItemKey,
	getSubagentTasksCallOrder = getSubagentTasksCallOrder,
	sortClientToolItems = sortClientToolItems,
	makeAskItem = makeAskItem,
	makePlanItem = makePlanItem,
	makeSubagentTasksItem = makeSubagentTasksItem,
	getCompletedItemsFromTurnState = getCompletedItemsFromTurnState,
}