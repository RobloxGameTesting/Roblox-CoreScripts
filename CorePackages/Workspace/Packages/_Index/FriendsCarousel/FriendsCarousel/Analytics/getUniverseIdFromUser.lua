local FriendsCarousel = script:FindFirstAncestor("FriendsCarousel")
local parent = FriendsCarousel.Parent

local GraphQLServer = require(parent.GraphQLServer)

local LocalTypes = require(FriendsCarousel.Common.LocalTypes)

return function(data)
	local universeId
	if data.__typename == "Friend" then
		local presence = data.presence or {}
		universeId = if presence.universeId then tonumber(presence.universeId) else nil
	elseif data.isFriendWithUser then
		universeId = data.universeId
	end

	return universeId
end