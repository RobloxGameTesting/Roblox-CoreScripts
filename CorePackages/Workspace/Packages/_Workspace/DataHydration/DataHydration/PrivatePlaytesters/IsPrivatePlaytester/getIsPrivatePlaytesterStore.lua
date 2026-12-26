local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local createIsPrivatePlaytesterStore = require(script.Parent.createIsPrivatePlaytesterStore)

return Signals.createComputed(function()
	return createIsPrivatePlaytesterStore()
end)