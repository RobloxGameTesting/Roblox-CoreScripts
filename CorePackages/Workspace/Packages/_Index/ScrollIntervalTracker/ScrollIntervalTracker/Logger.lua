local ScrollIntervalTracker = script:FindFirstAncestor("ScrollIntervalTracker")
local parent = ScrollIntervalTracker.Parent
local Logger = require(parent.Loggers).Logger

local result = Logger:new("ScrollIntervalTracker")

return result