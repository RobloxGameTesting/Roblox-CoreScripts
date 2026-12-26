local DataHydration = script:FindFirstAncestor("DataHydration")
local Signals = require(DataHydration.Parent.Signals)

local createBuildGameCardsStore = require(script.Parent.createBuildGameCardsStore)

return Signals.createComputed(function()
	return createBuildGameCardsStore()
end)