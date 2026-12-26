local TimeToInteractiveTracker = script:FindFirstAncestor("TimeToInteractiveTracker")
local parent = TimeToInteractiveTracker.Parent

local Signals = require(parent.Signals)

local types = require(TimeToInteractiveTracker.Milestones.types)

return {}