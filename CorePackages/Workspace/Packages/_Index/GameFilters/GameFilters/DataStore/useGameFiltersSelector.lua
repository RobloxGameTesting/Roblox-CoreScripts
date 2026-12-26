local GameFilters = script:FindFirstAncestor("GameFilters")

local parent = GameFilters.Parent
local DiscoveryTypes = require(parent.DiscoveryTypes)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local GameFiltersReducer = require(GameFilters.DataStore.GameFiltersReducer)

local function useGameFiltersSelector(key: string)
	local result = useSelector(function(p)
		return p.Personalization[GameFiltersReducer.key][key]
	end)

	return result
end

return useGameFiltersSelector