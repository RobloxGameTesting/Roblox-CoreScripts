local ShouldShowVoiceDebugRoleViews = require(script.Parent.Parent.ShouldShowVoiceDebugRoleViews)
local VoiceDebugViewerRole = require(script.Parent.VoiceDebugViewerRole)
local VoiceDebugOperationLabels = require(script.Parent.VoiceDebugOperationLabels)
local VoiceDebugRoleConstants = require(script.Parent.VoiceDebugRoleConstants)

local EventName = VoiceDebugRoleConstants.EventName
local OperationType = VoiceDebugRoleConstants.OperationType
local Text = VoiceDebugRoleConstants.Text

local dict = {
	[EventName.VoiceSetupFailed] = Text.VoiceSetupFailedLabel,
	[EventName.ReJoinedVoice] = Text.Reconnected,
	[EventName.ReJoinedVoiceV2] = Text.Reconnected,
	[EventName.ClientRetryJoin] = Text.Reconnecting,
	[EventName.ClientRetryJoinWithConfig] = Text.Reconnecting,
}

local set = {
	[EventName.ClientRetryJoin] = true,
	[EventName.ClientRetryJoinWithConfig] = true,
}

local set2 = {
	[EventName.ReJoinedVoice] = true,
	[EventName.ReJoinedVoiceV2] = true,
	[EventName.JoinedVoice] = true,
	[EventName.JoinedVoiceV2] = true,
	[EventName.VoiceSetupFailed] = true,
}

local notes = {
	[EventName.JoinedVoice] = Text.JoinSucceededNote,
	[EventName.JoinedVoiceV2] = Text.JoinSucceededNote,
	[EventName.VoiceChatSubscriptionInitialBatchEmpty] = Text.JoinedHearsNoOneNote,
	[EventName.VoiceMigration] = Text.MigrationNote,
	[EventName.ACSCleanup] = Text.TeardownConfirmedNote,
}

local labels = {
	[OperationType.ClientJoinOperation] = Text.JoinedVoiceLabel,
	[OperationType.ClientLeaveOperation] = Text.LeftVoiceLabel,
	[OperationType.ClientMuteUnmuteOperation] = Text.MicToggledLabel,
	[OperationType.ClientPeerLocalMuteUnmuteOperation] = Text.PeerHearingToggledLabel,
}

local function labelForEvent(p: string, key: string)
	if not ShouldShowVoiceDebugRoleViews() then
		return ""
	end
	if p == VoiceDebugViewerRole.Player then
		return dict[key] or VoiceDebugOperationLabels.labelForEventName(key)
	end
	local labelForEventName = VoiceDebugOperationLabels.labelForEventName(key)
	local note = notes[key]
	if note then
		return labelForEventName .. Text.CreatorNoteSeparator .. note
	end
	return labelForEventName
end

local function labelForOperation(p: string, key: string, text: string)
	if not ShouldShowVoiceDebugRoleViews() then
		return ""
	end
	if p == VoiceDebugViewerRole.Player then
		return labels[key] or VoiceDebugOperationLabels.labelForOperationType(key)
	end
	local match = text:match("::(.+)$") or text
	return VoiceDebugOperationLabels.labelForOperationType(key) .. Text.OperationStateSeparator
		.. VoiceDebugOperationLabels.humanizeName(match)
end

local function isReconnecting(items): boolean
	if not ShouldShowVoiceDebugRoleViews() then
		return false
	end
	for _, item in items do
		if set[item] then
			return true
		elseif set2[item] then
			return false
		end
	end
	return false
end

local function getPlayerEventLabels()
	if not ShouldShowVoiceDebugRoleViews() then
		return {}
	end
	return dict
end

local function getCreatorEventNotes()
	if not ShouldShowVoiceDebugRoleViews() then
		return {}
	end
	return notes
end

local function getPlayerOperationLabels()
	if not ShouldShowVoiceDebugRoleViews() then
		return {}
	end
	return labels
end

return {
	getPlayerEventLabels = getPlayerEventLabels,
	getCreatorEventNotes = getCreatorEventNotes,
	getPlayerOperationLabels = getPlayerOperationLabels,
	labelForEvent = labelForEvent,
	labelForOperation = labelForOperation,
	isReconnecting = isReconnecting,
}