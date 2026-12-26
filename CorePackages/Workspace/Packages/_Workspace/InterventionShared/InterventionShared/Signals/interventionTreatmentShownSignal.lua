local InterventionShared = script:FindFirstAncestor("InterventionShared")
local parent = InterventionShared.Parent
local Signal = require(parent.AppCommonLib).Signal

local signal = Signal.new()
return signal