local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local RoduxNetworking = require(script.Parent.RoduxNetworking)

return require(parent.FriendsNetworking).config({ roduxNetworking = RoduxNetworking })