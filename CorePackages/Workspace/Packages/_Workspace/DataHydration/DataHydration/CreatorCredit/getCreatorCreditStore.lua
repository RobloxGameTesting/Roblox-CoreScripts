local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local createCreatorCreditStore = require(script.Parent.createCreatorCreditStore)
local types = require(script.Parent.types)

local function createDefaultStore()
	return createCreatorCreditStore()
end

return Signals.createComputed(createDefaultStore)