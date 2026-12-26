local AppChat = script:FindFirstAncestor("AppChat")
local Logger = require(AppChat.Logger)

local result = Logger:new("RoactChat.ChatConversation")
result:setContext({ screen = "ChatConversation" })

return result