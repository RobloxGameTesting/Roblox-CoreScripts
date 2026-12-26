local GameFilters = script:FindFirstAncestor("GameFilters")

local parent = GameFilters.Parent
local DiscoveryTypes = require(parent.DiscoveryTypes)

local GameFilterModel = require(GameFilters.DataStore.GameFilterModel)
local SetGameFilters = require(GameFilters.DataStore.SetGameFilters)

return function(object, p, list)
	if not list or #list == 0 then
		warn("Found no filters in this sort")
	end

	local gameFilterModels = {}
	for _, item in list do
		local gameFilterModel = GameFilterModel.fromExploreJsonData(item)
		table.insert(gameFilterModels, gameFilterModel)
	end

	local now = tick()

	object:dispatch(SetGameFilters(p, gameFilterModels, now))
end