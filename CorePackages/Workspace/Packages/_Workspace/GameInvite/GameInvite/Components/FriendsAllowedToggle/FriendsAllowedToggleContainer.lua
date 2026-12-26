local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local React = require(parent.React)

local FriendsAllowedToggleView = require(script.Parent.FriendsAllowedToggleView)
local useFriendsAllowedToggleViewModel = require(script.Parent.useFriendsAllowedToggleViewModel)

local function FriendsAllowedToggleContainer(p)
	local friendsAllowedToggleViewModel = useFriendsAllowedToggleViewModel(p)
	if friendsAllowedToggleViewModel == nil then
		return nil
	end
	return React.createElement(FriendsAllowedToggleView, friendsAllowedToggleViewModel)
end

return FriendsAllowedToggleContainer