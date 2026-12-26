local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local DataHydration = require(parent.DataHydration)
local ProfileInsights = require(parent.DataHydration.ProfileInsights)
local FriendRequests = require(parent.FriendRequests)
local FriendsHydrationReact = require(parent.FriendsHydrationReact)
local Localization = require(parent.Localization)
local UserList = require(parent.UserList)
local FFlagFriendsChatSuggestedUsersCtaAnalytics = require(FriendsChat.Flags.FFlagFriendsChatSuggestedUsersCtaAnalytics)

local SuggestedUserTypes = require(FriendsChat.ConversationList.SuggestedUsers.SuggestedUserTypes)
local showSuggestedUserToast = require(FriendsChat.ConversationList.SuggestedUsers.showSuggestedUserToast)
local useFriendChatCta = require(FriendsChat.ConversationList.SuggestedUsers.useFriendChatCta)
local useSuggestedUserRowSize = require(FriendsChat.ConversationList.SuggestedUsers.useSuggestedUserRowSize)
local FFlagFriendsChatSuggestedUsersXSmallRows = require(FriendsChat.Flags.FFlagFriendsChatSuggestedUsersXSmallRows)

local useLocalization = Localization.Hooks.useLocalization
local ClientCtaActions = UserList.Enums.ClientCtaActions
local ContextInfoTypes = UserList.Enums.ContextInfoTypes
local RowLayoutMode = UserList.Enums.RowLayoutMode
local RowSize = UserList.Enums.RowSize
local DataStatus = DataHydration.DataStatus
local FriendshipOriginSourceType = DataHydration.Friends.Enums.FriendshipOriginSourceType

local v = {
	surface = UserList.Enums.CtaSurfaces.FriendsChat,
	subpage = "SuggestedUsers_inserver",
}

local v2 = { skipFetch = true }
local v3 = { rankingStrategy = "tc_info_boost" }

local options = {
	inThisServer = "Feature.PrivateServers.Label.InThisServer",
	startChatting = "Feature.Chat.Label.StartChatting",
}

local computed = Signals.createComputed(function()
	return nil
end)

local dict = {
	[Enum.FriendStatus.NotFriend] = ClientCtaActions.RequestFriendship,
	[Enum.FriendStatus.FriendRequestSent] = ClientCtaActions.PendingFriendRequest,
	[Enum.FriendStatus.FriendRequestReceived] = ClientCtaActions.AcceptFriendRequest,
}

local function useInServerContextualInfo(userId: string, flag: boolean, getFriendshipStatus, inThisServer: string)
	local profileInsight = React.useMemo(function()
		if flag then
			return (ProfileInsights.ProfileInsightsStore.get().GetProfileInsight(userId, v3))
		end
		return nil
	end, { userId, flag })

	local signalState = SignalsReact.useSignalState(if profileInsight then profileInsight.data else computed)

	local signalState2 = SignalsReact.useSignalState(if profileInsight then profileInsight.status else computed)
	local mutualFriendsCount = if signalState then #signalState.mutualFriends else 0
	local isFriendRequestReceived = getFriendshipStatus == Enum.FriendStatus.FriendRequestReceived
	local isNotFriend = getFriendshipStatus == Enum.FriendStatus.NotFriend
		or getFriendshipStatus == Enum.FriendStatus.FriendRequestSent
	local isNotReady = signalState2 == DataStatus.NotReady

	local result = React.useMemo(function()
		if mutualFriendsCount > 0 then
			return { type = ContextInfoTypes.MutualFriends, mutualFriendsCount = mutualFriendsCount }
		elseif isNotReady then
			return { type = ContextInfoTypes.Loading }
		elseif isFriendRequestReceived then
			return { type = ContextInfoTypes.OffNetworkFriendRequest }
		end
		return nil
	end, { mutualFriendsCount, isNotReady, isFriendRequestReceived })

	local text = if isNotFriend and mutualFriendsCount == 0 and not isNotReady then inThisServer else nil

	local result2 = React.useMemo(function()
		return if text then { text = text } else nil
	end, { text })

	return result, result2
end

local function useInServerUserRowViewModel(player)
	local userId = player.userId

	local getFriendshipStatus = FriendsHydrationReact.useGetFriendshipStatus(userId, v2)
	local isFriend = getFriendshipStatus == Enum.FriendStatus.Friend

	local primaryClientAction = if getFriendshipStatus then dict[getFriendshipStatus] else nil

	local localization = useLocalization(options)

	local inServerContextualInfo, v4 = useInServerContextualInfo(
		userId,
		primaryClientAction ~= nil,
		getFriendshipStatus,
		localization.inThisServer
	)
	local startChatting = localization.startChatting
	local result = React.useMemo(function()
		return { text = startChatting }
	end, { startChatting })
	local friendChatCta, v5 = useFriendChatCta(userId, isFriend, player.onConversationActivated)

	local suggestedUserRowSize = if FFlagFriendsChatSuggestedUsersXSmallRows then useSuggestedUserRowSize() else nil

	local onClientActionSuccess = React.useCallback(function(p)
		if p == ClientCtaActions.RequestFriendship then
			local friendsStore = DataHydration.Friends.FriendsStore.get()
			local friendStatus = friendsStore.GetFriendshipStatus(userId, v2).data(false)
			if friendStatus == nil or friendStatus == Enum.FriendStatus.NotFriend then
				friendsStore.UpdateFriendshipStatus(userId, Enum.FriendStatus.FriendRequestSent)
			end
		elseif p == ClientCtaActions.AcceptFriendRequest then
			FriendRequests.removeAcceptedFriendRequest(userId)
		end
	end, { userId })

	if not isFriend and primaryClientAction == nil then
		return nil
	end

	return {
		entityId = userId,
		analytics = if FFlagFriendsChatSuggestedUsersCtaAnalytics then v else nil,
		layoutMode = RowLayoutMode.Wide,
		rowSize = if FFlagFriendsChatSuggestedUsersXSmallRows then suggestedUserRowSize else RowSize.Small,
		primaryClientAction = primaryClientAction,
		primaryCta = if isFriend then friendChatCta else nil,
		onActivated = if isFriend then v5 else nil,
		onClientActionSuccess = onClientActionSuccess,
		contextualInfoSource = if isFriend then nil else inServerContextualInfo,
		contextualInfo = if isFriend then result else v4,
		showToast = showSuggestedUserToast,
		friendshipOriginSourceType = FriendshipOriginSourceType.InGame,
	}
end

return useInServerUserRowViewModel