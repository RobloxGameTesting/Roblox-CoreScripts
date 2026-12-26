local function normalizeParticipants(participants)
	if type(participants) ~= "table" then
		return participants
	end

	local result = {}
	for k, id in participants do
		result[k] = if type(id) == "table" then id else { id = tostring(id) }
	end

	return result
end

local function normalizeConversationForTelemetry(p)
	local clone = table.clone(p)
	clone.participants = normalizeParticipants(p.participants)
	return clone
end

return normalizeConversationForTelemetry