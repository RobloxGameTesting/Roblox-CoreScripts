local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local useCurrentSquadId = require(SquadsCore.Hooks.useCurrentSquadId)

local React = require(parent.React)
local usePrevious = require(parent.RoactUtils).Hooks.usePrevious

return function(callback)
	local currentSquadId = useCurrentSquadId() or ""
	local previous = usePrevious(currentSquadId) or ""
	React.useEffect(function()
		if currentSquadId ~= previous and previous ~= "" and callback then
			callback()
		end
	end, { currentSquadId, callback })
end