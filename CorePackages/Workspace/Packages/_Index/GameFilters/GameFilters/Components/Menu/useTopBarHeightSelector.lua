local GameFilters = script:FindFirstAncestor("GameFilters")

local parent = GameFilters.Parent

local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local function useTopBarHeightSelector()
	return useSelector(function(p)
		return p.TopBar.topBarHeight
	end)
end

return useTopBarHeightSelector