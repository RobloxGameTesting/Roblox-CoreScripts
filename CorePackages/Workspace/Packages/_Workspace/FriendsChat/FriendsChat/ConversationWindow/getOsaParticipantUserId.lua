local getLocalUserId = require(script.Parent.Parent.Utils.getLocalUserId)

local function getOtherParticipantUserId(participants): string?
	if participants == nil then
		return nil
	end
	local localUserId = getLocalUserId()
	local text = if localUserId ~= nil then tostring(localUserId) else nil
	for _, participant in participants do
		if tostring(participant) ~= text then
			return tostring(participant)
		end
	end
	return nil
end

local function getOsaParticipantUserId(data)
	local isFriends = data
		and data.type == "one_to_one"
		and (
			data.source == "friends"
			or data.osaAcknowledgementStatus == "acknowledged"
			or data.osaAcknowledgementStatus == "unacknowledged"
		)

	return if isFriends and data then getOtherParticipantUserId(data.participants) else nil
end

return getOsaParticipantUserId