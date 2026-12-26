local parent = script.Parent
local parent2 = parent.Parent

local Promise = require(parent2.Promise)

local CallProtocolConstants = require(parent.CallProtocolConstants)
local CallProtocolTypes = require(parent.CallProtocolTypes)

local MessageBusService = game:GetService("MessageBusService")

local CallProtocol = ({})
CallProtocol.__index = CallProtocol

function CallProtocol.new()
	return setmetatable({}, CallProtocol)
end

function CallProtocol:initCall(
	callerId: number,
	calleeId: number,
	callerCombinedName: string,
	calleeCombinedName: string,
	muted: boolean,
	camEnabled: boolean,
	callerUniqueIdentifier: string,
	tag: string?
)
	local v = {
		callerId = callerId,
		calleeId = calleeId,
		callerCombinedName = callerCombinedName,
		calleeCombinedName = calleeCombinedName,
		muted = muted,
		camEnabled = camEnabled,
		callerUniqueIdentifier = callerUniqueIdentifier,
		tag = tag or "",
	}

	MessageBusService:Publish(CallProtocolConstants.MESSAGE_INIT_CALL, v)
end

function CallProtocol:answerCall(callId: string)
	MessageBusService:Publish(CallProtocolConstants.MESSAGE_ANSWER_CALL, { callId = callId })
end

function CallProtocol:answerSuccessCall(callId: string)
	MessageBusService:Publish(CallProtocolConstants.MESSAGE_ANSWER_SUCCESS_CALL, { callId = callId })
end

function CallProtocol:rejectCall(callId: string)
	MessageBusService:Publish(CallProtocolConstants.MESSAGE_REJECT_CALL, { callId = callId })
end

function CallProtocol:cancelCall(callId: string)
	MessageBusService:Publish(CallProtocolConstants.MESSAGE_CANCEL_CALL, { callId = callId })
end

function CallProtocol:teleportSuccessCall(callId: string)
	MessageBusService:Publish(CallProtocolConstants.MESSAGE_TELEPORT_SUCCESS_CALL, {
		callId = callId,
	})
end

function CallProtocol:finishCall(callId: string)
	MessageBusService:Publish(CallProtocolConstants.MESSAGE_FINISH_CALL, { callId = callId })
end

function CallProtocol:getCallState()
	local promise = Promise.new(function(resolve, _)
		MessageBusService:MakeRequest(
			CallProtocolConstants.NAME,
			CallProtocolConstants.METHOD_GET_CALL_STATE,
			{},
			function(p)
				resolve(p)
			end,
			{}
		)
	end)
	return promise
end

function CallProtocol:updateMicAndCamState(muted, camEnabled)
	local v = {}
	if muted ~= nil then
		v.muted = muted
	end

	if camEnabled ~= nil then
		v.camEnabled = camEnabled
	end
	MessageBusService:Publish(CallProtocolConstants.MESSAGE_UDPATE_MIC_AND_CAM_STATE, v)
end

function CallProtocol:listenToHandleInitCall(callback)
	return MessageBusService:Subscribe(CallProtocolConstants.MESSAGE_HANDLE_INIT_CALL, callback, false, true)
end

function CallProtocol:listenToHandleConnectingCall(callback)
	return MessageBusService:Subscribe(CallProtocolConstants.MESSAGE_HANDLE_CONNECTING_CALL, callback, false, true)
end

function CallProtocol:listenToHandleTeleportingCall(callback)
	return MessageBusService:Subscribe(CallProtocolConstants.MESSAGE_HANDLE_TELEPORTING_CALL, callback, false, true)
end

function CallProtocol:listenToHandleActiveCall(callback)
	return MessageBusService:Subscribe(CallProtocolConstants.MESSAGE_HANDLE_ACTIVE_CALL, callback, false, true)
end

function CallProtocol:listenToHandleEndCall(callback)
	return MessageBusService:Subscribe(CallProtocolConstants.MESSAGE_HANDLE_END_CALL, callback, false, true)
end

function CallProtocol:listenToHandleCallMessage(callback)
	return MessageBusService:Subscribe(CallProtocolConstants.MESSAGE_HANDLE_CALL_MESSAGE, callback, false, true)
end

function CallProtocol:listenToHandleMicAndCamChanged(callback)
	return MessageBusService:Subscribe(CallProtocolConstants.MESSAGE_HANDLE_MIC_AND_CAM_CHANGED, callback, false, true)
end

function CallProtocol:listenToHandleTransferCallTeleportLeave(callback)
	return MessageBusService:Subscribe(
		CallProtocolConstants.MESSAGE_HANDLE_TRANSFER_CALL_TELEPORT_LEAVE,
		callback,
		false,
		true
	)
end

function CallProtocol:listenToHandleTransferCallTeleportJoin(callback)
	return MessageBusService:Subscribe(
		CallProtocolConstants.MESSAGE_HANDLE_TRANSFER_CALL_TELEPORT_JOIN,
		callback,
		false,
		true
	)
end

CallProtocol.default = CallProtocol.new()

return CallProtocol