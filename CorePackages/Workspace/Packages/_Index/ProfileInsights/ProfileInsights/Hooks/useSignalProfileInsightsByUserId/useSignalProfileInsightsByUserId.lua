local ProfileInsights = script:FindFirstAncestor("ProfileInsights")
local parent = ProfileInsights.Parent

local ProfileInsightsStore = require(ProfileInsights["data-hydration"].ProfileInsightsStore)

local SignalsReact = require(parent.SignalsReact)
local React = require(parent.React)

local FFlagAddFriendsPageTrustedFriendRequestSection = require(parent.SharedFlags).FFlagAddFriendsPageTrustedFriendRequestSection

local function useSignalProfileInsightsByUserId(data)
	local profileInsights = React.useMemo(function()
		return ProfileInsightsStore(false).getProfileInsightsByUserId({
			userIds = { data.userId },
			rankingStrategy = data.rankingStrategy,
			skipFetch = if FFlagAddFriendsPageTrustedFriendRequestSection then data.skipFetch else nil,
			forceFetch = data.forceFetch,
		})
	end, { data.userId, data.rankingStrategy, data.skipFetch, data.forceFetch })

	local signalState = SignalsReact.useSignalState(profileInsights(false).data.getProfileInsights)

	local result = React.useMemo(function()
		for _, state in signalState do
			if state.targetUserId == data.userId then
				return state
			end
		end
		return {}
	end, { signalState })

	return result, profileInsights(false).status == "fetching"
end

return useSignalProfileInsightsByUserId