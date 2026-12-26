local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent
local SharedFlags = require(parent.SharedFlags)

local FFlagFriendsChatUseViewRecyclerConversationList = require(script.Parent.FFlagFriendsChatUseViewRecyclerConversationList)

return SharedFlags.FFlagFriendsChatSuggestedUsers and FFlagFriendsChatUseViewRecyclerConversationList