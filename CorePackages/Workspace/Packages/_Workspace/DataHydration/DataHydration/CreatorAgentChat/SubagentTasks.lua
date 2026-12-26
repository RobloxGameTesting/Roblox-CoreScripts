local HttpService = game:GetService("HttpService")

local types = require(script.Parent.types)

local SubagentTaskStatus = types.SubagentTaskStatus
local SubagentTaskCategory = types.SubagentTaskCategory

local dict = {
	pending = SubagentTaskStatus.Pending,
	in_progress = SubagentTaskStatus.InProgress,
	done = SubagentTaskStatus.Done,
	error = SubagentTaskStatus.Error,
	deleted = SubagentTaskStatus.Deleted,
}

local dict2 = {
	gameplay = SubagentTaskCategory.Gameplay,
	art = SubagentTaskCategory.Art,
	audio = SubagentTaskCategory.Audio,
	marketing = SubagentTaskCategory.Marketing,
}
local byStatus = {
	[SubagentTaskStatus.InProgress] = 1,
	[SubagentTaskStatus.Done] = 2,
	[SubagentTaskStatus.Pending] = 3,
	[SubagentTaskStatus.Error] = 4,
	[SubagentTaskStatus.Deleted] = 5,
}

local function toTaskStatus(status) -- 1 equivalent call inferred from this helper
	if typeof(status) ~= "string" then
		return SubagentTaskStatus.Pending
	end
	return dict[string.lower(status)] or status
end

local function toTaskCategory(category) -- 1 equivalent call inferred from this helper
	if typeof(category) ~= "string" then
		return nil
	end
	return dict2[string.lower(category)] or category
end

local function valueLooksLikeToolName(text): boolean -- 4 equivalent calls inferred from this helper
	return typeof(text) == "string" and string.lower(text) == "manage_tasks"
end

local function toolCallLooksLikeManageTasks(data) -- 3 equivalent calls inferred from this helper
	if valueLooksLikeToolName(data.kind) or valueLooksLikeToolName(data.title) then -- inferred equivalent call
		return true
	end

	local rawInput = data.rawInput
	if typeof(rawInput) == "table" then
		return valueLooksLikeToolName(rawInput.name) or valueLooksLikeToolName(rawInput.toolName) -- inferred equivalent call
	end

	return false
end

local function toTaskMetadata(metadata)
	if metadata == nil then
		return nil
	end
	if typeof(metadata) == "table" then
		return metadata
	elseif typeof(metadata) == "string" then
		local success, result = pcall(function()
			return HttpService:JSONDecode(metadata)
		end)
		if success and typeof(result) == "table" then
			return result
		end
	end
	return nil
end

local function toTaskItem(data)
	if typeof(data) ~= "table" or typeof(data.text) ~= "string" or data.text == "" then
		return nil
	end
	local category = toTaskCategory(data.category) -- inferred equivalent call
	local v

	if category == nil then
		v = nil
	else
		v = {
			text = data.text,
			description = data.description,
			status = toTaskStatus(data.status), -- inferred equivalent call
			category = category,
			metadata = toTaskMetadata(data.metadata),
			created_timestamp = if typeof(data.created_timestamp) == "string" then data.created_timestamp else nil,
		}
	end

	return v
end

local function isTaskComplete(task): boolean -- 1 equivalent call inferred from this helper
	return task.status == SubagentTaskStatus.Done
end

local function isTaskLoading(task): boolean -- 1 equivalent call inferred from this helper
	return task.status == SubagentTaskStatus.InProgress
end

local function getTaskStatusPriority(status) -- 2 equivalent calls inferred from this helper
	if status == nil then
		return 6
	end
	return byStatus[status] or 6
end

local function sortTasksByStatus(tasks) -- 1 equivalent call inferred from this helper
	local clone = table.clone(tasks)
	table.sort(clone, function(a, b)
		return getTaskStatusPriority(a.status) < getTaskStatusPriority(b.status) -- inferred equivalent call
	end)
	return clone
end

local function appendTasksFromPayload(p, list)
	local tasks = if typeof(p) == "table" then p.tasks else nil
	if typeof(tasks) ~= "table" then
		return
	end

	for _, task in tasks do
		local taskItem = toTaskItem(task)
		if taskItem ~= nil then
			table.insert(list, taskItem)
		end
	end
end

