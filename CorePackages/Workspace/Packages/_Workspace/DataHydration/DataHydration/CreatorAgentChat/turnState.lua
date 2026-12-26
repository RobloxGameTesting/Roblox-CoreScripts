local types = require(script.Parent.types)
local FFlagBuildExperienceThoughtStatus = require(script.Parent.FFlagBuildExperienceThoughtStatus)

local function createEmptyTurnState(sessionId: string, requestId)
	return {
		sessionId = sessionId,
		requestId = requestId,
		status = "queued",
		assistantText = "",
		assistantMessages = {},
		assistantMessageOrder = {},
		pendingAgentMessageId = nil,
		pendingAgentMessageContent = {},
		pendingAgentMessageSequenceIndex = nil,
		activitySlots = {},
		activityItems = {},
		toolCalls = {},
		toolCallCount = 0,
		infoUpdate = nil,
		stopReason = nil,
		error = nil,
		errorCode = nil,
		isDone = false,
		eventMetaBySequenceId = {},
	}
end

local function getSequenceIndex(p) -- 2 equivalent calls inferred from this helper
	local sequenceNumber = if p ~= nil then p.sequenceNumber else nil
	if typeof(sequenceNumber) ~= "number" or sequenceNumber < 0 then
		return nil
	end
	return sequenceNumber + 1
end

local function getMessageId(data) -- 3 equivalent calls inferred from this helper
	local messageId = data.messageId
	return if typeof(messageId) == "string" and messageId ~= "" then messageId else nil
end

local function cloneArray(items) -- 5 equivalent calls inferred from this helper
	local array = {}
	for _, item in items do
		table.insert(array, item)
	end
	return array
end

local function contentBlocksToText(items): string
	local texts = {}
	for _, item in items do
		if item.type == "text" and typeof(item.text) == "string" then
			table.insert(texts, item.text)
		end
	end
	return table.concat(texts)
end

local function messageMapToText(assistantMessages, assistantMessageOrder): string
	local list = {}
	for _, item in assistantMessageOrder do
		local assistantMessage = assistantMessages[item]
		if assistantMessage ~= nil then
			table.insert(list, contentBlocksToText(assistantMessage))
		end
	end
	return table.concat(list)
end

local function ensureMessageOrder(assistantMessageOrder, messageId: string) -- 2 equivalent calls inferred from this helper
	for _, item in assistantMessageOrder do
		if item == messageId then
			return assistantMessageOrder
		end
	end
	local array = cloneArray(assistantMessageOrder) -- inferred equivalent call
	table.insert(array, messageId)
	return array
end

local function replaceMessageContent(assistantMessages, assistantMessageOrder, messageId: string, content) -- 1 equivalent call inferred from this helper
	local clone = table.clone(assistantMessages)
	clone[messageId] = cloneArray(content) -- inferred equivalent call
	return clone, ensureMessageOrder(assistantMessageOrder, messageId) -- inferred equivalent call
end

local function appendMessageContent(assistantMessages, assistantMessageOrder, pendingAgentMessageId: string, p)
	local clone = table.clone(assistantMessages)
	local items = clone[pendingAgentMessageId]
	local array = if items ~= nil then cloneArray(items) else {} -- inferred equivalent call
	table.insert(array, p)
	clone[pendingAgentMessageId] = array
	return clone, ensureMessageOrder(assistantMessageOrder, pendingAgentMessageId) -- inferred equivalent call
end

local function buildActivityItems(activitySlots, toolCalls)
	local activityItems = {}
	local keys = {}

	for key in activitySlots do
		table.insert(keys, key)
	end
	table.sort(keys)

	for _, key in keys do
		local activitySlot = activitySlots[key]
		if activitySlot.kind == "agent_message" then
			table.insert(activityItems, {
				kind = "agent_message",
				text = activitySlot.text,
			})
		elseif FFlagBuildExperienceThoughtStatus and activitySlot.kind == "thought" then
			table.insert(activityItems, {
				kind = "thought",
				text = activitySlot.text,
			})
		elseif activitySlot.kind == "tool_call" then
			local toolCall = toolCalls[activitySlot.toolCallId]
			table.insert(activityItems, {
				kind = "tool_call",
				toolCallId = activitySlot.toolCallId,
				title = if toolCall then toolCall.title else nil,
				status = if toolCall then toolCall.status else nil,
			})
		end
	end

	return activityItems
