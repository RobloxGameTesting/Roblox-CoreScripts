local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local dependencies = require(FriendsLanding.dependencies)

local RoduxPresence = dependencies.RoduxPresence
local PresenceType = RoduxPresence.Enums.PresenceType
local isUserInGame = require(script.Parent.isUserInGame)

return function(p)
	if not p then
		return nil
	end
	assert(p, "")

	local userPresenceType = p.userPresenceType

	if userPresenceType == PresenceType.InGame then
		return isUserInGame(p) and PresenceType.InGame or PresenceType.Online
	end
	return userPresenceType
end