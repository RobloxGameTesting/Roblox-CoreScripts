local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local createPreviewSpecsStore = require(script.Parent.createPreviewSpecsStore)

return Signals.createComputed(function()
	return createPreviewSpecsStore()
end)