end

local function refreshActivityItems(state) -- 3 equivalent calls inferred from this helper
	state.activityItems = buildActivityItems(state.activitySlots, state.toolCalls)
end

local function recordActivitySlotAtIndex(state, sequenceIndex: number, p) -- 3 equivalent calls inferred from this helper
	if sequenceIndex <= 0 then
		return
	end

	local clone = table.clone(state.activitySlots)
	clone[sequenceIndex] = p
	state.activitySlots = clone
	refreshActivityItems(state) -- inferred equivalent call
end

local function recordActivitySlot(state, p, p2) -- 2 equivalent calls inferred from this helper
	local sequenceIndex = getSequenceIndex(p) -- inferred equivalent call
	if sequenceIndex == nil then
		return
	end
	recordActivitySlotAtIndex(state, sequenceIndex, p2) -- inferred equivalent call
end

local function recordToolCallSequenceSlot(state, p, toolCallId: string) -- 2 equivalent calls inferred from this helper
	recordActivitySlot(state, p, { kind = "tool_call", toolCallId = toolCallId }) -- inferred equivalent call
end

local function hasToolCallActivitySlot(state, toolCallId: string): boolean -- 2 equivalent calls inferred from this helper
	for _, activitySlot in state.activitySlots do
		if activitySlot.kind == "tool_call" and activitySlot.toolCallId == toolCallId then
			return true
		end
	end
	return false
end

local function clearPendingAgentMessage(state) -- 4 equivalent calls inferred from this helper
	state.pendingAgentMessageId = nil
	state.pendingAgentMessageContent = {}
	state.pendingAgentMessageSequenceIndex = nil
end

local function appendPendingAgentMessage(state, pendingAgentMessageId: string, content, p)
	if state.pendingAgentMessageId ~= nil and state.pendingAgentMessageId ~= pendingAgentMessageId then
		local text = contentBlocksToText(state.pendingAgentMessageContent)
		if text ~= "" then
			local pendingAgentMessageSequenceIndex = state.pendingAgentMessageSequenceIndex
			if pendingAgentMessageSequenceIndex ~= nil then
				recordActivitySlotAtIndex(state, pendingAgentMessageSequenceIndex, { -- inferred equivalent call
					kind = "agent_message",
					text = text,
				})
			end
		end

		clearPendingAgentMessage(state) -- inferred equivalent call
	end
	local array = cloneArray(state.pendingAgentMessageContent) -- inferred equivalent call
	table.insert(array, content)
	state.pendingAgentMessageId = pendingAgentMessageId
	state.pendingAgentMessageContent = array
	if state.pendingAgentMessageSequenceIndex == nil then
		state.pendingAgentMessageSequenceIndex = getSequenceIndex(p) -- inferred equivalent call
	end
end

local function flushPendingAgentMessageToActivity(state)
	local text = contentBlocksToText(state.pendingAgentMessageContent)
	if text ~= "" then
		local pendingAgentMessageSequenceIndex = state.pendingAgentMessageSequenceIndex
		if pendingAgentMessageSequenceIndex ~= nil then
			recordActivitySlotAtIndex(state, pendingAgentMessageSequenceIndex, { kind = "agent_message", text = text }) -- inferred equivalent call
		end
	end
	clearPendingAgentMessage(state) -- inferred equivalent call
end

local function flushPendingAgentMessageToAssistant(state)
	local pendingAgentMessageId = state.pendingAgentMessageId
	if pendingAgentMessageId == nil then
		clearPendingAgentMessage(state) -- inferred equivalent call
		return
	end

	local assistantMessages = state.assistantMessages
	local assistantMessageOrder = state.assistantMessageOrder
	for _, v in state.pendingAgentMessageContent do
		assistantMessages, assistantMessageOrder = appendMessageContent(
			assistantMessages,
			assistantMessageOrder,
			pendingAgentMessageId,
			v
		)
	end
	state.assistantMessages = assistantMessages
	state.assistantMessageOrder = assistantMessageOrder
	state.assistantText = messageMapToText(assistantMessages, assistantMessageOrder)
	clearPendingAgentMessage(state) -- inferred equivalent call
