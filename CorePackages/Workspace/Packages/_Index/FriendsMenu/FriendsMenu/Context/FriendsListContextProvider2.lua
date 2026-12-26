local Players = game:GetService("Players")

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local utils = parent2.utils
local FriendsMenuDependencies = require(parent2.FriendsMenuDependencies)

local React = require(parent3.React)
local UserLib = require(parent3.UserLib)
local RoactUtils = require(parent3.RoactUtils)
local UserProfiles = require(parent3.UserProfiles)
local FriendsCommon = require(parent3.FriendsCommon)
local Cryo = require(parent3.Cryo)
local GraphQLServer = require(parent3.GraphQLServer)

local Constants = UserLib.Utils.Constants
local ThumbnailRequest = UserLib.Utils.ThumbnailRequest
local PreloadUsersThumbnail = UserLib.Thunks.PreloadUsersThumbnail

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local sortFriendsByCorrectedPresenceAndRank = FriendsMenuDependencies.sortFriendsByCorrectedPresenceAndRank
local networkImpl = FriendsMenuDependencies.networkImpl
local presenceType = GraphQLServer.types.PresenceType
local GetFriendsSearch = require(parent2.Requests.GetFriendsSearch)
local Constants2 = require(parent2.Constants)
local SortInvitesByScoreIXP = require(parent2.Experiments.SortInvitesByScoreIXP)

local FriendsListContext = require(parent.FriendsListContext)
local useFriendsListOrderedByPresence = FriendsCommon.Hooks.useFriendsListOrderedByPresence
local generateDummyFriends = require(utils.generateDummyFriends)

local FFlagFilterOutDeletedAccountsGameInvites = require(parent2.Flags.FFlagFilterOutDeletedAccountsGameInvites)
local FFlagGameInviteHidePresenceOnLegacyList = require(parent3.SharedFlags).FFlagGameInviteHidePresenceOnLegacyList

local UserModel = UserLib.Models.UserModel
local v = {}
v.InviteAvatarThumbnailType = Constants.RbxAvatarThumbnailTypesFromEnum.HeadShot
v.InviteAvatarThumbnailSize = Constants.RbxThumbnailSizes.Size150x150
v.InviteAvatarRbxthumbType = Constants.RbxthumbTypes.AvatarHeadShot

v.ThumbnailRequest = {
	InviteToGame = { ThumbnailRequest.fromData(
			v.InviteAvatarThumbnailType,
			v.InviteAvatarThumbnailSize
		) },
}

