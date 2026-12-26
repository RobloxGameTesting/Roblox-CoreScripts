local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent
local dependencies = require(Squads.dependencies)

local NetworkingSquads = dependencies.NetworkingSquads
local networkStatus = dependencies.RoduxNetworking.Enum.NetworkStatus
local useSelector = dependencies.Hooks.useSelector
local useSignalState = require(parent.SignalsReact).useSignalState

local Hooks = require(parent.SquadsCore.Hooks)
local useCurrentSquadId = Hooks.useCurrentSquadId
local useIsExperienceInviteRetryBlocked = Hooks.useIsExperienceInviteRetryBlocked

local GetSquadExperienceInviteStore = require(parent.SquadsCore.Stores).GetSquadExperienceInviteStore

local fFlagUseSignalsForSquadExperienceInviteStatus = dependencies.SharedFlags.FFlagUseSignalsForSquadExperienceInviteStatus
local fFlagUseSignalsForSquadExperienceInvite = dependencies.SharedFlags.FFlagUseSignalsForSquadExperienceInvite

local function getCurrentSquadId(p) -- 3 equivalent calls inferred from this helper
	local squad = p.Squad and p.Squad.Squad
	return squad and squad.currentSquad and squad.currentSquad.squadId
end

local function selectHasCurrentSquadId(p): boolean
	return getCurrentSquadId(p) ~= nil -- inferred equivalent call
end

local function selectIsCreateExperienceInviteFetching(p): boolean
	local currentSquadId = getCurrentSquadId(p) -- inferred equivalent call
	return currentSquadId ~= nil
		and NetworkingSquads.CreateExperienceInvite.getStatus(p, currentSquadId) == networkStatus.Fetching
end

local function selectHasInFlightOrExistingInvite(p): boolean
	local currentSquadId = getCurrentSquadId(p) -- inferred equivalent call
	if not currentSquadId then
		return false
	end

	local status = NetworkingSquads.CreateExperienceInvite.getStatus(p, currentSquadId)

	return status == networkStatus.Fetching or p.Squad.Squad.currentExperienceInvite ~= nil
end

local function useIsExperienceInvitePending()
	local currentSquadId = useCurrentSquadId()
	local isExperienceInviteRetryBlocked = useIsExperienceInviteRetryBlocked(currentSquadId)

	if fFlagUseSignalsForSquadExperienceInviteStatus then
		local result = useSelector(selectHasCurrentSquadId)
		local v

		if fFlagUseSignalsForSquadExperienceInvite then
			local result2 = useSelector(selectIsCreateExperienceInviteFetching)

			local signalState = useSignalState(GetSquadExperienceInviteStore(false).getHasCurrentExperienceInvite)
			v = result2 or signalState
		else
			v = useSelector(selectHasInFlightOrExistingInvite)
		end
		local signalState = useSignalState(GetSquadExperienceInviteStore(false).getIsExperienceInvitePending)

		return result and (signalState or v) or isExperienceInviteRetryBlocked
	end

	local result = useSelector(function(p): boolean
		local squad = p.Squad and p.Squad.Squad
		local squadId = squad and squad.currentSquad and squad.currentSquad.squadId

		if not squadId then
			return false
		end

		if squad and squad.currentExperienceInviteStatus then
			return true
		end

		local status = NetworkingSquads.CreateExperienceInvite.getStatus(p, squadId)
		local currentExperienceInvite = squad and squad.currentExperienceInvite

		if status == networkStatus.Fetching or currentExperienceInvite then
			return true
		end
		return false
	end)

	return result or isExperienceInviteRetryBlocked
end

return useIsExperienceInvitePending