local AppChat = script:FindFirstAncestor("AppChat")
local Logger = require(AppChat.Logger)

local result = Logger:new("RoactChat.ChatDetails")
result:setContext({ screen = "ChatDetails" })

return result