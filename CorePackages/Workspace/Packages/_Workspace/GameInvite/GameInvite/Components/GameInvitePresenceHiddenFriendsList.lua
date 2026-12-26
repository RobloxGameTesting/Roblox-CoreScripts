local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local React = require(parent.React)
local FriendsMenu = require(parent.FriendsMenu)

local hidePresenceInOtherExperience = require(GameInvite.utils.hidePresenceInOtherExperience)

local FriendsMenuFriendsList = FriendsMenu.FriendsMenuFriendsList
local FriendsListContext = FriendsMenu.FriendsListContext

local function GameInvitePresenceHiddenFriendsList(props)
	local friendsList = React.useContext(FriendsListContext)
	local friends = friendsList.friends

	local friends2 = React.useMemo(function()
		return hidePresenceInOtherExperience(friends, tostring(game.GameId))
	end, { friends })

	local clone = React.useMemo(function()
		local clone = table.clone(friendsList)
		clone.friends = friends2
		return clone
	end, { friendsList, friends2 })

	return React.createElement(FriendsListContext.Provider, { value = clone }, {
		FriendsList = React.createElement(FriendsMenuFriendsList, props),
	})
end

return GameInvitePresenceHiddenFriendsList