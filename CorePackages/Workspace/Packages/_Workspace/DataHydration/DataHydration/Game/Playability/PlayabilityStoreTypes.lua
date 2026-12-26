local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local t = require(parent.t)
local DiscoveryTypes = require(parent.DiscoveryTypes)

local playabilityResponseValidator = t.array(t.interface({
	universeId = t.number,
	isPlayable = t.boolean,
	playabilityStatus = t.optional(t.string),
}))

return {
	playabilityResponseValidator = playabilityResponseValidator,
	PlayabilityStatusEnum = DiscoveryTypes.PlayabilityStatusEnum,
}