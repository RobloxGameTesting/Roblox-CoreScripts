local SocialCommon = script:FindFirstAncestor("SocialCommon")
local parent = SocialCommon.Parent

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local getMutualFriendsText = require(SocialCommon.Utils.getMutualFriendsText)

return function(p: number)
	local localized = useLocalization({
		singularMutualConnection = "Feature.Friends.Label.MutualFriendTitle",
		mutualConnections = {
			"Feature.Friends.Label.MutualFriendsTitle",
			numConnections = p,
		},
	})

	return getMutualFriendsText({
		mutualFriendsCount = p,
		localized = localized,
	})
end