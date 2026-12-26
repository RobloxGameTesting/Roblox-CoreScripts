local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent
local React = require(parent.React)

local GameInviteFriendsListView = require(script.Parent.GameInviteFriendsListView)
local useGameInviteFriendsListViewModel = require(script.Parent.useGameInviteFriendsListViewModel)

local function GameInviteFriendsListContainer(p)
	local gameInviteFriendsListViewModel = useGameInviteFriendsListViewModel(p)
	return React.createElement(GameInviteFriendsListView, gameInviteFriendsListViewModel)
end

return GameInviteFriendsListContainer