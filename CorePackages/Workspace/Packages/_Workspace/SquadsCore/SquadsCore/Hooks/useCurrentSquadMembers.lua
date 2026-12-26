local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local React = require(parent.React)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

function useCurrentSquadMembers()
	local callback = React.useCallback(function(p)
		if p.Squad and p.Squad.Squad and p.Squad.Squad.currentSquad and p.Squad.Squad.currentSquad.members then
			return p.Squad.Squad.currentSquad.members
		end
		return nil
	end, {})
	local result = useSelector(callback)
	return result
end

return useCurrentSquadMembers