end

local function extractRobloxMeta(data) -- 3 equivalent calls inferred from this helper
	local roblox = data._meta and data._meta._roblox
	return if typeof(roblox) == "table" then roblox else nil
end

local function recordEventMeta(p, sequenceNumber: number?, data)
	if typeof(sequenceNumber) ~= "number" or sequenceNumber < 0 then
		return
	end
	local robloxMeta = extractRobloxMeta(data) -- inferred equivalent call
	if robloxMeta == nil then
		return
	end

	local turnId = robloxMeta.turnId
	local emittedTime = robloxMeta.emittedTime
	local referenceId = robloxMeta.referenceId
	local flag = typeof(turnId) == "number" and turnId > 0
	local flag2 = typeof(emittedTime) == "string" and emittedTime ~= ""
	local flag3 = typeof(referenceId) == "string" and referenceId ~= ""
	if not flag and not flag2 and not flag3 then
		return
	end

	local clone
	if p.eventMetaBySequenceId ~= nil then
		clone = table.clone(p.eventMetaBySequenceId)
	else
		clone = {}
	end
	local clone2 = if clone[sequenceNumber] ~= nil then table.clone(clone[sequenceNumber]) else {}
	if flag then
		clone2.turnId = turnId
	end
	if flag2 then
		clone2.emittedTime = emittedTime
	end
	if flag3 then
		clone2.referenceId = referenceId
	end
	clone[sequenceNumber] = clone2
	p.eventMetaBySequenceId = clone
end

local function extractTurnId(data) -- 1 equivalent call inferred from this helper
	local robloxMeta = extractRobloxMeta(data) -- inferred equivalent call
	local turnId = if typeof(robloxMeta) == "table" then robloxMeta.turnId else nil
	return if typeof(turnId) == "number" and turnId > 0 then turnId else nil
end

local function extractReferenceId(node) -- 1 equivalent call inferred from this helper
	local robloxMeta = extractRobloxMeta(node) -- inferred equivalent call
	local referenceId = if typeof(robloxMeta) == "table" then robloxMeta.referenceId else nil
	return if typeof(referenceId) == "string" and referenceId ~= "" then referenceId else nil
end

local function applyToolCallUpdate(state, data, p)
	local toolCallId = data.toolCallId
	if typeof(toolCallId) ~= "string" or toolCallId == "" then
		return
	end

	local toolCall = state.toolCalls[toolCallId]
	local flag = toolCall == nil
	local clone = if toolCall ~= nil then table.clone(toolCall) else { toolCallId = toolCallId }
	if data.title ~= nil then
		clone.title = data.title
	end
	if data.kind ~= nil then
		clone.kind = data.kind
	end
	if data.status ~= nil then
		clone.status = data.status
	end
	if data.rawInput ~= nil then
		clone.rawInput = data.rawInput
	end
	if data.rawOutput ~= nil then
		clone.rawOutput = data.rawOutput
	end
	if data.content ~= nil then
		clone.content = data.content
	end
	local turnId = extractTurnId(data) -- inferred equivalent call
	if turnId ~= nil then
		clone.turnId = turnId
	end
	local referenceId = extractReferenceId(data) -- inferred equivalent call
	if referenceId ~= nil then
		clone.referenceId = referenceId
	end

	local clone2 = table.clone(state.toolCalls)
	clone2[toolCallId] = clone
	state.toolCalls = clone2
	if flag then
		state.toolCallCount += 1
	end
	if flag or not hasToolCallActivitySlot(state, toolCallId) then -- inferred equivalent call
		recordToolCallSequenceSlot(state, p, toolCallId) -- inferred equivalent call
	else
		refreshActivityItems(state) -- inferred equivalent call
	end
