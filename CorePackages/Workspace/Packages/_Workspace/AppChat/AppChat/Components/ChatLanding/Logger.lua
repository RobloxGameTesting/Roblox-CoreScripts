local AppChat = script:FindFirstAncestor("AppChat")
local Logger = require(AppChat.Logger)

local result = Logger:new("RoactChat.ChatLanding")
result:setContext({ screen = "ChatLanding" })

return result