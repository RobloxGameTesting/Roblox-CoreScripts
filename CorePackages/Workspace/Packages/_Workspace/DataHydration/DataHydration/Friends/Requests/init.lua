local GetFindFriendsPage = require(script.GetFindFriendsPage)
local GetOnlineFriends = require(script.GetOnlineFriends)
local GetFriendsCountFromUserId = require(script.GetFriendsCountFromUserId)
local MultiGetFriendshipStatuses = require(script.MultiGetFriendshipStatuses)
local RequestFriendshipFromUserId = require(script.RequestFriendshipFromUserId)
local RequestFriendshipFromContactId = require(script.RequestFriendshipFromContactId)
local AcceptFriendRequestFromUserId = require(script.AcceptFriendRequestFromUserId)
local DeclineFriendRequestFromUserId = require(script.DeclineFriendRequestFromUserId)
local UnfriendTargetUserId = require(script.UnfriendTargetUserId)
local SearchFriendsByQuery = require(script.SearchFriendsByQuery)

return {
	GetFindFriendsPage = GetFindFriendsPage,
	GetOnlineFriends = GetOnlineFriends,
	GetFriendsCountFromUserId = GetFriendsCountFromUserId,
	MultiGetFriendshipStatuses = MultiGetFriendshipStatuses,
	RequestFriendshipFromUserId = RequestFriendshipFromUserId,
	RequestFriendshipFromContactId = RequestFriendshipFromContactId,
	AcceptFriendRequestFromUserId = AcceptFriendRequestFromUserId,
	DeclineFriendRequestFromUserId = DeclineFriendRequestFromUserId,
	UnfriendTargetUserId = UnfriendTargetUserId,
	SearchFriendsByQuery = SearchFriendsByQuery,
}