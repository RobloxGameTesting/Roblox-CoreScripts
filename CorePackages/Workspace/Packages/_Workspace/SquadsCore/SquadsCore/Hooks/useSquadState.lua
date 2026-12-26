local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local React = require(parent.React)
local NetworkingSquads = require(SquadsCore.Http.NetworkingSquads)
local networkStatus = require(SquadsCore.Http.RoduxNetworking).Enum.NetworkStatus
local SquadState = require(SquadsCore.Enums.SquadState)
local useCurrentSquadId = require(SquadsCore.Hooks.useCurrentSquadId)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

return function()
	local currentSquadId = useCurrentSquadId() or ""

	local callback = React.useCallback(function(p)
		return NetworkingSquads.JoinSquad.getStatus(p, {})
	end, {})
	local fetching = useSelector(callback)

	local callback2 = React.useCallback(function(p)
		return NetworkingSquads.CreateOrJoinSquad.getStatus(p, {})
	end, {})
	local fetching2 = useSelector(callback2)

	local v = SquadState.Idle

	if currentSquadId ~= "" then
		v = SquadState.Active
	elseif fetching == networkStatus.Fetching or fetching2 == networkStatus.Fetching then
		v = SquadState.Initializing
	end

	return v
end