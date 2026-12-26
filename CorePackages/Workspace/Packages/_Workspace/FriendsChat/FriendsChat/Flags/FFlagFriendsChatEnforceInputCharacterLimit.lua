local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local FFlagChatInputBarGuardInvalidUtf8 = require(parent.SharedFlags).FFlagChatInputBarGuardInvalidUtf8

return game:DefineFastFlag("FriendsChatEnforceInputCharacterLimit2", false) and FFlagChatInputBarGuardInvalidUtf8