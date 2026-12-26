local UserLib = script:FindFirstAncestor("UserLib")
local parent = UserLib.Parent

local ReceivedUserPresence = require(UserLib.Actions.ReceivedUserPresence)
local updateFriendPresenceCounts = require(parent.LegacyFriendsRodux).Actions.UpdateFriendPresenceCounts
local WebPresenceMap = require(UserLib.Enum.WebPresenceMap)

return function(items, object)
	for _, item in pairs(items) do
		local user = object:getState().Users[tostring(item.userId)]
		local universeId = user and user.universeId or nil

		local universeId2 = item.universeId

		object:dispatch(
			ReceivedUserPresence(
				tostring(item.userId),
				WebPresenceMap[item.userPresenceType],
				item.lastLocation,
				item.placeId and tostring(item.placeId) or nil,
				item.rootPlaceId and tostring(item.rootPlaceId) or nil,
				item.gameId and tostring(item.gameId) or nil,
				item.lastOnline and tostring(item.lastOnline) or nil,
				universeId2,
				universeId
			)
		)
	end

	local byPresence = {}
	for _, user in pairs(object:getState().Users) do
		if user.isFriend and user.presence then
			local v = byPresence[user.presence] or 0
			byPresence[user.presence] = v + 1
		end
	end
	object:dispatch(updateFriendPresenceCounts(byPresence))
end