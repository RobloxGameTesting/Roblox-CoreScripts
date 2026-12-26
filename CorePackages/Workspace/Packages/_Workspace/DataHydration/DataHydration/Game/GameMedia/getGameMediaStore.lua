local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local createGameMediaStore = require(script.Parent.createGameMediaStore)

return Signals.createComputed(createGameMediaStore)