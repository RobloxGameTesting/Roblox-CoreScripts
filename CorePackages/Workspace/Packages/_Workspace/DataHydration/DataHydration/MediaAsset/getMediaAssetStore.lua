local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local createMediaAssetStore = require(script.Parent.createMediaAssetStore)

return Signals.createComputed(createMediaAssetStore)