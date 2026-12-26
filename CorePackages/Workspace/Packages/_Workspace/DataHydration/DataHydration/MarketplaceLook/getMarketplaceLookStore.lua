local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local createMarketplaceLookStore = require(script.Parent.createMarketplaceLookStore)

return Signals.createComputed(createMarketplaceLookStore)