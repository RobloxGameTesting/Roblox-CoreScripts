local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local SignalsReact = require(parent.SignalsReact)
local Constants = require(UserSearch.Common.Constants)
local RODUX_KEY = Constants.RODUX_KEY
local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local getDeepValue = LuaSocialLibrariesDeps.SocialLibraries.config({}).Dictionary.getDeepValue
local FFlagSduiUserSearchTile = require(parent.SharedFlags).FFlagSduiUserSearchTile

local FFlagUserSearchRefreshPendingFriendshipStatus = require(UserSearch.Flags.FFlagUserSearchRefreshPendingFriendshipStatus)
local useGetFriendshipStatus = require(parent.FriendsHydrationReact).useGetFriendshipStatus
local FollowingStore = require(parent.DataHydration.Following).FollowingStore
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore
local friendsStore = require(parent.DataHydration).Friends.FriendsStore.get()

local v = { skipFetch = true }

local function useRefetchPendingFriendshipStatus(localUserId: string) -- 2 equivalent calls inferred from this helper
	React.useEffect(function()
		local friendshipStatus = friendsStore.GetFriendshipStatus(localUserId, v)
		if friendshipStatus and friendshipStatus.data(false) == Enum.FriendStatus.FriendRequestSent then
			friendsStore.RefetchFriendshipStatus(localUserId)
		end
	end, { localUserId })
end

local function useRelationshipSelector(localUserId: string)
	if FFlagSduiUserSearchTile then
		local status = useGetFriendshipStatus(localUserId)
		if FFlagUserSearchRefreshPendingFriendshipStatus then
			useRefetchPendingFriendshipStatus(localUserId) -- inferred equivalent call
		end
		local isFollowing = React.useMemo(function()
			return FollowingStore.get().GetIsFollowing(localUserId)
		end, { localUserId })
		local signalState = SignalsReact.useSignalState(isFollowing.data)
		local signalState2 = SignalsReact.useSignalState(LocalUserIdStore.getCurrentUserId)

		return {
			status = status,
			following = signalState == true,
			isMyself = signalState2 == localUserId,
		}
	end

	local status = useGetFriendshipStatus(localUserId, v)
	if FFlagUserSearchRefreshPendingFriendshipStatus then
		useRefetchPendingFriendshipStatus(localUserId) -- inferred equivalent call
	end

	return useSelector(function(p)
		local deepValue = getDeepValue(
			p,
			string.format("%s.Friends.followings.followingStatuses.%s", RODUX_KEY, localUserId)
		) or {}

		return {
			status = status,
			following = deepValue.isFollowing or false,
			isMyself = p.LocalUserId == localUserId,
		}
	end)
end

return useRelationshipSelector