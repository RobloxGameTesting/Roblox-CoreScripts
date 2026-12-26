local SocialCards = script:FindFirstAncestor("SocialCards")
local parent = SocialCards.Parent

local React = require(parent.React)
local RealtimeDelivery = require(parent.RealtimeDelivery)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local CallCardStatus = require(script.Parent.CallCardStatus)
local getCallCard = require(script.Parent.getCallCard)
local mapCallCard = require(script.Parent.mapCallCard)
local parseCallCard = require(script.Parent.parseCallCard)

local FFlagFriendsCallingDebugTraceLua = require(parent.FriendsCalling.FFlagFriendsCallingDebugTraceLua)
local GetFriendsCallingStore = require(parent.FriendsCalling.GetFriendsCallingStore)
local logFriendsCallingTelemetry = require(parent.FriendsCalling.logFriendsCallingTelemetry)
local FriendsCallingTelemetryEvent = require(parent.FriendsCalling.FriendsCallingTelemetryEvent)
local FriendsCallingTelemetryEventType = require(parent.FriendsCalling.FriendsCallingTelemetryEventType)
local FriendsCallingTelemetrySurface = require(parent.FriendsCalling.FriendsCallingTelemetrySurface)

local useSignalState = SignalsReact.useSignalState

local statusSet = {
	[CallCardStatus.Answered] = true,
	[CallCardStatus.Declined] = true,
	[CallCardStatus.Cancelled] = true,
	[CallCardStatus.Missed] = true,
}

local FriendsCallingPhase = Enum.FriendsCallingPhase

local byPhase = {
	[FriendsCallingPhase.Ringing] = CallCardStatus.Ringing,
	[FriendsCallingPhase.Active] = CallCardStatus.Ongoing,
	[FriendsCallingPhase.Ended] = CallCardStatus.Ended,
}

local function sameSnapshot(a, b): boolean
	if a == nil or b == nil then
		return a == b
	end
	return a.callId == b.callId
		and a.status == b.status
		and a.otherCallId == b.otherCallId
		and a.initiatorUserId == b.initiatorUserId
end

local function useCallCard(p)
	local callId = p.callId
	local state, setState = React.useState(nil)
	local ref = React.useRef(0)
	local ref2 = React.useRef(nil)

	local current = if state ~= nil and state.callId == callId then state else p
	local ref3 = React.useRef(current)
	ref3.current = current

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local foundCall
			local callId2
			for _, call in GetFriendsCallingStore(p).getCalls(p) do
				if call.callId == callId then
					foundCall = call
				elseif call.callId ~= "" and callId2 == nil then
					callId2 = call.callId
				end
			end
			return {
				callId = callId,
				status = if foundCall ~= nil then byPhase[foundCall.phase] else nil,
				otherCallId = callId2,
				initiatorUserId = if foundCall ~= nil then foundCall.initiatorUserId else nil,
			}
		end, sameSnapshot)
	end, { callId })
	local signalState = useSignalState(computed)
	local signalState2 = if signalState.callId == callId then signalState else nil
	local status = if signalState2 ~= nil then signalState2.status else nil

	local callback = React.useCallback(function()
		if computed(false).status ~= nil or statusSet[ref3.current.status] then
			return
		end
		ref.current += 1
		local current = ref.current
		getCallCard(callId, function(p2)
			if current ~= ref.current then
				if FFlagFriendsCallingDebugTraceLua then
					logFriendsCallingTelemetry(
						FriendsCallingTelemetrySurface.CallCard,
						FriendsCallingTelemetryEvent.CallCardRefreshStale,
						FriendsCallingTelemetryEventType.CheckPoint,
						callId
					)
				end
				return
			end
			local result = parseCallCard.applyCallCardRefresh(p, p2)
			if FFlagFriendsCallingDebugTraceLua then
				logFriendsCallingTelemetry(
					FriendsCallingTelemetrySurface.CallCard,
					FriendsCallingTelemetryEvent.CallCardRefreshed,
					FriendsCallingTelemetryEventType.CheckPoint,
					callId,
					{ status = result.status }
				)
			end
			setState(result)
		end)
	end, { callId, computed, p })

	React.useEffect(function()
		return function()
			ref.current += 1
		end
	end, {})

	React.useEffect(function()
		local current = if status ~= nil then callId else nil
		if ref2.current == callId and current == nil then
			callback()
		end
		ref2.current = current
	end, { callId, status, callback })

	RealtimeDelivery.useRealtimeNamespace("CallV2", function(list)
		if typeof(list) ~= "table" then
			return
		end
		for _, item in ipairs(list) do
			if typeof(item) == "table" and item.type == "CallCardUpdated" and item.callId == callId then
				callback()
				return
			end
		end
	end, { callId, callback })

	RealtimeDelivery.useRealtimeConnectionStateChanged("CallV2", function(connectionState, flag)
		if connectionState == Enum.ConnectionState.Connected and flag then
			callback()
		end
	end, { callback })

	local otherCallId = if signalState2 ~= nil then signalState2.otherCallId else nil
	local initiatorUserId = if signalState2 ~= nil then signalState2.initiatorUserId else nil
	local localPlayer = game:GetService("Players").LocalPlayer
	local isInitiator
	if initiatorUserId ~= nil and initiatorUserId ~= 0 and localPlayer ~= nil then
		isInitiator = localPlayer.UserId == initiatorUserId
	else
		isInitiator = current.isInitiator
	end

	if status ~= nil then
		local v = {
			callId = current.callId,
			isInitiator = isInitiator,
			status = status,
			durationSeconds = nil,
			enableJoin = current.enableJoin,
		}

		return
			v,
			otherCallId,
			true,
			if FFlagFriendsCallingDebugTraceLua then status else nil,
			FFlagFriendsCallingDebugTraceLua and "live" or nil
	end

	return
		current,
		otherCallId,
		false,
		nil,
		if FFlagFriendsCallingDebugTraceLua then state ~= nil and state.callId == callId and "refresh" or "message" else nil
end

return useCallCard