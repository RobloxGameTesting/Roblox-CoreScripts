local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local RobloxAppLoggers = require(VirtualEvents.Parent.RobloxAppLoggers)

local result = RobloxAppLoggers.Logger:new("VirtualEvents")

return result