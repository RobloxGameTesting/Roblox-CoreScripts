local parent = script.Parent.Parent.Parent
local dependencies = require(parent.dependencies)
local enumerate = dependencies.enumerate

return enumerate(script.Name, {
	IsMyself = "isMyself",
	PreviousUsername = "previousUsername",
	Friend = "friend",
	Following = "following",
	MutualFriends = "mutualFriends",
	Frequents = "frequents",
})