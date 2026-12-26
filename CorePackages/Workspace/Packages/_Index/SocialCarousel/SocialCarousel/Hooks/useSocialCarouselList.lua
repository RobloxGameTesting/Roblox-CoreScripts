local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local FriendsCommon = require(parent.FriendsCommon)
local GameJoinCard = require(parent.GameJoinCard)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local Responsive = require(parent.Responsive)
local tutils = require(parent.tutils)

local useFriendsListOrderedByPresence = FriendsCommon.Hooks.useFriendsListOrderedByPresence
local usePrefetchInGameFriendsMedia = GameJoinCard.usePrefetchInGameFriendsMedia
local useGetFriendRequests = require(SocialCarousel.Hooks.useGetFriendRequests)
local useGetRecommendations = require(SocialCarousel.Hooks.useGetRecommendations)
local getDeepValue = require(SocialCarousel.Utils.getDeepValue)
local Enums = require(SocialCarousel.Common.Enums)
local Constants = require(SocialCarousel.Common.Constants)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local usePreferredInput = Responsive.usePreferredInput
local useIsSpatial = Responsive.useIsSpatial

local useGetFriendsCountByUserId = require(parent.FriendsHydrationReact).useGetFriendsCountByUserId
local useSignalState = require(parent.SignalsReact).useSignalState
local FriendsRequestsStore = require(parent.DataHydration.FriendsRequests).FriendsRequestsStore

local Flags = require(SocialCarousel.Flags)
local FIntSocialCarouselShowRecsLimit = Flags.FIntSocialCarouselShowRecsLimit
local FFlagSocialCarouselShowLoadingSkeleton = require(SocialCarousel.Flags.FFlagSocialCarouselShowLoadingSkeleton)
local SharedFlags = require(parent.SharedFlags)
local FFlagShowRequestsInCarouselForAllUsers = SharedFlags.FFlagShowRequestsInCarouselForAllUsers
local FFlagSocialCarouselShareQREnabled = SharedFlags.FFlagSocialCarouselShareQREnabled
local FIntFriendsCarouselInitialFetchSize = SharedFlags.FIntFriendsCarouselInitialFetchSize

local defineFastFlag = game:DefineFastFlag("PrefetchFriendGameMedia", false)
local FFlagSocialCarouselStableSelectors = require(SocialCarousel.Flags.FFlagSocialCarouselStableSelectors)

local FFlagSocialCarouselFriendRequestCountSignals = require(SocialCarousel.Flags.FFlagSocialCarouselFriendRequestCountSignals)

local Tile = Enums.Tile
local TileGroup = Enums.TileGroup

local list = {
	{ tileGroup = TileGroup.AddFriends },
	{ tileGroup = TileGroup.FriendsListWithRecommendations },
}
if FFlagShowRequestsInCarouselForAllUsers then
	table.insert(list, { tileGroup = TileGroup.FriendRequests })
end

local v = { skipFetch = true }

