local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local types = require(AppChat.types)

local UIBlox = require(parent.UIBlox)
local Logger = require(script.Parent.Logger)
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local memo = React.memo
local useTelemetry = require(AppChat.Telemetry.useTelemetry)
local ChatDetailsTelemetryEvents = require(AppChat.Components.ChatDetails.ChatDetailsTelemetryEvents)
local ChatDialogTelemetryLayer = require(AppChat.Telemetry.Layers.ChatDialogTelemetryLayer)

local ModalBottomSheet = UIBlox.ModalBottomSheet

local v = {
	conversationId = nil,
	participantId = nil,
	showRemoveUserButton = false,
	showViewProfileButton = true,
	showChatButton = false,
	viewProfileText = "localizedText.ViewProfile",
	chatText = "localizedText.Chat",
	reportUserText = "localizedText.ReportUser",
	removeFromGroupText = "localizedText.RemoveFromGroup",
	cancelText = "localizedText.Cancel",

	openViewProfile = function(_)
		Logger:warning("openViewProfile was not passed to ParticipantDialogDeprecated")
	end,
	openChat = function(...)
		Logger:warning("openChat was not passed to ParticipantDialogDeprecated")
	end,
	openReportUser = function(...)
		Logger:warning("openReportUser was not passed to ParticipantDialogDeprecated")
	end,
	openRemoveUserDialog = function(...)
		Logger:warning("openRemoveUserDialog was not passed to ParticipantDialogDeprecated")
	end,
	onDismiss = function(_)
		Logger:warning("onDismiss was not passed to ParticipantDialogDeprecated")
	end,
}

function ParticipantDialogDeprecated(p)
	local joined = Cryo.Dictionary.join(v, p)
	local telemetry = useTelemetry(ChatDialogTelemetryLayer.Context)
	local conversationId = joined.conversationId
	local participantId = joined.participantId
	local showRemoveUserButton = joined.showRemoveUserButton
	local onDismiss = joined.onDismiss or function() end

	local buttonModels = {}

	local function insertAction(text: string?, callback, flag: boolean?) -- 5 equivalent calls inferred from this helper
		table.insert(buttonModels, {
			text = text,
			stayOnActivated = if flag then true else nil,
			onActivated = if flag then nil else callback,
		})
	end

	if joined.showViewProfileButton then
		insertAction(joined.viewProfileText, function() -- inferred equivalent call
			Logger:info("User activated viewProfile | userId: {}", participantId)
			joined.openViewProfile(participantId)
		end)
	end

	if joined.showChatButton then
		insertAction(joined.chatText, function() -- inferred equivalent call
			Logger:info("User activated openChat | userId: {}", participantId)
			telemetry.emit(ChatDetailsTelemetryEvents.ParticipantDialogChatClicked, {})
			joined.openChat(participantId)
		end)
	end

	insertAction(joined.reportUserText, function() -- inferred equivalent call
		Logger:info("User activated reportUser | userId: {}, conversationId: {}", participantId, conversationId)
		telemetry.emit(ChatDetailsTelemetryEvents.ParticipantDialogReportUserClicked, {})
		joined.openReportUser(participantId, conversationId)
	end)

	if showRemoveUserButton then
		insertAction(joined.removeFromGroupText, function() -- inferred equivalent call
			joined.openRemoveUserDialog(participantId, conversationId)
		end)
	end

	insertAction(joined.cancelText, onDismiss) -- inferred equivalent call

	return React.createElement(ModalBottomSheet, {
		bottomGap = 10,
		onDismiss = onDismiss,
		buttonModels = buttonModels,
		screenWidth = 400,
		showImages = false,
	})
end

return memo(ParticipantDialogDeprecated)