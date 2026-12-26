local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local createProfileCTAStore = require(script.Parent.createProfileCTAStore)

local FFlagJoinabilityCTARefactor = require(parent.SharedFlags).FFlagJoinabilityCTARefactor

local computed = if FFlagJoinabilityCTARefactor
	then Signals.createComputed(function()
		return createProfileCTAStore()
	end)
	else Signals.createComputed(createProfileCTAStore)

return {
	get = function()
		return computed(false)
	end,
}