local function FriendsListContextProvider2(props)
	local sortInvitesByScoreExperiment = if SortInvitesByScoreIXP.FFlagEnableSortInvitesByScoreExperiment
		then SortInvitesByScoreIXP.useSortInvitesByScoreExperiment()
		else nil

	local v2 = if props.networkImplOverride then props.networkImplOverride else networkImpl

	local userId = if Players.LocalPlayer then tostring(Players.LocalPlayer.UserId) else "0"
	local dispatch = useDispatch()
	local searchFriendsString, setSearchFriendsString = React.useState("")
	local state, setState = React.useState(true)
	local v3 = {}
	local friends, setFriends = React.useState((generateDummyFriends(10)))

	local friendsListOrderedByPresence = useFriendsListOrderedByPresence({
		userId = userId,
		pageSize = 50,
		shouldListenToPresenceUpdates = false,
	})
	local userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
		userIds = {},
		query = UserProfiles.Queries.userProfilesCombinedNameAndUsernameByUserIds,
	})

	local function fn(userIds, byId)
		dispatch(PreloadUsersThumbnail(userIds, v.ThumbnailRequest.InviteToGame, nil))

		userProfilesFetch:fetchMore({
			variables = { userIds = userIds },
		}):andThen(function(p)
			local list = {}
			for _, id in userIds do
				if props.excludedFriendsSet and props.excludedFriendsSet[id] then
					continue
				end
				local presence = UserModel.PresenceType.OFFLINE
				local lastLocation
				local universeId
				for _, onlineFriend in friendsListOrderedByPresence.onlineFriends do
					if id == onlineFriend.id then
						if not onlineFriend.presence then
							break
						end
						local userPresenceType = onlineFriend.presence.userPresenceType
						if userPresenceType == presenceType.InGame then
							presence = UserModel.PresenceType.IN_GAME
						elseif userPresenceType == presenceType.Online then
							presence = UserModel.PresenceType.ONLINE
						elseif userPresenceType == presenceType.InStudio then
							presence = UserModel.PresenceType.IN_STUDIO
						end
						lastLocation = onlineFriend.presence.lastLocation
						if not FFlagGameInviteHidePresenceOnLegacyList then
							break
						end
						local presenceUniverseId = onlineFriend.presence.universeId
						universeId = if presenceUniverseId ~= nil then tostring(presenceUniverseId) else nil
						break
					end
				end

				for _, userProfile in p.data.userProfiles do
					if
						(
							not FFlagFilterOutDeletedAccountsGameInvites
							or userProfile.names.username ~= Constants2.NameAccountDeleted
						)
						and userProfile.id == id
					then
						table.insert(list, {
							id = id,
							presence = presence,
							lastLocation = lastLocation,
							universeId = universeId,
							displayName = userProfile.names.combinedName,
							name = userProfile.names.username,
							friendRank = if sortInvitesByScoreExperiment or SortInvitesByScoreIXP.FFlagSortInvitesByScoreEnabledForAll
								then byId and byId[id]
								else nil,
						})

						break
					end
				end
			end

			table.sort(list, sortFriendsByCorrectedPresenceAndRank)
			setFriends(list)
			setState(false)
		end)
			:catch(function(err)
				print("error", err)
				setState(false)
			end)

		return if v3 then Cryo.List.join(v3, userIds) else userIds
	end

	v3 = React.useMemo(
		function()
			if searchFriendsString ~= "" then
				GetFriendsSearch(v2, userId, searchFriendsString, 20):andThen(function(p)
					local v = if sortInvitesByScoreExperiment or SortInvitesByScoreIXP.FFlagSortInvitesByScoreEnabledForAll
						then {}
						else nil

					local mapped = Cryo.List.map(p.responseBody.PageItems, function(pageItem, index): string
						if
							sortInvitesByScoreExperiment
							or SortInvitesByScoreIXP.FFlagSortInvitesByScoreEnabledForAll
						then
							v[pageItem.id] = index
						end
						return tostring(pageItem.id)
					end)
					return fn(mapped, v)
				end):catch(function(err)
					print("error", err)
				end)
			elseif friendsListOrderedByPresence.onlineFriends and friendsListOrderedByPresence.offlineFriends then
				local list = {}

				local v
				if sortInvitesByScoreExperiment or SortInvitesByScoreIXP.FFlagSortInvitesByScoreEnabledForAll then
					v = {}
				end

				local joined = Cryo.List.join(
					friendsListOrderedByPresence.offlineFriends,
					friendsListOrderedByPresence.onlineFriends
				)
				for k, v4 in joined do
					if Cryo.List.find(v3, v4.id) == nil then
						table.insert(list, v4.id)

						if
							sortInvitesByScoreExperiment
							or SortInvitesByScoreIXP.FFlagSortInvitesByScoreEnabledForAll
						then
							v[v4.id] = k
						end
					end
				end
				if #list == 0 then
					if friendsListOrderedByPresence.isLoading then
						return {}
					end
					setFriends({})
					setState(false)
					return {}
				end
				return fn(list, v)
			end
			return {}
		end,
		{
			friendsListOrderedByPresence.onlineFriends,
			friendsListOrderedByPresence.offlineFriends,
			searchFriendsString,
			friendsListOrderedByPresence.isLoading,
		}
	)

	return React.createElement(FriendsListContext.Provider, {
		value = {
			friends = friends,
			hasFriends = not Cryo.isEmpty(friendsListOrderedByPresence.onlineFriends)
				or not Cryo.isEmpty(friendsListOrderedByPresence.offlineFriends),
			isFetchingFriends = userProfilesFetch.loading
				or props.isLoadingCustomParams
				or state
				or friendsListOrderedByPresence.isLoading,
			isFriendsListFetchFailed = false,
			friendsNames = {
				loading = userProfilesFetch and userProfilesFetch.loading,
			},
			fetchMoreFriends = friendsListOrderedByPresence.fetchMoreFriends,
			searchFriends = setSearchFriendsString,
			searchFriendsString = searchFriendsString,
		},
	}, props.children)
end

return FriendsListContextProvider2