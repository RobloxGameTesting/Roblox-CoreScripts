local AppChat = script:FindFirstAncestor("AppChat")
local Logger = require(AppChat.Logger)

local result = Logger:new(script:GetFullName() .. ":RemoveUserDialogScreen")
result:setContext({ screen = "RemoveUserDialogScreen" })

return result