end

local function applyToolCallContentChunk(state, data, p)
	local toolCallId = data.toolCallId
	local content = data.content
	if typeof(toolCallId) ~= "string" or toolCallId == "" or typeof(content) ~= "table" then
		return
	end

	local toolCall = state.toolCalls[toolCallId]
	local flag = toolCall == nil
	local clone = if toolCall ~= nil then table.clone(toolCall) else { toolCallId = toolCallId }
	local cloneContent = clone.content
	local array = if cloneContent ~= nil then cloneArray(cloneContent) else {} -- inferred equivalent call
	table.insert(array, content)
	clone.content = array

	local clone2 = table.clone(state.toolCalls)
	clone2[toolCallId] = clone
	state.toolCalls = clone2
	if flag then
		state.toolCallCount += 1
	end
	if flag or not hasToolCallActivitySlot(state, toolCallId) then -- inferred equivalent call
		recordToolCallSequenceSlot(state, p, toolCallId) -- inferred equivalent call
	else
		refreshActivityItems(state) -- inferred equivalent call
	end
end

local function applySessionUpdate(p, data, p2)
	local sessionUpdate = data.sessionUpdate
	local clone = table.clone(p)
	local sequenceNumber = if p2 ~= nil then p2.sequenceNumber else nil
	recordEventMeta(clone, sequenceNumber, data)
	if clone.status == "queued" then
		clone.status = "streaming"
	end

	if
		sessionUpdate ~= "agent_message_chunk"
		and (not FFlagBuildExperienceThoughtStatus or sessionUpdate ~= "agent_thought_chunk")
	then
		if sessionUpdate == "state_change" and data.state == "idle" then
			flushPendingAgentMessageToAssistant(clone)
		else
			flushPendingAgentMessageToActivity(clone)
		end
	end

	if sessionUpdate == "agent_message" then
		local messageId = getMessageId(data) -- inferred equivalent call
		local content = data.content
		if messageId ~= nil and typeof(content) == "table" then
			clone.assistantMessages, clone.assistantMessageOrder = replaceMessageContent( -- inferred equivalent call
				clone.assistantMessages,
				clone.assistantMessageOrder,
				messageId,
				content
			)
			clone.assistantText = messageMapToText(clone.assistantMessages, clone.assistantMessageOrder)
		end
	elseif sessionUpdate == "agent_message_chunk" then
		local messageId = getMessageId(data) -- inferred equivalent call
		local content = data.content
		if messageId ~= nil and typeof(content) == "table" then
			appendPendingAgentMessage(clone, messageId, content, p2)
		end
	elseif sessionUpdate == "tool_call_update" then
		applyToolCallUpdate(clone, data, p2)
	elseif sessionUpdate == "tool_call_content_chunk" then
		applyToolCallContentChunk(clone, data, p2)
	elseif sessionUpdate == "state_change" then
		if data.state == "running" or data.state == "requires_action" then
			clone.status = "streaming"
		elseif data.state == "idle" then
			local stop_reason = data.stop_reason
			if typeof(stop_reason) == "string" then
				clone.stopReason = stop_reason
			else
				clone.stopReason = "end_turn"
			end
			clone.status = clone.stopReason == "cancelled" and "cancelled" or "succeeded"
			clone.isDone = true
		end
	elseif sessionUpdate == "agent_thought_chunk" then
		local content = data.content

		if
			FFlagBuildExperienceThoughtStatus
			and typeof(content) == "table"
			and typeof(content.text) == "string"
			and content.text ~= ""
		then
			clone.latestThought = { messageId = getMessageId(data), text = content.text } -- inferred equivalent call
			recordActivitySlot(clone, p2, { kind = "thought", text = content.text }) -- inferred equivalent call
		end
	elseif sessionUpdate == "session_info_update" then
		clone.infoUpdate = { title = data.title }
	end
	return clone
end

return {
	applySessionUpdate = applySessionUpdate,
	createEmptyTurnState = createEmptyTurnState,
	extractTurnId = extractTurnId,
}