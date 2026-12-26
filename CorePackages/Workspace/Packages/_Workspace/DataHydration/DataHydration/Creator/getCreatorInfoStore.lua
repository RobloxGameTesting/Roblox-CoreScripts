local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local createCreatorInfoStore = require(script.Parent.createCreatorInfoStore)

return Signals.createComputed(createCreatorInfoStore)