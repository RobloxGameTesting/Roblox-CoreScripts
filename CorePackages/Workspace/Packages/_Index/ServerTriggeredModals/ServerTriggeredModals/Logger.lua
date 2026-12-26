local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local Logger = require(parent.Loggers).Logger

local result = Logger:new("ServerTriggeredModals")

return result