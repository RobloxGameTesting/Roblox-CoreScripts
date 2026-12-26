local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local RoduxNetworking = require(script.Parent.RoduxNetworking)

return require(parent.ShareLinksNetworking).config({ roduxNetworking = RoduxNetworking })