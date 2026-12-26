local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local FriendsRodux = require(parent.FriendsRodux)

return FriendsRodux.config({ keyPath = "ChatAppReducer.Friends" })