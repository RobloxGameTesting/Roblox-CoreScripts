local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local RoduxSquads = require(parent.RoduxSquads)

local useCurrentSquadSelector = RoduxSquads.Hooks.useCurrentSquadSelector

function useCurrentSquadMember(userId: number)
	local currentSquadSelector = useCurrentSquadSelector()
	local result = React.useMemo(function()
		if currentSquadSelector then
			return currentSquadSelector.members
		end
		return {}
	end, { currentSquadSelector })

	local result2 = React.useMemo(function()
		local key = Cryo.List.findWhere(result, function(p)
			return p.userId == userId
		end)
		if key then
			return result[key]
		end
		return nil
	end, { result, userId })

	return result2
end

return useCurrentSquadMember