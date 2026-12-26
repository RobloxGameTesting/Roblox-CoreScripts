local ShouldShowVoiceDebugRoleViews = require(script.Parent.Parent.ShouldShowVoiceDebugRoleViews)
local VoiceDebugViewerRole = require(script.Parent.VoiceDebugViewerRole)
local VoiceDebugRoleConstants = require(script.Parent.VoiceDebugRoleConstants)

local EventName = VoiceDebugRoleConstants.EventName
local OperationType = VoiceDebugRoleConstants.OperationType

local v = {
	[VoiceDebugViewerRole.Player] = true,
	[VoiceDebugViewerRole.Creator] = true,
}

local v2 = { [VoiceDebugViewerRole.Creator] = true }

local v3 = {
	rttMs = v2,
	incomingStreams = v2,
	outgoingStreams = v2,
	incomingJitterMs = v2,
	outgoingJitterMs = v2,
	incomingPackets = v2,
	outgoingPackets = v2,
	incomingPacketsLost = v2,
	outgoingPacketsLost = v2,
	incomingPacketsDiscarded = v2,
	outgoingPacketsDiscarded = v2,
	jitterBufferDelayMs = v2,
	incomingBitrateKbps = v2,
	outgoingBitrateKbps = v2,
	outgoingCodec = v2,
	incomingLossPercent = v2,
	outgoingLossPercent = v2,
}

local v4 = {
	[EventName.VoiceSetupFailed] = v,
	[EventName.ReJoinedVoice] = v,
	[EventName.ReJoinedVoiceV2] = v,
	[EventName.ClientRetryJoin] = v,
	[EventName.ClientRetryJoinWithConfig] = v,
	[EventName.JoinedVoice] = v2,
	[EventName.JoinedVoiceV2] = v2,
	[EventName.VoiceChatSubscriptionInitialBatchEmpty] = v2,
	[EventName.VoiceMigration] = v2,
	[EventName.ACSCleanup] = v2,
	[EventName.VoiceChatPlayerMuteStatusChangedEvent] = v2,
	[EventName.VoiceChatPlayerMuteStateChangedClientToServer] = v2,
	[EventName.VoiceChatPlayerMuteStateChangedServerToClient] = v2,
}

local v5 = {
	[OperationType.ClientJoinOperation] = v,
	[OperationType.ClientLeaveOperation] = v,
	[OperationType.ClientMuteUnmuteOperation] = v,
	[OperationType.ClientPeerLocalMuteUnmuteOperation] = v,
	[OperationType.ConnectOperation] = v2,
}

local v6 = {
	[OperationType.ClientLeaveOperation] = v2,
	[OperationType.ClientCullingOperation] = v2,
}

local operations = { OperationType.ClientLeaveOperation, OperationType.ClientCullingOperation }

local function allows(dict, key: string?, key2: string?): boolean -- 4 equivalent calls inferred from this helper
	if key == nil or key2 == nil then
		return false
	end
	local entry = dict[key2]
	return entry ~= nil and entry[key] == true
end

local function canSeeStat(p: string?, item: string?) -- 1 equivalent call inferred from this helper
	if not ShouldShowVoiceDebugRoleViews() then
		return false
	end
	return allows(v3, p, item) -- inferred equivalent call
end

local function canSeeEvent(a: string?, b: string?)
	if not ShouldShowVoiceDebugRoleViews() then
		return false
	end
	return allows(v4, a, b) -- inferred equivalent call
end

local function canSeeOperation(a: string?, b: string?)
	if not ShouldShowVoiceDebugRoleViews() then
		return false
	end
	return allows(v5, a, b) -- inferred equivalent call
end

local function canSeeOperationSummary(a: string?, b: string?)
	if not ShouldShowVoiceDebugRoleViews() then
		return false
	end
	return allows(v6, a, b) -- inferred equivalent call
end

local function filterStatKeys(p: string?, items)
	if not ShouldShowVoiceDebugRoleViews() then
		return {}
	end
	local result = {}
	for _, item in items do
		if canSeeStat(p, item) then -- inferred equivalent call
			table.insert(result, item)
		end
	end
	return result
end

local function getStatFields()
	if not ShouldShowVoiceDebugRoleViews() then
		return {}
	end
	return v3
end

local function getEventNames()
	if not ShouldShowVoiceDebugRoleViews() then
		return {}
	end
	return v4
end

local function getOperationTypes()
	if not ShouldShowVoiceDebugRoleViews() then
		return {}
	end
	return v5
end

local function getSummarizedOperationTypes()
	if not ShouldShowVoiceDebugRoleViews() then
		return {}
	end
	return v6
end

local function getSummarizedOperationOrder()
	if not ShouldShowVoiceDebugRoleViews() then
		return {}
	end
	return operations
end

return {
	getStatFields = getStatFields,
	getEventNames = getEventNames,
	getOperationTypes = getOperationTypes,
	getSummarizedOperationTypes = getSummarizedOperationTypes,
	getSummarizedOperationOrder = getSummarizedOperationOrder,
	canSeeStat = canSeeStat,
	canSeeEvent = canSeeEvent,
	canSeeOperation = canSeeOperation,
	canSeeOperationSummary = canSeeOperationSummary,
	filterStatKeys = filterStatKeys,
}