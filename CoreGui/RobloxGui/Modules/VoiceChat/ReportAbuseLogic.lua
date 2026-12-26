local VoiceChatServiceManager = require(script.Parent.VoiceChatServiceManager)

local methodsOfAbuse = {
	voice = "voice",
	text = "text",
	other = "other",
}

function GetDefaultMethodOfAbuse(player, object)
	if player then
		local recentUsersInteractionData = object:getRecentUsersInteractionData()
		local userId = tostring(player.UserId)
		local entry = recentUsersInteractionData[userId]
		return if entry then methodsOfAbuse.voice else methodsOfAbuse.text
	end

	local mutedAnyone = object:GetMutedAnyone()
	return if mutedAnyone then methodsOfAbuse.voice else methodsOfAbuse.text
end

return {
	MethodsOfAbuse = methodsOfAbuse,
	GetDefaultMethodOfAbuse = GetDefaultMethodOfAbuse,
}