local FriendsCalling = script:FindFirstAncestor("FriendsCalling")
local parent = FriendsCalling.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local UserProfileStore = require(parent.UserProfiles.Stores).UserProfileStore

local CallParticipantCard = require(FriendsCalling.Components.CallParticipant.CallParticipantCard)
local FFlagFriendsCallingDebugTraceLua = require(FriendsCalling.Flags.FFlagFriendsCallingDebugTraceLua)
local GetFriendsCallingStore = require(FriendsCalling.Stores.GetFriendsCallingStore)
local logFriendsCallingTelemetry = require(FriendsCalling.Telemetry.logFriendsCallingTelemetry)
local FriendsCallingTelemetryEvent = require(FriendsCalling.Enums.FriendsCallingTelemetryEvent)
local FriendsCallingTelemetryEventType = require(FriendsCalling.Enums.FriendsCallingTelemetryEventType)
local FriendsCallingTelemetrySurface = require(FriendsCalling.Enums.FriendsCallingTelemetrySurface)
local Logger = require(FriendsCalling.Logger)
local getLocalUserId = require(FriendsCalling.Utils.getLocalUserId)

local FriendsCallingParticipantStatus = Enum.FriendsCallingParticipantStatus
local FriendsCallingPhase = Enum.FriendsCallingPhase

local useSignalState = SignalsReact.useSignalState

local function isBeingRung(participant): boolean -- 1 equivalent call inferred from this helper
	return participant.status == FriendsCallingParticipantStatus.Ringing
end

local function toCard(data, participant, signalState)
	local isInvited = participant.status == FriendsCallingParticipantStatus.Invited
	local isRinging = data.phase == FriendsCallingPhase.Ringing
	return {
		userId = participant.userId,
		name = signalState[tostring(participant.userId)] or "",
		statusText = isRinging and "Ringing" or nil,
		isMuted = participant.status == FriendsCallingParticipantStatus.Muted,
		isSpeaking = participant.isSpeaking,
		isDimmed = isRinging or isInvited,
		showStatusAnimation = isRinging,
	}
end

local function toCards(data, signalState)
	local localUserId = getLocalUserId()
	local cards = {}
	local cards2 = {}
	for _, participant in data.participants do
		if participant.userId ~= localUserId then
			local card = toCard(data, participant, signalState)
			if isBeingRung(participant) then -- inferred equivalent call
				table.insert(cards, card)
			else
				table.insert(cards2, card)
			end
		end
	end
	for _, card in cards2 do
		table.insert(cards, card)
	end
	return cards
end

local function getSelfParticipant(data) -- 1 equivalent call inferred from this helper
	local localUserId = getLocalUserId()
	for _, participant in data.participants do
		if participant.userId == localUserId then
			return participant
		end
	end
	return nil
end

local function useCallPipViewModel(data)
	local friendsCallingStore = GetFriendsCallingStore(false)
	local isExpanded = useSignalState(friendsCallingStore.getIsExpanded)
	local mapped = Cryo.List.map(data.participants, function(participant)
		return tostring(participant.userId)
	end)
	local text = table.concat(mapped, ",")

	local computed = React.useMemo(function()
		local namesByUserIds = UserProfileStore.get().fetchNamesByUserIds(mapped)
		return Signals.createComputed(function(p)
			local combinedNamesByUserId = {}
			local result = namesByUserIds(p)
			for _, v in result.data do
				combinedNamesByUserId[v.userId] = v.names.getCombinedName(p)
			end
			return combinedNamesByUserId
		end)
	end, { text })
	local signalState = useSignalState(computed)
	local isActive = data.phase == FriendsCallingPhase.Active
	local state, setState = React.useState(function()
		return if isActive then os.clock() else nil
	end)

	if isActive and state == nil then
		setState(os.clock())
	end

	local connectedAt = if isActive then state else nil
	local callId = data.callId
	local name = data.phase.Name
	React.useEffect(function()
		Logger:debug(
			"{} - pip applied: callId={}, phase={}, connectedAt={}",
			script.Name,
			callId,
			name,
			tostring(connectedAt)
		)
	end, { callId, connectedAt, name })
	local onExpand = friendsCallingStore.expand
	local onCollapse = friendsCallingStore.collapse
	if FFlagFriendsCallingDebugTraceLua then
		React.useEffect(function()
			logFriendsCallingTelemetry(
				FriendsCallingTelemetrySurface.CallPip,
				FriendsCallingTelemetryEvent.PipExpandedChanged,
				FriendsCallingTelemetryEventType.CheckPoint,
				callId,
				{ isExpanded = isExpanded }
			)
		end, { callId, isExpanded })
		React.useEffect(function()
			if connectedAt == nil then
				return
			end
			logFriendsCallingTelemetry(
				FriendsCallingTelemetrySurface.CallPip,
				FriendsCallingTelemetryEvent.PipConnected,
				FriendsCallingTelemetryEventType.CheckPoint,
				callId,
				{ connectedAt = connectedAt }
			)
		end, { callId, connectedAt })
		onExpand = React.useCallback(function()
			logFriendsCallingTelemetry(
				FriendsCallingTelemetrySurface.CallPip,
				FriendsCallingTelemetryEvent.UserExpandPip,
				FriendsCallingTelemetryEventType.UserAction,
				callId
			)
			friendsCallingStore.expand()
		end, { callId, friendsCallingStore.expand })
		onCollapse = React.useCallback(function()
			logFriendsCallingTelemetry(
				FriendsCallingTelemetrySurface.CallPip,
				FriendsCallingTelemetryEvent.UserCollapsePip,
				FriendsCallingTelemetryEventType.UserAction,
				callId
			)
			friendsCallingStore.collapse()
		end, { callId, friendsCallingStore.collapse })
	end
	return {
		isExpanded = isExpanded,
		onExpand = onExpand,
		onCollapse = onCollapse,
		connectedAt = connectedAt,
		isRinging = data.phase == FriendsCallingPhase.Ringing,
		participants = toCards(data, signalState),
		selfParticipant = getSelfParticipant(data), -- inferred equivalent call
	}
end

return useCallPipViewModel