local function extractFieldsFromUserEntry(p)
	if not p then
		return {}
	end

	local userPresenceType = p.presence and p.presence.userPresenceType or ""

	local friendStatus = p.isFriend and "friend" or "notFriend"

	local universeId
	if p.presence and p.presence.universeId and p.presence.universeId ~= "" then
		universeId = p.presence.universeId
	else
		universeId = "-1"
	end

	return {
		presence = userPresenceType,
		friendStatus = friendStatus,
		presenceUniverseId = universeId,
	}
end

return { extractFieldsFromUserEntry = extractFieldsFromUserEntry }