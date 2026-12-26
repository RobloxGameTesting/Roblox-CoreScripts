local FriendsMenu = script:FindFirstAncestor("FriendsMenu")
local parent = FriendsMenu.Parent

local RoactAppExperiment = require(parent.RoactAppExperiment)

local useUserExperiment = RoactAppExperiment.useUserExperiment

local defineFastString = game:DefineFastString("SortInvitesByScoreExperimentLayer", "Social.Friends")

return {
	FFlagEnableSortInvitesByScoreExperiment = game:DefineFastFlag("EnableSortInvitesByScoreExperiment", false),

	FFlagSortInvitesByScoreEnabledForAll = game:DefineFastFlag("SortInvitesByScoreEnabledForAll", false),

	useSortInvitesByScoreExperiment = function()
		local userExperiment = useUserExperiment({ defineFastString }, function(dict)
			local v = dict[defineFastString] or {}
			return v.sortInvitesByScore
		end)

		return userExperiment
	end,
}