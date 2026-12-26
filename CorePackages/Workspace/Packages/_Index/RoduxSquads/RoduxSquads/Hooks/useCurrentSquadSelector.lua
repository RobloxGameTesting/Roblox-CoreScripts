local RoduxSquads = script:FindFirstAncestor("RoduxSquads")
local parent = RoduxSquads.Parent
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local function useCurrentSquadSelector()
	local result = useSelector(function(p)
		return p.Squad and p.Squad.Squad and p.Squad.Squad.currentSquad
	end)
	return result
end

return useCurrentSquadSelector