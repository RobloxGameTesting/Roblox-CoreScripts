local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)
local UserModel = dependencies.UserModel

return function(p): string
	local presence = p.presence
	local lastLocation = p.lastLocation

	if presence == UserModel.PresenceType.OFFLINE then
		return "Common.Presence.Label.Offline"
	elseif presence == UserModel.PresenceType.ONLINE then
		return "Common.Presence.Label.Online"
	elseif presence == UserModel.PresenceType.IN_GAME or presence == UserModel.PresenceType.IN_STUDIO then
		if lastLocation then
			return tostring(lastLocation)
		end
		return "Common.Presence.Label.Online"
	end

	return ""
end