local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local ConversationListTrailingItems = require(parent.AppChat.ConversationListTrailingItems)
local FriendsRequests = require(parent.DataHydration.FriendsRequests)
local UserList = require(parent.UserList)

local RowLayoutMode = UserList.Enums.RowLayoutMode
local RowSize = UserList.Enums.RowSize

return {}