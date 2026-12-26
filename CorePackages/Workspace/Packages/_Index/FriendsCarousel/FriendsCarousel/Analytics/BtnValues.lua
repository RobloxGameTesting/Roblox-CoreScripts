local parent = script.Parent.Parent
local dependencies = require(parent.dependencies)
local enumerate = dependencies.enumerate

return enumerate(script.Name, {
	OpenPeopleList = "openPeopleList",
	RequestFriendship = "requestFriendship",
	RevokeFriendRequest = "revokeFriendRequest",
	FriendsLanding = "friendsLanding",
	AddFriendsButton = "AddFriendsButton",
})