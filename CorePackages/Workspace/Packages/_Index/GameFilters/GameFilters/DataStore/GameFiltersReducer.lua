local GameFilters = script:FindFirstAncestor("GameFilters")

local SetGameFilters = require(GameFilters.DataStore.SetGameFilters)

local parent = GameFilters.Parent
local Cryo = require(parent.Cryo)
local DiscoveryTypes = require(parent.DiscoveryTypes)

local function reducer(options, data)
	local options2 = options or {}

	if data.type == SetGameFilters.name then
		options2 = Cryo.Dictionary.join(options2, {
			[data.groupId] = {
				allFilters = data.filters,
				updatedTimestamp = data.updatedTimestamp,
			},
		})
	end

	return options2
end

return {
	key = "GameFiltersKey",
	reducer = reducer,
}