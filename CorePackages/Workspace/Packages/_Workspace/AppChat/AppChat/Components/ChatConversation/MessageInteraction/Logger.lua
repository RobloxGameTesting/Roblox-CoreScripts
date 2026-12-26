local AppChat = script:FindFirstAncestor("AppChat")
local Logger = require(AppChat.Logger)

local result = Logger:new(script:GetFullName() .. ":MessageInteraction")
result:setContext({ screen = "MessageContextMenuScreen" })

return result