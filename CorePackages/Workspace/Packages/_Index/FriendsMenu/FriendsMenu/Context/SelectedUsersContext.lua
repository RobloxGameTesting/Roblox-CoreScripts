local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local React = require(parent3.React)

return (React.createContext({
	selectedFriendsSize = 0,
	selectedFriends = {},
	addFriend = function() end,
	removeFriend = function() end,
	isFriendSelected = function(): boolean
		return false
	end,
	preselectedUsers = {},
	onRemoveCallback = function() end,
}))