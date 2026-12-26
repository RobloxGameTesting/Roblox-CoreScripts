local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent
local Signals = require(parent.Signals)

local createFriendsChatNavigationStore = require(script.createFriendsChatNavigationStore)

return Signals.createComputed(createFriendsChatNavigationStore)