return function(p: string?, p2)
	local v2 = p2 or list
	local userId = useLocalUserId()
	local tiles = useGetRecommendations(userId)

	local friendsListOrderedByPresence = useFriendsListOrderedByPresence({
		userId = userId,
		pageSize = FIntFriendsCarouselInitialFetchSize,
	})

	if defineFastFlag then
		usePrefetchInGameFriendsMedia(friendsListOrderedByPresence.onlineFriends)
	end

	local isDirectional = usePreferredInput() == Responsive.Input.Directional

	local isSpatial = if FFlagSocialCarouselShareQREnabled then useIsSpatial() else false

	local friendRequestCount = if FFlagSocialCarouselFriendRequestCountSignals
		then useSignalState(React.useMemo(function()
			return FriendsRequestsStore.get().getFriendsRequestCount()
		end, {}).data) or 0
		else useSelector(function(p3)
			return {
				friendRequestCount = getDeepValue(
					p3,
					string.format("%s.Friends.requests.receivedCount", p or Constants.RODUX_KEY)
				) or 0,
			}
		end, if FFlagSocialCarouselStableSelectors then tutils.shallowEqual else nil).friendRequestCount

	local userId2 = tostring(userId or "")
	local friendCount = useGetFriendsCountByUserId(userId2, v) or 0

	local result = false
	if FFlagShowRequestsInCarouselForAllUsers then
		result = React.useMemo(function(): boolean
			for _, v in v2 do
				if v.tileGroup == TileGroup.FriendRequests then
					return true
				end
			end
			return false
		end, { v2 })
	end

	local getFriendRequests = if FFlagShowRequestsInCarouselForAllUsers
		then useGetFriendRequests(result and friendCount < FIntFriendsCarouselInitialFetchSize)
		else nil

	local v3 = isDirectional and friendCount <= FIntSocialCarouselShowRecsLimit
	local tiles2 = getFriendRequests
	local v4 = if FFlagShowRequestsInCarouselForAllUsers then friendCount else nil

	if FFlagShowRequestsInCarouselForAllUsers then
		local len = if v3 then #tiles else 0

		local sum = #friendsListOrderedByPresence.onlineFriends + #friendsListOrderedByPresence.offlineFriends
		local max = math.max(friendCount, sum)
		v4 = max

		local clamped = math.max(FIntFriendsCarouselInitialFetchSize - max - len, 0)
		tiles2 = React.useMemo(
			function()
				if #getFriendRequests == 0 then
					return getFriendRequests
				end

				local idSet = {}
				for _, onlineFriend in friendsListOrderedByPresence.onlineFriends do
					idSet[tostring(onlineFriend.id)] = true
				end
				for _, offlineFriend in friendsListOrderedByPresence.offlineFriends do
					idSet[tostring(offlineFriend.id)] = true
				end
				if v3 then
					for _, tile in tiles do
						idSet[tostring(tile.id)] = true
					end
				end

				local getFriendRequests2 = {}
				for _, getFriendRequest in getFriendRequests do
					if #getFriendRequests2 >= clamped then
						break
					end
					if not idSet[tostring(getFriendRequest.id)] then
						table.insert(getFriendRequests2, getFriendRequest)
					end
				end

				return getFriendRequests2
			end,
			{
				friendsListOrderedByPresence.onlineFriends,
				friendsListOrderedByPresence.offlineFriends,
				tiles,
				getFriendRequests,
				v3,
				clamped,
			}
		)
	end

	local v5 = friendCount == 0 and not isDirectional
	local v6 = FFlagSocialCarouselShareQREnabled and friendCount == 0 and not isDirectional and not isSpatial
	if FFlagShowRequestsInCarouselForAllUsers then
		local flag = v4 == 0
		local flag2 = #tiles2 > 0
		v5 = v5 and flag and not flag2
		v6 = v6 and flag and not flag2
	end

	local dict = React.useMemo(
		function()
			local dict = {
				[TileGroup.FriendsList] = {
					{ tiles = friendsListOrderedByPresence.onlineFriends, tileType = Tile.Friend },
					{ tiles = friendsListOrderedByPresence.offlineFriends, tileType = Tile.Friend },
				},
				[TileGroup.FriendsListWithRecommendations] = {
					{ tiles = friendsListOrderedByPresence.onlineFriends, tileType = Tile.Friend },
					if v3 then { tiles = tiles, tileType = Tile.Recommendation } else nil,

					{ tiles = friendsListOrderedByPresence.offlineFriends, tileType = Tile.Friend },
				},
				[TileGroup.AddFriends] = {
					{ tileType = Tile.AddFriends },
					if v6 then { tileType = Tile.ShareQR } else nil,
					if v5 then { tileType = Tile.FriendsHint } else nil,
				},
				[TileGroup.StartSquad] = {
					{ tileType = Tile.StartSquad },
				},
			}
			if FFlagShowRequestsInCarouselForAllUsers then
				dict[TileGroup.FriendRequests] = {
					{ tiles = tiles2, tileType = Tile.FriendRequest },
				}
			end
			return dict
		end,
		{
			friendsListOrderedByPresence.onlineFriends,
			friendsListOrderedByPresence.offlineFriends,
			tiles,
			if FFlagShowRequestsInCarouselForAllUsers then tiles2 else nil,
			v3,
			v5,
			if FFlagSocialCarouselShareQREnabled then v6 else nil,
		}
	)

	local tiles3 = React.useMemo(function()
		local result = {}
		for _, v in v2 do
			local entry = dict[v.tileGroup]
			for _, v7 in entry do
				if v7 then
					if v7.tiles then
						for _, tile in v7.tiles do
							table.insert(
								result,
								Cryo.Dictionary.join(tile, { tileType = v7.tileType, onActivated = v.onActivated })
							)
						end
					else
						table.insert(result, { tileType = v7.tileType, onActivated = v.onActivated })
					end
				end
			end
		end

		return result
	end, { dict, v2 })

	return {
		tiles = tiles3,
		friendCount = friendCount,
		friendRequestCount = friendRequestCount,
		friendRequests = if FFlagShowRequestsInCarouselForAllUsers then tiles2 else nil,
		recommendationCount = #tiles,
		refreshFriendsList = friendsListOrderedByPresence.refreshFriendsData,
		isLoading = FFlagSocialCarouselShowLoadingSkeleton and friendsListOrderedByPresence.isLoading,
	}
end