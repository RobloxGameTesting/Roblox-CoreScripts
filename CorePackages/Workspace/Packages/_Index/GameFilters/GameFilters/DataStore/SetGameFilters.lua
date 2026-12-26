local GameFilters = script:FindFirstAncestor("GameFilters")

local parent = GameFilters.Parent
local makeActionCreator = require(parent.Rodux).makeActionCreator
local DiscoveryTypes = require(parent.DiscoveryTypes)

return makeActionCreator(script.Name, function(groupId: string, filters, updatedTimestamp: number)
	return {
		groupId = groupId,
		filters = filters,
		updatedTimestamp = updatedTimestamp,
	}
end)