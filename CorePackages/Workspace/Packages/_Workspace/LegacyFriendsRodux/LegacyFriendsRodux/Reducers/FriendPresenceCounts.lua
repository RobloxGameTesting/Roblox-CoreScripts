local LegacyFriendsRodux = script:FindFirstAncestor("LegacyFriendsRodux")
local parent = LegacyFriendsRodux.Parent

local Cryo = require(parent.Cryo)
local UpdateFriendPresenceCounts = require(LegacyFriendsRodux.Actions).UpdateFriendPresenceCounts

return function(options, p)
	options = options or {}

	if p.type == UpdateFriendPresenceCounts.name then
		options = Cryo.Dictionary.join({}, p.presenceCounts)
	end

	return options
end