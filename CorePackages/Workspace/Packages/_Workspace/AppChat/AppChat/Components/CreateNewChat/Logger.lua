local AppChat = script:FindFirstAncestor("AppChat")
local Logger = require(AppChat.Logger)

local result = Logger:new("RoactChat.CreateNewChat")
result:setContext({ screen = "CreateNewChat" })

return result