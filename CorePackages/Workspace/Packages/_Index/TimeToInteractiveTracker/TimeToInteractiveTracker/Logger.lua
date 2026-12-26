local TimeToInteractiveTracker = script:FindFirstAncestor("TimeToInteractiveTracker")
local parent = TimeToInteractiveTracker.Parent
local Logger = require(parent.Loggers).Logger

local result = Logger:new("TimeToInteractiveTracker")

return result