local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local Logger = require(parent.Loggers).Logger

local result = Logger:new("AppChat")

return result