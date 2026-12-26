local AppChat = script:FindFirstAncestor("AppChat")
local Logger = require(AppChat.Logger)

local result = Logger:new("RoactChat.EditChatMembers")
result:setContext({ screen = "EditChatMembers" })

return result