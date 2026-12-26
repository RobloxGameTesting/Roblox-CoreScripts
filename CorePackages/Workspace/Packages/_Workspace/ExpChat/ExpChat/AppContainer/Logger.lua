local ExpChat = script:FindFirstAncestor("ExpChat")
local ExpChatShared = require(ExpChat.Parent.ExpChatShared)
local Logger = ExpChatShared.Logger

return Logger:new(Logger.name .. "/AppContainer")