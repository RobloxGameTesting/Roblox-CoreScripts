local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local createMomentsStore = require(script.Parent.createMomentsStore)

return Signals.createComputed(function(_)
	return createMomentsStore()
end)