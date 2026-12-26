local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local createConnectionsPlayedStore = require(script.Parent.createConnectionsPlayedStore)

return Signals.createComputed(createConnectionsPlayedStore)