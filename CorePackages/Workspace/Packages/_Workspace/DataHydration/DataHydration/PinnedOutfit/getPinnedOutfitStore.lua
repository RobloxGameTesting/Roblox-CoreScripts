local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local createPinnedOutfitStore = require(script.Parent.createPinnedOutfitStore)

return Signals.createComputed(function()
	return createPinnedOutfitStore()
end)