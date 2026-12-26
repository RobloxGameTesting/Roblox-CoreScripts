local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Logger = require(parent.Loggers).Logger
local logger = Logger.new(Logger, "AppChat Analytics")

return logger