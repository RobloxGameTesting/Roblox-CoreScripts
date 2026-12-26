local AppChat = script:FindFirstAncestor("AppChat")
local Logger = require(AppChat.Logger)

local result = Logger:new("RoactChat.Toast")
result:setContext({ screen = "Toast" })

return result