local HttpService = game:GetService("HttpService")
local Package = script.Parent.Parent.Parent
local parent = Package.Parent
local dependencies = require(Package.dependencies)
local TextKeys = require(Package.Common.TextKeys)
local friendshipOriginSourceType = dependencies.NetworkingFriendsEnums.FriendshipOriginSourceType
local SocialCommon = require(parent.SocialCommon)

local UIBlox = dependencies.UIBlox
local Images = UIBlox.App.ImageSet.Images
local React = dependencies.React

local useDispatch = dependencies.Hooks.useDispatch
local useSelector = dependencies.Hooks.useSelector

local NetworkingFriends = dependencies.NetworkingFriends
local RoduxNetworking = dependencies.RoduxNetworking
local NetworkStatus = RoduxNetworking.Enum.NetworkStatus

local RoduxFriends = dependencies.RoduxFriends
local RecommendationContextType = RoduxFriends.Enums.RecommendationContextType
local SocialLibraries = dependencies.SocialLibraries
local getDeepValue = SocialLibraries.Dictionary.getDeepValue
local Analytics = require(Package.Analytics)
local EventNames = Analytics.EventNames
local ContextualInfoTypes = SocialCommon.Enums.ContextualInfoTypes
local DirectRecommendationTypes = require(Package.Common.DirectRecommendationTypes)

local getFFlagPYMKDisableButtonsOnFetch = require(Package.Flags.getFFlagPYMKDisableButtonsOnFetch)
local FFlagMigrateFriendshipStatusesPYMK = require(Package.Flags.FFlagMigrateFriendshipStatusesPYMK)
local FFlagPYMKViewProfileAfterAccept = require(Package.Flags.FFlagPYMKViewProfileAfterAccept)
local FFlagLuaAppEnableSduiHomePage = require(parent.SharedFlags).FFlagLuaAppEnableSduiHomePage
local FFlagPymkCarouselExtendProps = require(parent.SharedFlags).FFlagPymkCarouselExtendProps
local useGetFriendshipStatus = require(parent.FriendsHydrationReact).useGetFriendshipStatus
local friendsStoreChallengeNetwork = require(Package.friendsStoreChallengeNetwork)
local friendsStore = require(parent.DataHydration).Friends.FriendsStore.get()
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local UserList = require(parent.UserList)

local v = { skipFetch = true }
local v2 = { isContact = true }

local function fn(p, fromUserId, userId: string): boolean -- 2 equivalent calls inferred from this helper
	return fromUserId.getStatus(p, userId) == NetworkStatus.Fetching
end