local function appendTasksFromMaybeJson(rawInput, list)
	if typeof(rawInput) == "table" then
		appendTasksFromPayload(rawInput, list)
	elseif typeof(rawInput) == "string" then
		local success, result = pcall(function()
			return HttpService:JSONDecode(rawInput)
		end)
		if not success then
			return
		end

		local text = if typeof(result) == "table" then result.text else nil
		if typeof(text) == "string" then
			local success2, result2 = pcall(function()
				return HttpService:JSONDecode(text)
			end)
			if success2 then
				appendTasksFromPayload(result2, list)
			end
		end
		appendTasksFromPayload(result, list)
	end
end

local function extractTasksFromToolCall(data) -- 1 equivalent call inferred from this helper
	if not toolCallLooksLikeManageTasks(data) then -- inferred equivalent call
		return nil
	end

	local list = {}
	appendTasksFromMaybeJson(data.rawInput, list)
	return if #list > 0 then list else nil
end

local function orderedManageTasksToolCalls(p)
	local toolCalls = {}
	local toolCallIdSet = {}

	for _, activityItem in p.activityItems do
		if activityItem.kind == "tool_call" then
			local toolCall = p.toolCalls[activityItem.toolCallId]
			if toolCall ~= nil and toolCallLooksLikeManageTasks(toolCall) then -- inferred equivalent call
				table.insert(toolCalls, toolCall)
				toolCallIdSet[toolCall.toolCallId] = true
			end
		end
	end

	local keys = {}
	for key, toolCall in p.toolCalls do
		if not toolCallIdSet[key] and toolCallLooksLikeManageTasks(toolCall) then -- inferred equivalent call
			table.insert(keys, key)
		end
	end
	table.sort(keys)
	for _, key in keys do
		table.insert(toolCalls, p.toolCalls[key])
	end

	return toolCalls
end

local function taskKey(item): string -- 2 equivalent calls inferred from this helper
	return `{item.category}:{item.text}`
end

local function applyTasks(items, list, dict)
	for _, item in items do
		local key = taskKey(item) -- inferred equivalent call
		if dict[key] == nil then
			table.insert(list, item)
		end
		dict[key] = item
	end
end

local function groupTasks(tasks)
	local result = {}
	local byCategory = {}

	for _, task in tasks do
		local v = byCategory[task.category]
		if v == nil then
			v = {
				name = task.category,
				tasks = {},
				isComplete = true,
				isLoading = false,
			}
			byCategory[task.category] = v
			table.insert(result, v)
		end

		table.insert(v.tasks, task)
		if not isTaskComplete(task) then -- inferred equivalent call
			v.isComplete = false
		end
	end

	for _, v in result do
		v.tasks = sortTasksByStatus(v.tasks) -- inferred equivalent call
		v.isLoading = false
		for _, task in v.tasks do
			if isTaskLoading(task) then -- inferred equivalent call
				v.isLoading = true
				break
			end
		end
	end

	return result
end

local function toTaskState(list, dict)
	if #list == 0 then
		return nil
	end

	local list2 = {}
	for _, item in list do
		table.insert(list2, dict[taskKey(item)]) -- inferred equivalent call
	end

	local groups = groupTasks(list2)
	local allComplete = #groups > 0
	for _, group in groups do
		if not group.isComplete then
			allComplete = false
			break
		end
	end

	return {
		groups = groups,
		allComplete = allComplete,
	}
end

local function fromTasks(items)
	if typeof(items) ~= "table" then
		return nil
	end

	local list = {}
	local v = {}
	local taskItems = {}
	for _, item in items do
		local taskItem = toTaskItem(item)
		if taskItem ~= nil then
			table.insert(taskItems, taskItem)
		end
	end
	applyTasks(taskItems, list, v)
	return toTaskState(list, v)
end

local function fromTurnState(p)
	local list = {}
	local v = {}

	for _, data in orderedManageTasksToolCalls(p) do
		local tasksFromToolCall = extractTasksFromToolCall(data) -- inferred equivalent call
		if tasksFromToolCall ~= nil then
			applyTasks(tasksFromToolCall, list, v)
		end
	end

	return toTaskState(list, v)
end

return {
	TOOL_NAME = "manage_tasks",
	extractTasksFromToolCall = extractTasksFromToolCall,
	fromTasks = fromTasks,
	fromTurnState = fromTurnState,
	isTaskComplete = isTaskComplete,
	isTaskLoading = isTaskLoading,
}