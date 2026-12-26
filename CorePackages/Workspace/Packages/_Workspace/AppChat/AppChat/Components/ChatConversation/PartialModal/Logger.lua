local AppChat = script:FindFirstAncestor("AppChat")
local Logger = require(AppChat.Logger)

local result = Logger:new(script:GetFullName() .. ":ChatConversationPartialModal")
result:setContext({ screen = "ChatConversationPartialModal" })

return result