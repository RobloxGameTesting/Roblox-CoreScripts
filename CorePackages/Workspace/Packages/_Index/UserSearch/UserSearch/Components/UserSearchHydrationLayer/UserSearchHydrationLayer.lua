local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)

local useMatchSearchPagination = require(UserSearch.Utils.useMatchSearchPagination)

local usePaginatedProfileInsightsFetch = require(script.Parent.Parent.ProfileInsightsContextFetchWrapper.usePaginatedProfileInsightsFetch)
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local NetworkingPresence = require(UserSearch.Networking.NetworkingPresence)
local LocalTypes = require(UserSearch.Common.LocalTypes)
local HydrateFollowingStatuses = require(UserSearch.Thunks.HydrateFollowingStatuses)

local FFlagPlayerSearchEnableOnlineFrequents = require(parent.SharedFlags).FFlagPlayerSearchEnableOnlineFrequents

local FFlagPlayerSearchEnableOnlineFrequentsForAll = require(parent.SharedFlags).FFlagPlayerSearchEnableOnlineFrequentsForAll
local FFlagUserSearchClassmatesInsight = require(parent.SharedFlags).FFlagUserSearchClassmatesInsight
local FFlagUserSearchPresenceStoreMigration = require(UserSearch.Flags.FFlagUserSearchPresenceStoreMigration)
local FFlagSduiUserSearchTile = require(parent.SharedFlags).FFlagSduiUserSearchTile

local friendsStore = require(parent.DataHydration).Friends.FriendsStore.get()

local followingStore =
	if FFlagSduiUserSearchTile then require(parent.DataHydration.Following).FollowingStore.get() else nil

local profileInsightsStore =
	if FFlagSduiUserSearchTile then require(parent.DataHydration.ProfileInsights).ProfileInsightsStore.get() else nil

local GraphQLServer = require(parent.GraphQLServer)

local function UserSearchHydrationLayer(data)
	local dispatch = useDispatch()
	local matchSearchPagination = useMatchSearchPagination({ users = data.users })
	local mappedProfilesInsights = {}
	if not FFlagSduiUserSearchTile then
		mappedProfilesInsights = usePaginatedProfileInsightsFetch({
			users = data.users or {},
			searchKeyword = data.searchParameters.searchKeyword,
			rankingStrategy = (
				FFlagPlayerSearchEnableOnlineFrequents and data.enableOnlineFrequents
				or FFlagPlayerSearchEnableOnlineFrequentsForAll
			)
				and "profile_info_boost"
				or nil,
		}) or {}
	end

	local result = React.useMemo(function()
		return Cryo.List.map(matchSearchPagination, function(p)
			return p.id
		end)
	end, { data.users })

	React.useEffect(function()
		if not FFlagUserSearchPresenceStoreMigration then
			dispatch(NetworkingPresence.GetPresencesFromUserIds.API(result))
		end
		if FFlagSduiUserSearchTile then
			local rankingStrategy = FFlagPlayerSearchEnableOnlineFrequentsForAll and "profile_info_boost" or nil
			local v = {
				rankingStrategy = rankingStrategy,
				count = if FFlagUserSearchClassmatesInsight and rankingStrategy then 3 else nil,
			}
			for _, v2 in result do
				followingStore.GetIsFollowing(v2)
				profileInsightsStore.GetProfileInsight(v2, v)
			end
		else
			dispatch(HydrateFollowingStatuses(result))
		end
		for _, v in result do
			friendsStore.GetFriendshipStatus(v)
		end
	end, { result })

	return data.renderComponent({ mappedProfilesInsights = mappedProfilesInsights })
end

return UserSearchHydrationLayer