local SocialTabsPage = script:FindFirstAncestor("SocialTabsPage")
local parent = SocialTabsPage.Parent

local React = require(parent.React)
local ProfileInsights = require(parent.ProfileInsights)
local useSignalProfileInsightsByUserId = ProfileInsights.useSignalProfileInsightsByUserId

local usePageSize = require(SocialTabsPage.Hooks.usePageSize)

local function useMutualsList(userId: string)
	local pageSize = usePageSize()

	local signalProfileInsightsByUserId, isLoading = useSignalProfileInsightsByUserId({
		userId = userId,
		rankingStrategy = "tc_info_boost",
	})

	local mutualFriends = if signalProfileInsightsByUserId and signalProfileInsightsByUserId.mutualFriends
		then signalProfileInsightsByUserId.mutualFriends
		else {}

	local state, setState = React.useState(pageSize)

	React.useEffect(function()
		setState(pageSize)
	end, { userId, pageSize })

	local mutualFriends2 = React.useMemo(function()
		local mutualFriends2 = {}
		for i = 1, math.min(state, #mutualFriends) do
			table.insert(mutualFriends2, mutualFriends[i])
		end
		return mutualFriends2
	end, { mutualFriends, state })

	local hasMore = state < #mutualFriends

	local loadMore = React.useCallback(function()
		setState(function(x: number)
			return math.min(x + pageSize, #mutualFriends)
		end)
	end, { mutualFriends, pageSize })

	return {
		mutualFriends = mutualFriends2,
		isLoading = isLoading,
		hasMore = hasMore,
		loadMore = loadMore,
		totalCount = #mutualFriends,
	}
end

return useMutualsList