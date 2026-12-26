local AcpProtocol = require(script.Parent.Parent.Acp.AcpProtocol)
local createTurnHandle = require(script.Parent.Parent.createTurnHandle)
local types = require(script.Parent.Parent.types)

local set = {
	agent_message = true,
	agent_message_chunk = true,
	tool_call_update = true,
	tool_call_content_chunk = true,
	state_change = true,
}

local function getHistorySequenceId(update) -- 1 equivalent call inferred from this helper
	local sequenceId = update.sequenceId
	return if typeof(sequenceId) == "number" then sequenceId else nil
end

local function isAssistantSessionUpdate(update): boolean -- 1 equivalent call inferred from this helper
	local sessionUpdate = update.sessionUpdate
	return typeof(sessionUpdate) == "string" and set[sessionUpdate] == true
end

local function orderHistoryItems(updates)
	local result = {}
	for originalIndex, update in updates do
		table.insert(result, {
			update = update,
			originalIndex = originalIndex,
			sequenceId = getHistorySequenceId(update), -- inferred equivalent call
		})
	end

	table.sort(result, function(a, b): boolean
		if a.sequenceId ~= nil and b.sequenceId ~= nil then
			return a.sequenceId < b.sequenceId
		end
		return a.originalIndex < b.originalIndex
	end)

	return result
end

local function ingestSessionHistory(p, sessionId: string, items, p2: number?)
	assert(typeof(sessionId) == "string" and sessionId ~= "", "sessionId is required")
	local activeTurnInternals = p.getActiveTurnInternals(sessionId)
	if activeTurnInternals == nil then
		return {}
	end

	local sequenceIds = {}
	for _, v in orderHistoryItems(items) do
		local sequenceId = v.sequenceId
		if sequenceId ~= nil and (p2 == nil or sequenceId > p2) then
			if if isAssistantSessionUpdate(v.update) then activeTurnInternals.dispatchFrame({ -- inferred equivalent call
				kind = "notification",
				notification = {
					method = AcpProtocol.Notifications.SessionUpdate,
					params = { sessionId = sessionId, update = v.update },
				},
			}, { sequenceNumber = sequenceId }, false) else activeTurnInternals.noteProcessedSequenceNumber(sequenceId) then
				table.insert(sequenceIds, sequenceId)
			end
			if activeTurnInternals.isDone() then
				p.onTurnDone(activeTurnInternals)
				break
			end
		end
	end
	return sequenceIds
end

return { ingestSessionHistory = ingestSessionHistory }