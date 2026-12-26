local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local createFollowingsStore = require(script.Parent.createFollowingsStore)

return Signals.createComputed(createFollowingsStore)