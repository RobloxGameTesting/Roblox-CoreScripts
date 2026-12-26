local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local FriendRequests = require(parent.FriendRequests)
local FriendsHydrationReact = require(parent.FriendsHydrationReact)
local UserList = require(parent.UserList)
local FFlagFriendsChatSuggestedUsersCtaAnalytics = require(FriendsChat.Flags.FFlagFriendsChatSuggestedUsersCtaAnalytics)

local SuggestedUserTypes = require(FriendsChat.ConversationList.SuggestedUsers.SuggestedUserTypes)
local showSuggestedUserToast = require(FriendsChat.ConversationList.SuggestedUsers.showSuggestedUserToast)
local useFriendChatCta = require(FriendsChat.ConversationList.SuggestedUsers.useFriendChatCta)
local useSuggestedUserRowSize = require(FriendsChat.ConversationList.SuggestedUsers.useSuggestedUserRowSize)
local FFlagFriendsChatSuggestedUsersXSmallRows = require(FriendsChat.Flags.FFlagFriendsChatSuggestedUsersXSmallRows)

local ButtonTypes = UserList.Enums.ButtonTypes
local RowSize = UserList.Enums.RowSize

local v = {
	surface = UserList.Enums.CtaSurfaces.FriendsChat,
	subpage = "SuggestedUsers_friendsrequest",
}

local v2 = { skipFetch = true }

local function useFriendRequestRowViewModel(p)
	local request = p.request
	local id = request.id

	local suggestedUserRowSize = if FFlagFriendsChatSuggestedUsersXSmallRows then useSuggestedUserRowSize() else nil

	local getFriendshipStatus = FriendsHydrationReact.useGetFriendshipStatus(id, v2)
	local isFriend = getFriendshipStatus == Enum.FriendStatus.Friend
	local _, onActivated = useFriendChatCta(id, isFriend, p.onConversationActivated)
	local acceptedCta = React.useMemo(function()
		return { type = ButtonTypes.Chat, onActivated = onActivated }
	end, { onActivated })

	return {
		request = request,
		analytics = if FFlagFriendsChatSuggestedUsersCtaAnalytics then v else nil,
		rowSize = if FFlagFriendsChatSuggestedUsersXSmallRows then suggestedUserRowSize else RowSize.Small,
		acceptedCta = acceptedCta,
		hideDeclineCta = true,
		hidePresence = true,
		onActivated = if isFriend then onActivated else nil,
		showToast = showSuggestedUserToast,
	}
end

return useFriendRequestRowViewModel