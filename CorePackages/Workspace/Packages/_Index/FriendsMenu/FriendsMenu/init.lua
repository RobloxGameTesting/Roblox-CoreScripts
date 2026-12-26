local script2 = script
local FFlagUpdateInvitesToUsePaginatedFriends = require(script2.Flags.FFlagUpdateInvitesToUsePaginatedFriends)
local friendsMenuModalType = require(script2.friendsMenuModalType)
local FriendsMenuFriendsList = require(script2.Components.FriendsMenuFriendsList)
local FriendsListMsg = require(script2.Components.FriendsListMsg)

return {
	["jest.config"] = script["jest.config"],
	EmptyFriendsList = require(script.Components.EmptyFriendsList),
	FriendsListContext = require(script.Context.FriendsListContext),
	FriendsListMsg = FriendsListMsg,
	FriendsMenuContextWrapper = require(script.Context.FriendsMenuContextWrapper),
	FriendsMenuFriendsList = FriendsMenuFriendsList,
	FriendsMenuSearch = require(script.Components.FriendsMenuSearch),
	FriendsMenuShareGameInviteLink = require(script.Components.FriendsMenuShareGameInviteLink),
	InviteFriendContext = require(script.Context.InviteFriendContext),
	InviteCallbackContext = require(script.Context.InviteCallbackContext),
	FriendsListContextProvider = if FFlagUpdateInvitesToUsePaginatedFriends
		then require(script.Context.FriendsListContextProvider2)
		else require(script.Context.FriendsListContextProvider),
	InviteStatus = require(script.Constants).InviteStatus,
	FriendMenuType = require(script.Enums.FriendMenuType),
	SelectedUsersContext = require(script.Context.SelectedUsersContext),
	SelectedUsersScroller = require(script.Components.SelectedUsersScroller),
}