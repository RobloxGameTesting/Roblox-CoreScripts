local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local createVotesStore = require(script.Parent.createVotesStore)

return Signals.createComputed(createVotesStore)