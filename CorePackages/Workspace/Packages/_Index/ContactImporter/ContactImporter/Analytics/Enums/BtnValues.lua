local parent = script.Parent.Parent.Parent
local dependencies = require(parent.dependencies)
local enumerate = dependencies.enumerate

return enumerate(script.Name, {
	RequestFriendship = "requestFriendship",
	InviteContact = "inviteContact",
	CloseContactListButton = "closeContactListButton",
	CloseContactListCross = "closeContactListCross",
	ContactImporter = "contactImporter",
	AddFriends = "addFriendsUniversal",
	Close = "closeX",
	FindFriendsButton = "findFriends",
})