local LegacyFriendsRodux = script:FindFirstAncestor("LegacyFriendsRodux")
local SetFriendCount = require(LegacyFriendsRodux.Actions).SetFriendCount

return function(value, p)
	value = value or 0

	if p.type == SetFriendCount.name then
		value = p.count
	end

	return value
end