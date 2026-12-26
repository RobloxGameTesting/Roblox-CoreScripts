local parent = script.Parent.Parent.Parent
local dependencies = require(parent.dependencies)
local enumerate = dependencies.enumerate

return enumerate(script.Name, {
	Contact = "contact",
	MutualFriends = "mutualFriends",
	Frequents = "frequents",
	None = "none",
	Contacts = "Contacts",
	Classmates = "Classmates",
	FriendOfSeed = "FriendOfSeed",
})