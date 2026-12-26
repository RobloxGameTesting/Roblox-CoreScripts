local AppChat = script:FindFirstAncestor("AppChat")
local Logger = require(AppChat.Logger)

local result = Logger:new(script:GetFullName() .. ":EditChatGroupNameDialogScreen")
result:setContext({ screen = "EditChatGroupNameDialogScreen" })

return result