local function usePYMKCarouselUserButtons(data)
	local userId = tostring(data.userId)
	local dispatch = useDispatch()

	local currentUserId = useSelector(function(p)
		return tostring(p.LocalUserId)
	end)

	local friendStatus = if FFlagMigrateFriendshipStatusesPYMK
		then useGetFriendshipStatus(userId, v)
		else useSelector(function(p)
			return RoduxFriends.Selectors.selectFriendshipStatusesByUserIds(p)({ userId })[userId] or nil
		end)
	local v3, v4

	if FFlagLuaAppEnableSduiHomePage then
		v3 = data.recommendation or {}

		v4 = data.recommendation and data.recommendation.hasIncomingFriendRequest == true
	elseif FFlagPymkCarouselExtendProps then
		v3 = useSelector(function(p)
			return RoduxFriends.Selectors.selectRecommendationsForUserId(p)(currentUserId)[userId] or {}
		end)

		v4 = useSelector(function(p)
			return getDeepValue(
				p,
				string.format("PYMKCarousel.Friends.recommendations.hasIncomingFriendRequest.%s", userId)
			) or false
		end)

		if data.recommendation then
			v3 = data.recommendation
			v4 = data.recommendation.hasIncomingFriendRequest == true
		end
	else
		v3 = useSelector(function(p)
			return RoduxFriends.Selectors.selectRecommendationsForUserId(p)(currentUserId)[userId] or {}
		end)

		v4 = useSelector(function(p)
			return getDeepValue(
				p,
				string.format("PYMKCarousel.Friends.recommendations.hasIncomingFriendRequest.%s", userId)
			) or false
		end)
	end

	local v5 = if getFFlagPYMKDisableButtonsOnFetch()
		then useSelector(function(p)
			return {
				RequestFriendshipFromUserId = fn(p, NetworkingFriends.RequestFriendshipFromUserId, userId), -- inferred equivalent call

				AcceptFriendRequestFromUserId = fn(p, NetworkingFriends.AcceptFriendRequestFromUserId, userId), -- inferred equivalent call
			}
		end)
		else nil

	local result = React.useMemo(
		function()
			if friendStatus == Enum.FriendStatus.FriendRequestSent then
				return {
					{
						icon = Images["icons/actions/friends/friendpending"],
						isSecondary = true,
						isDisabled = true,
						onActivated = function() end,
						isLoading = false,
						buttonType = "Pending",
						focusEvent = nil,
					},
				}
			end
			if FFlagPYMKViewProfileAfterAccept and friendStatus == Enum.FriendStatus.Friend then
				return {
					{
						icon = Images["icons/menu/profile"],
						isSecondary = false,
						isDisabled = false,
						onActivated = function()
							if data.onViewProfile then
								data.onViewProfile()
							end
						end,
						isLoading = false,
						buttonType = "View",
						focusEvent = nil,
					},
				}
			end
			local v

			if v4 or FFlagMigrateFriendshipStatusesPYMK and friendStatus == Enum.FriendStatus.FriendRequestReceived then
				v = {
					{
						icon = Images["icons/actions/friends/friendAdd"],
						isSecondary = false,
						isDisabled = if getFFlagPYMKDisableButtonsOnFetch()
							then (if v5 then v5.AcceptFriendRequestFromUserId else false)
							else false,

						onActivated = function()
							data.fireAnalyticsEvent(EventNames.AcceptFriendship, {
								recommendationContextType = v3.contextType,
								requestedId = userId,
								recommendationRank = v3.rank,
								absolutePosition = data.absolutePosition,
								presence = data.userPresenceType,
							})

							local v
							if FFlagMigrateFriendshipStatusesPYMK then
								v = friendsStore.AcceptFriendRequest(userId)
							else
								v = dispatch(NetworkingFriends.AcceptFriendRequestFromUserId.API({
									currentUserId = currentUserId,
									targetUserId = userId,
								}))
							end

							v:andThen(function()
								data.showToast(TextKeys.ConnectionAddedToast)
							end)
								:catch(function()
									data.showToast(TextKeys.SomethingIsWrongToast)
								end)
						end,
						isLoading = if v5 then v5.AcceptFriendRequestFromUserId else false,
						buttonType = "Accept",
						focusEvent = FocusNavigationEventNameEnum.HoldToAcceptFriendRequest,
					},
				}
			elseif not friendStatus or friendStatus == Enum.FriendStatus.NotFriend then
				v = {
					{
						icon = Images["icons/actions/friends/friendAdd"],
						isSecondary = false,
						isDisabled = if getFFlagPYMKDisableButtonsOnFetch()
							then (if v5 then v5.RequestFriendshipFromUserId else false)
							else false,

						onActivated = function()
							data.fireAnalyticsEvent(EventNames.RequestFriendship, {
								recommendationContextType = v3.contextType,
								requestedId = userId,
								contactId = data.contactId,
								recommendationRank = v3.rank,
								absolutePosition = data.absolutePosition,
								positionInRow = data.absolutePosition,
								presence = data.userPresenceType,
								interactionUuid = HttpService:GenerateGUID(false),
							})

							local v
							if FFlagMigrateFriendshipStatusesPYMK then
								v = nil
							elseif data.contactId then
								v = NetworkingFriends.RequestFriendshipFromContactId.API({
									currentUserId = currentUserId,
									targetUserId = userId,
									contactId = data.contactId,
									contextType = ContextualInfoTypes.Contacts,
									friendshipOriginSourceType = friendshipOriginSourceType.FriendRecommendations.rawValue(),
								})
							else
								v = NetworkingFriends.RequestFriendshipFromUserId.API({
									currentUserId = currentUserId,
									targetUserId = userId,
									friendshipOriginSourceType = friendshipOriginSourceType.FriendRecommendations.rawValue(),
								})
							end

							local v6
							if not FFlagMigrateFriendshipStatusesPYMK then
								v6 = dispatch(v)
							elseif data.contactId then
								v6 = friendsStore.RequestFriendship(
									data.contactId,
									friendshipOriginSourceType.FriendRecommendations.rawValue(),
									v2,
									friendsStoreChallengeNetwork
								)
							else
								v6 = friendsStore.RequestFriendship(
									userId,
									friendshipOriginSourceType.FriendRecommendations.rawValue(),
									nil,
									friendsStoreChallengeNetwork
								)
							end

							v6:andThen(function()
								data.showToast(TextKeys.ConnectionRequestSentToast)
							end)
								:catch(function()
									data.showToast(TextKeys.SomethingIsWrongToast)
								end)
						end,
						isLoading = if v5 then v5.RequestFriendshipFromUserId else false,
						buttonType = "Add",
						focusEvent = FocusNavigationEventNameEnum.HoldToAddFriend,
					},
				}
			else
				v = {}
			end

			return v
		end,
		{
			friendStatus,
			userId,
			v4,
			v3,
			currentUserId,
			dispatch,
			data.userPresenceType,
			if FFlagPYMKViewProfileAfterAccept then data.onViewProfile else nil,
		}
	)

	return React.useCallback(function()
		return result
	end, { result })
end

return usePYMKCarouselUserButtons