local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local MessageBusService = game:GetService("MessageBusService")

local Constants = require(SquadsCore.Common.Constants)
local Logger = require(SquadsCore.Logger)
local RoduxSquads = require(SquadsCore.RoduxSquads)

local SquadExternalContractContext = require(SquadsCore.Components.SquadExternalContractProvider.SquadExternalContractContext)
local SquadState = require(SquadsCore.Enums.SquadState)
local SquadViewFlags = require(SquadsCore.Components.SquadExternalContractProvider.SquadViewFlags)
local fetchActiveSquad = require(SquadsCore.Thunks.fetchActiveSquad)
local serializeTable = require(SquadsCore.Utils.serializeTable)
local useSquadState = require(SquadsCore.Hooks.useSquadState)

local React = require(parent.React)
local RealtimeDelivery = require(parent.RealtimeDelivery)
local LuauPolyfill = require(parent.LuauPolyfill)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId

local clearInterval = LuauPolyfill.clearInterval
local clearTimeout = LuauPolyfill.clearTimeout
local setInterval = LuauPolyfill.setInterval
local setTimeout = LuauPolyfill.setTimeout

local defineFastInt = game:DefineFastInt("ActiveSquadPollingCardIntervalSeconds", 30)
local defineFastInt2 = game:DefineFastInt("ActiveSquadPollingLobbyIntervalSeconds", 60)
local defineFastInt3 = game:DefineFastInt("ActiveSquadPollingIdleIntervalSeconds", 120)
local defineFastInt4 = game:DefineFastInt("ActiveSquadInitPollingDelaySeconds", 3)

local messageId = MessageBusService:GetMessageId("Realtime", "appResume")

return function(p)
	local dispatch = useDispatch()
	local localUserId = tonumber(useLocalUserId()) or 0
	local state, setState = React.useState(false)

	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local squadViewFlags = squadExternalContract.useSquadViewFlags()
	local squadState = useSquadState()

	local state2, setState2 = React.useState(-1)

	React.useEffect(function()
		setState(false)
		local v = if p.currentSquadId ~= ""
			then setTimeout(function()
				dispatch(fetchActiveSquad())
				setState(true)
			end, defineFastInt4 * 1000)
			else nil

		return function()
			if v then
				clearTimeout(v)
			end
		end
	end, { p.currentSquadId })

	React.useEffect(function()
		local defineFastInt5
		if bit32.band(squadViewFlags, SquadViewFlags.SquadSystemMessage) ~= 0 then
			defineFastInt5 = defineFastInt
		elseif bit32.band(squadViewFlags, SquadViewFlags.SquadLobby) ~= 0 then
			defineFastInt5 = defineFastInt2
		else
			defineFastInt5 = defineFastInt3
		end

		local v = if state and p.currentSquadId ~= ""
			then setInterval(function()
				dispatch(fetchActiveSquad())
			end, defineFastInt5 * 1000)
			else nil

		return function()
			if v then
				clearInterval(v)
			end
		end
	end, { p.currentSquadId, squadViewFlags, state2, state })

	local callback = React.useCallback(function(p: number)
		if p > state2 then
			dispatch(fetchActiveSquad()):andThen(function()
				setState2(p)
			end)
		end
	end, { dispatch, fetchActiveSquad, setState2, state2 })

	RealtimeDelivery.useRealtimeNamespace(Constants.COMMUNICATION_CHANNEL_RTN_NAMESPACE, function(data)
		if data.ChannelType == Constants.SQUAD_CHANNEL_TYPE then
			Logger:debug(
				"Squad RTN received. Detail: {}, CurrentSquadId: {}, LocalUserId: {}",
				serializeTable(data),
				p.currentSquadId,
				localUserId
			)

			if p.currentSquadId == data.ChannelId then
				if
					data.Type == Constants.CHANNEL_LOCAL_USER_REMOVED_DETAIL_TYPE
					or data.Type == Constants.CHANNEL_DELETED_DETAIL_TYPE
				then
					dispatch(RoduxSquads.Actions.CurrentSquadUpdated(nil))
				elseif
					data.Type == Constants.CHANNEL_PARTICIPANT_ADDED_DETAIL_TYPE
					or data.Type == Constants.CHANNEL_PARTICIPANT_REMOVED_DETAIL_TYPE
					or data.Type == Constants.CHANNEL_UPDATED_DETAIL_TYPE
					or data.Type == Constants.CHANNEL_PARTICIPANT_INVITED_DETAIL_TYPE
				then
					callback(data.SequenceNumber)
				end
			elseif squadState ~= SquadState.Initializing then
				local v = data.Actor and data.Actor.Type == "User" and data.Actor.Id == tostring(localUserId)

				if
					data.Type == Constants.CHANNEL_CREATED_DETAIL_TYPE and v
					or data.Type == Constants.CHANNEL_LOCAL_USER_ADDED_DETAIL_TYPE
				then
					callback(data.SequenceNumber)
				end
			end
		end
	end, {
		p.currentSquadId,
		dispatch,
		localUserId,
		callback,
		squadState,
	})

	React.useEffect(function()
		local connection = MessageBusService:Subscribe(
			messageId,
			function()
				if p.currentSquadId ~= "" then
					dispatch(fetchActiveSquad())
				end
			end,
			false,
			true
		)
		return function()
			if connection then
				connection:Disconnect()
			end
		end
	end, { p.currentSquadId, dispatch })

	return nil
end