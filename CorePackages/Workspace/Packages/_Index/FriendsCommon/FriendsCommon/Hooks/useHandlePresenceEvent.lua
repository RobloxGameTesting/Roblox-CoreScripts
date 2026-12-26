local FriendsCommon = script:FindFirstAncestor("FriendsCommon")
local parent = FriendsCommon.Parent

local React = require(parent.React)

local ApolloFriends = require(parent.ApolloFriends)

local ApolloLocalState = require(parent.ApolloLocalState)
local queries = ApolloLocalState.queries

local SocialCommon = require(parent.SocialCommon)
local userIdExists = SocialCommon.Utils.userIdExists

local ApolloClient = require(parent.ApolloClient)
local useQuery = ApolloClient.useQuery
local useApolloClient = ApolloClient.useApolloClient

local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId

local handlePresenceEventWithScores = require(FriendsCommon.EventHandlers.handlePresenceEventWithScores)

local function useHandlePresenceEvent()
	local localUserId = useLocalUserId()

	local apolloClient = useApolloClient()

	local onlineFriendsRef = useQuery(queries.onlineFriendsByUserId, {
		skip = not userIdExists(localUserId),
		notifyOnNetworkStatusChange = true,
		variables = {
			userId = localUserId,
			sort = ApolloFriends.Enums.Sort.FriendshipScore,
		},
	})

	local handleNewEvent = React.useCallback(function(updatedPresences, updatedSortScores, rtnMessageId)
		handlePresenceEventWithScores({
			localUserId = localUserId,
			apolloClient = apolloClient,
			onlineFriendsRef = onlineFriendsRef,
			updatedPresences = updatedPresences,
			updatedSortScores = updatedSortScores,
			rtnMessageId = rtnMessageId,
		})
	end, { localUserId, apolloClient, onlineFriendsRef })

	local refetchOnlineFriends = React.useCallback(function()
		return onlineFriendsRef.refetch()
	end, { onlineFriendsRef })

	return {
		handleNewEvent = handleNewEvent,
		refetchOnlineFriends = refetchOnlineFriends,
	}
end

return useHandlePresenceEvent