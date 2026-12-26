local AppChat = script:FindFirstAncestor("AppChat")

local RoduxFriends = require(AppChat.Http.RoduxFriends)

local result = RoduxFriends.installReducer()

return result