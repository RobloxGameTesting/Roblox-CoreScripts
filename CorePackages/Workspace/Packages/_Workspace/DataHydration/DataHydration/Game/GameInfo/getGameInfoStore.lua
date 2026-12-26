local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local createGameInfoStore = require(script.Parent.createGameInfoStore)

return Signals.createComputed(createGameInfoStore)