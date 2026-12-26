local PlayerContextualMenu = script:FindFirstAncestor("PlayerContextualMenu")
local parent = PlayerContextualMenu.Parent
local RoduxNetworking = require(script.Parent.RoduxNetworking)

return require(parent.FriendsNetworking).config({ roduxNetworking = RoduxNetworking })