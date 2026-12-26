local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent
local Signals = require(parent.Signals)

local createFriendsChatRealtimeStore = require(script.createFriendsChatRealtimeStore)

return Signals.createComputed(createFriendsChatRealtimeStore)