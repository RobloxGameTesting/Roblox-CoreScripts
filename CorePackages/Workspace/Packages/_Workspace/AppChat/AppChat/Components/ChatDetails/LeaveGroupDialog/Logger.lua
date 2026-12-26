local AppChat = script:FindFirstAncestor("AppChat")
local Logger = require(AppChat.Logger)

local result = Logger:new(script:GetFullName() .. ":LeaveGroupDialogScreen")
result:setContext({ screen = "LeaveGroupDialogScreen" })

return result