local SocialServerDrivenUi = script:FindFirstAncestor("SocialServerDrivenUi")
local parent = SocialServerDrivenUi.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local SduiActionType = SduiCoreSystem.SduiActionType

local AppChatNetworking = require(parent.AppChatNetworking)
local recordModalSequenceResponse = AppChatNetworking.http.RecordModalSequenceResponse
local getSduiApiStore = require(parent.SduiSharedUtilities).getSduiApiStore
local recordedModalActions = require(SocialServerDrivenUi.Common.recordedModalActions)

local function orNil(value) -- 4 equivalent calls inferred from this helper
	return if typeof(value) == "string" and value ~= "" then value else nil
end

local function SduiRecordPartyChatConversationUpsellAcknowledgementAction(p, _, data)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		data.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.RecordPartyChatConversationUpsellAcknowledgement,
			message = "Missing actionParams",
		}, data.appPage)
		return
	end

	local modalAction = actionParams.modalAction
	local actionType = recordedModalActions.toRecordedModalAction(modalAction)
	if actionType == nil then
		data.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.RecordPartyChatConversationUpsellAcknowledgement,
			message = `Invalid or missing modalAction: {tostring(modalAction)}`,
			propName = "modalAction",
		}, data.appPage)
		return
	end
	local modalSequence = orNil(actionParams.modalSequence) -- inferred equivalent call
	if modalSequence == nil then
		data.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.RecordPartyChatConversationUpsellAcknowledgement,
			message = "Missing actionParam: modalSequence",
			propName = "modalSequence",
		}, data.appPage)
		return
	end
	local modalVariant = orNil(actionParams.modalVariant) -- inferred equivalent call
	local conversationId = orNil(actionParams.conversationId) -- inferred equivalent call
	local result = orNil(actionParams.friendId) -- inferred equivalent call
	if conversationId == nil and result == nil then
		data.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.RecordPartyChatConversationUpsellAcknowledgement,
			message = "Missing actionParam: one of conversationId or friendId is required",
			propName = "conversationId",
		}, data.appPage)
		return
	end

	local friendId = if conversationId == nil then result else nil

	recordModalSequenceResponse(nil, {
		actionType = actionType,
		modalSequence = modalSequence,
		modalVariant = modalVariant,
		conversationId = conversationId,
		friendId = friendId,
	}):catch(function(err)
		data.dependencies.logger.reportError(SduiErrorType.ActionNetworkRequestFailed, {
			name = SduiActionType.RecordPartyChatConversationUpsellAcknowledgement,
			message = `RecordModalSequenceResponse failed: {tostring(err)}`,
		}, data.appPage)
	end)

	if modalAction == recordedModalActions.ModalAction.Close and data.configKey ~= nil then
		local clearConfigEntries = getSduiApiStore().clearConfigEntries
		if clearConfigEntries then
			clearConfigEntries(data.configKey)
		end
	end
end

return SduiRecordPartyChatConversationUpsellAcknowledgementAction