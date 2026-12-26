local AppChat = script:FindFirstAncestor("AppChat")
local Logger = require(AppChat.Logger)

local result = Logger:new(script:GetFullName() .. ":ParticipantDialogScreen")
result:setContext({ screen = "ParticipantDialogScreen" })

return result