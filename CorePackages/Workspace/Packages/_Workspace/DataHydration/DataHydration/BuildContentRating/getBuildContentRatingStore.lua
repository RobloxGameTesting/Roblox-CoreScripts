local DataHydration = script:FindFirstAncestor("DataHydration")
local Signals = require(DataHydration.Parent.Signals)

local createBuildContentRatingStore = require(script.Parent.createBuildContentRatingStore)

return Signals.createComputed(function()
	return createBuildContentRatingStore()
end)