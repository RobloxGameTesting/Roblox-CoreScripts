local FriendsCallingService = game:GetService("FriendsCallingService")

local ephemeralSessionCoordinator = script:FindFirstAncestor("EphemeralSessionCoordinator")
local parent = ephemeralSessionCoordinator.Parent

local React = require(parent.React)
local useSignalState = require(parent.SignalsReact).useSignalState
local roactRodux = require(parent.RoactUtils).Hooks.RoactRodux
local useDispatch = roactRodux.useDispatch
local useSelector = roactRodux.useSelector

local GetFriendsCallingStore = require(parent.FriendsCalling.GetFriendsCallingStore)
local Http = require(parent.SquadsCore.Http)
local leaveSquad = require(parent.SquadsCore.Thunks).leaveSquad
local useCurrentSquadId = require(parent.SquadsCore.Hooks).useCurrentSquadId

local SquadExternalContractContext = require(parent.SquadsCore.SquadExternalContractProvider).SquadExternalContractContext

local Logger = require(ephemeralSessionCoordinator.Logger)

local NetworkingSquads = Http.NetworkingSquads
local NetworkStatus = Http.RoduxNetworking.Enum.NetworkStatus

local config = {
	Call = "Call",
	Squad = "Squad",
	None = "None",
}

local function selectIsSquadPaused(p)
	local squad = p.Squad and p.Squad.Squad
	return if squad and squad.currentSquadPersist then squad.currentSquadPersist.isPaused else false
end

local function selectIsJoiningSquad(p): boolean
	if p.Squad == nil then
		return false
	end
	return NetworkingSquads.JoinSquad.getStatus(p, {}) == NetworkStatus.Fetching
		or NetworkingSquads.CreateOrJoinSquad.getStatus(p, {}) == NetworkStatus.Fetching
		or NetworkingSquads.ActOnPartyNudge.getStatus(p, {}) == NetworkStatus.Fetching
end

local function endCall(callId: string) -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		FriendsCallingService:EndCall(callId, "LuaEndAction")
	end)
	if not success then
		Logger:warning("FriendsCallingService:EndCall failed for {}: {}", callId, tostring(result))
	end
	return success
end

local function isCallLive(callId: string): boolean
	for _, child in FriendsCallingService:GetChildren() do
		if child.ClassName == "FriendsCallingInstance" and child.CallId == callId then
			return child.Phase ~= Enum.FriendsCallingPhase.Ended
		end
	end
	return false
end

local function pickWinner(data, callId: string, squadId: string, p: string?)
	if data == nil then
		return "Call"
	end

	local v
	if data.callId == callId then
		v = squadId ~= p or data.isJoiningSquad
	else
		v = data.winner == "Squad" and data.squadId == squadId
	end
	return v and "Squad" or "Call"
end

local function resolveConflict(current, callId: string?, currentSquadId: string?, current2: string?)
	if callId == nil or currentSquadId == nil then
		return "None", false
	end
	if current ~= nil and current.callId == callId and current.squadId == currentSquadId then
		return current.winner, false
	end

	local kind
	if current == nil then
		kind = config.Call
	elseif if current.callId == callId then currentSquadId ~= current2 or current.isJoiningSquad else current.winner == config.Squad and current.squadId == currentSquadId then
		kind = config.Squad
	else
		kind = config.Call
	end

	if kind == "Squad" then
		Logger:info("Squad {} is newer than call {}, ending the call", currentSquadId, callId)
		if not endCall(callId) then -- inferred equivalent call
			kind = isCallLive(callId) and "Call" or "None"
		end
	end
	return kind, kind == "Call"
end

local function EphemeralSessionCoordinator()
	local dispatch = useDispatch()
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local callId = useSignalState(GetFriendsCallingStore(false).getCallId)
	local currentSquadId = useCurrentSquadId()
	local result = useSelector(selectIsSquadPaused)
	local isJoiningSquad = useSelector(selectIsJoiningSquad)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	React.useEffect(
		function()
			if result then
				ref.current = nil
				return
			end
			local current = ref.current

			if current == nil or current.callId ~= callId then
				ref2.current = nil
			end

			local conflict, v = resolveConflict(current, callId, currentSquadId, ref2.current)
			ref.current = {
				callId = callId,
				squadId = currentSquadId,
				isJoiningSquad = isJoiningSquad,
				winner = conflict,
			}

			if v then
				Logger:info("Call {} is active in squad {}, leaving the squad", callId, currentSquadId)
				ref2.current = currentSquadId
				dispatch(leaveSquad(
					nil,
					squadExternalContract.setSquadPrompt,
					nil,
					squadExternalContract.squadLocation,
					true
				))
			end
		end,
		{
			callId,
			currentSquadId,
			result,
			isJoiningSquad,
			dispatch,
			squadExternalContract.setSquadPrompt,
			squadExternalContract.squadLocation,
		}
	)

	return nil
end

return EphemeralSessionCoordinator