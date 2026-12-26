local VirtualEventsState = script:FindFirstAncestor("VirtualEventsState")

local RobloxAppLoggers = require(VirtualEventsState.Parent.RobloxAppLoggers)

local result = RobloxAppLoggers.Logger:new("VirtualEventsState")

return result