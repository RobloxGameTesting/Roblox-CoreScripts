local FriendsLanding = script:FindFirstAncestor("FriendsLanding")

local dependencies = require(FriendsLanding.dependencies)
local parent = FriendsLanding.Parent
local IXPServiceWrapper = require(parent.IXPServiceWrapper).IXPServiceWrapper
local React = require(parent.React)
local Cryo = require(parent.Cryo)
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local useGetFriendsCountByUserId = require(parent.FriendsHydrationReact).useGetFriendsCountByUserId

local getRbxthumbWithTypeSizeAndOptions = dependencies.getRbxthumbWithTypeSizeAndOptions
local UserLibConstants = dependencies.UserLibConstants

local FriendsLandingPage = require(FriendsLanding.Components.FriendsLandingPage)
local FriendsLandingContext = require(FriendsLanding.FriendsLandingContext)

local RoduxPresence = dependencies.RoduxPresence
local PresenceType = RoduxPresence.Enums.PresenceType

local GraphQLServer = require(parent.GraphQLServer)
local presenceType = GraphQLServer.types.PresenceType

local FriendsCommon = require(parent.FriendsCommon)
local useFriendsListOrderedByPresence = FriendsCommon.Hooks.useFriendsListOrderedByPresence
local useDecoratedTrustedConnections = FriendsCommon.Hooks.useDecoratedTrustedConnections
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local filterStates = require(FriendsLanding.Friends.filterStates)
local FFlagFriendsLandingLayerExposure = require(FriendsLanding.Flags.FFlagFriendsLandingLayerExposure)

local AppUserLayers = require(parent.ExperimentLayers).AppUserLayers
local FFlagConnectionManagementChips = require(parent.SharedFlags).FFlagConnectionManagementChips
local FFlagFriendsPageUserListCtaEnabled = require(FriendsLanding.Flags.FFlagFriendsPageUserListCtaEnabled)

local entityType = if FFlagFriendsPageUserListCtaEnabled then require(parent.UserList).Enums.EntityType else nil

local FFlagFriendsDeepLinkScrollToCandidates = require(parent.SharedFlags).FFlagFriendsDeepLinkScrollToCandidates

local pageSize = game:DefineFastInt("FriendsLandingPageSize", 50)
local v = { skipFetch = true }

local dict = {
	[presenceType.Offline] = PresenceType.Offline,
	[presenceType.Online] = PresenceType.Online,
	[presenceType.InGame] = PresenceType.InGame,
	[presenceType.InStudio] = PresenceType.InStudio,
}

function FriendsLandingContainer(_)
	React.useEffect(function()
		IXPServiceWrapper:LogFlagLinkedUserLayerExposure(AppUserLayers.ConnectionsHubExposureLayer)

		if FFlagFriendsLandingLayerExposure then
			IXPServiceWrapper:LogFlagLinkedUserLayerExposure(AppUserLayers.SocialFriendsLandingLayer)
		end
	end, {})

	local localUserId = useLocalUserId()

	local text = if localUserId then tostring(localUserId) else nil
	local totalFriendCount = useGetFriendsCountByUserId(text, v) or 0

	local enableDisplayNamePolicy = useAppPolicy(function(p)
		return p.getShowDisplayName()
	end)

	local context = React.useContext(FriendsLandingContext.Context)

	local friendsListOrderedByPresence = useFriendsListOrderedByPresence({
		userId = localUserId,
		pageSize = pageSize,
	})

	local v2
	local isLoading = false

	if FFlagConnectionManagementChips then
		if FFlagFriendsDeepLinkScrollToCandidates then
			local decoratedTrustedConnections = useDecoratedTrustedConnections(friendsListOrderedByPresence.onlineFriends)
			v2 = decoratedTrustedConnections.friends
			isLoading = decoratedTrustedConnections.isLoading
		else
			v2 = useDecoratedTrustedConnections(friendsListOrderedByPresence.onlineFriends)
		end
	end

	local result = React.useMemo(
		function()
			local v = {}
			if friendsListOrderedByPresence.onlineFriends and friendsListOrderedByPresence.offlineFriends then
				if context.filter == filterStates.All then
					v = Cryo.List.join(
						friendsListOrderedByPresence.onlineFriends,
						friendsListOrderedByPresence.offlineFriends
					)
				elseif context.filter == filterStates.Offline then
					v = friendsListOrderedByPresence.offlineFriends
				elseif context.filter == filterStates.Online then
					v = friendsListOrderedByPresence.onlineFriends
				elseif FFlagConnectionManagementChips and context.filter == filterStates.Trusted then
					return v2 or {}
				else
					local onlineFriends = friendsListOrderedByPresence.onlineFriends
					v = Cryo.List.filter(onlineFriends, function(onlineFriend)
						return onlineFriend.presence and onlineFriend.presence.userPresenceType == presenceType.InGame
					end)
				end
			end

			return v
		end,
		if FFlagConnectionManagementChips then {
			context.filter,
			friendsListOrderedByPresence.onlineFriends,
			friendsListOrderedByPresence.offlineFriends,
			v2,
		} else {
			context.filter,
			friendsListOrderedByPresence.onlineFriends,
			friendsListOrderedByPresence.offlineFriends,
		}
	)

	local result2 = React.useMemo(function()
		return Cryo.List.map(result, function(p, _)
			local rbxthumb = getRbxthumbWithTypeSizeAndOptions(p.id, UserLibConstants.RbxthumbTypes.Avatar, 352)

			local userPresenceType
			if p.presence then
				userPresenceType = dict[p.presence.userPresenceType]
			else
				userPresenceType = PresenceType.Offline
			end

			return {
				id = p.id,
				type = if FFlagFriendsPageUserListCtaEnabled then entityType.User else nil,
				username = "",
				thumbnail = rbxthumb,
				userPresenceType = userPresenceType,
				universeId = p.presence and p.presence.universeId or nil,
				lastLocation = if p.presence then p.presence.lastLocation else nil,
			}
		end)
	end, { result })

	return React.createElement(FriendsLandingPage, {
		totalFriendCount = totalFriendCount,
		initialFriendsLoading =
			if FFlagFriendsDeepLinkScrollToCandidates then friendsListOrderedByPresence.isLoading or isLoading else nil,

		friends = if FFlagConnectionManagementChips then result2 or {} else result2,
		fetchMoreFriends = if friendsListOrderedByPresence and not friendsListOrderedByPresence.isEndOfList
			then friendsListOrderedByPresence.fetchMoreFriends
			else nil,
		refreshFriends = friendsListOrderedByPresence.refreshFriendsData,

		enableDisplayNamePolicy = enableDisplayNamePolicy,
		localUserId = localUserId,
	})
end

return FriendsLandingContainer