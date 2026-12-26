local MessageBusService = game:GetService("MessageBusService")

local messageId = MessageBusService:GetMessageId("Call", "initCall")
local messageId2 = MessageBusService:GetMessageId("Call", "answerCall")
local messageId3 = MessageBusService:GetMessageId("Call", "answerSuccessCall")
local messageId4 = MessageBusService:GetMessageId("Call", "rejectCall")
local messageId5 = MessageBusService:GetMessageId("Call", "cancelCall")
local messageId6 = MessageBusService:GetMessageId("Call", "teleportSuccessCall")
local messageId7 = MessageBusService:GetMessageId("Call", "finishCall")
local messageId8 = MessageBusService:GetMessageId("Call", "updateMicAndCamState")
local messageId9 = MessageBusService:GetMessageId("Call", "handleInitCall")
local messageId10 = MessageBusService:GetMessageId("Call", "handleConnectingCall")
local messageId11 = MessageBusService:GetMessageId("Call", "handleTeleportingCall")
local messageId12 = MessageBusService:GetMessageId("Call", "handleActiveCall")
local messageId13 = MessageBusService:GetMessageId("Call", "handleEndCall")
local messageId14 = MessageBusService:GetMessageId("Call", "handleCallMessage")
local messageId15 = MessageBusService:GetMessageId("Call", "handleMicAndCamChanged")
local messageId16 = MessageBusService:GetMessageId("Call", "handleTransferCallTeleportLeave")
local messageId17 = MessageBusService:GetMessageId("Call", "handleTransferCallTeleportJoin")

return {
	NAME = "Call",

	MESSAGE_INIT_CALL = messageId,
	MESSAGE_ANSWER_CALL = messageId2,
	MESSAGE_ANSWER_SUCCESS_CALL = messageId3,
	MESSAGE_REJECT_CALL = messageId4,
	MESSAGE_CANCEL_CALL = messageId5,
	MESSAGE_TELEPORT_SUCCESS_CALL = messageId6,
	MESSAGE_FINISH_CALL = messageId7,
	MESSAGE_UDPATE_MIC_AND_CAM_STATE = messageId8,
	MESSAGE_HANDLE_INIT_CALL = messageId9,
	MESSAGE_HANDLE_CONNECTING_CALL = messageId10,
	MESSAGE_HANDLE_TELEPORTING_CALL = messageId11,
	MESSAGE_HANDLE_ACTIVE_CALL = messageId12,
	MESSAGE_HANDLE_END_CALL = messageId13,
	MESSAGE_HANDLE_CALL_MESSAGE = messageId14,
	MESSAGE_HANDLE_MIC_AND_CAM_CHANGED = messageId15,
	MESSAGE_HANDLE_TRANSFER_CALL_TELEPORT_LEAVE = messageId16,
	MESSAGE_HANDLE_TRANSFER_CALL_TELEPORT_JOIN = messageId17,
	METHOD_GET_CALL_STATE = "getCallState",
}