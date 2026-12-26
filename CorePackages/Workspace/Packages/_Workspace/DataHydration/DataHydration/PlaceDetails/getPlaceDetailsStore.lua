local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local createPlaceDetailsStore = require(script.Parent.createPlaceDetailsStore)

return Signals.createComputed(function()
	return createPlaceDetailsStore()
end)