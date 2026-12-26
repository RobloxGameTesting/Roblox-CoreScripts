local IntervalPerformanceTracker = script:FindFirstAncestor("IntervalPerformanceTracker")
local parent = IntervalPerformanceTracker.Parent
local Logger = require(parent.Loggers).Logger

local result = Logger:new("IntervalPerformanceTracker")

return result