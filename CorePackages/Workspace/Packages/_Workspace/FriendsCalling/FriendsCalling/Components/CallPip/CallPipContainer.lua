local FriendsCalling = script:FindFirstAncestor("FriendsCalling")
local parent = FriendsCalling.Parent

local FriendsCallingService = game:GetService("FriendsCallingService")

local FloatingWindow = require(parent.FloatingWindow)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local RobloxAppHooks = require(parent.RobloxAppHooks)

local FriendsCallingExternalContext = require(FriendsCalling.Contexts.FriendsCallingExternalContext)
local FFlagFriendsCallingDebugTraceLua = require(FriendsCalling.Flags.FFlagFriendsCallingDebugTraceLua)
local GetFriendsCallingStore = require(FriendsCalling.Stores.GetFriendsCallingStore)
local logFriendsCallingTelemetry = require(FriendsCalling.Telemetry.logFriendsCallingTelemetry)
local FriendsCallingTelemetryEvent = require(FriendsCalling.Enums.FriendsCallingTelemetryEvent)
local FriendsCallingTelemetryEventType = require(FriendsCalling.Enums.FriendsCallingTelemetryEventType)
local FriendsCallingTelemetrySurface = require(FriendsCalling.Enums.FriendsCallingTelemetrySurface)
local passInputThrough = require(FriendsCalling.Utils.passInputThrough)
local CollapsedCallOverlay = require(script.Parent.CollapsedCallOverlay)
local ExpandedCallOverlay = require(script.Parent.ExpandedCallOverlay)
local resolveCardLayout = require(script.Parent.resolveCardLayout)
local useCallPipViewModel = require(script.Parent.useCallPipViewModel)

local DeviceOrientationMode = RobloxAppEnums.DeviceOrientationMode
local FriendsCallingParticipantStatus = Enum.FriendsCallingParticipantStatus
local useDeviceInsets = Responsive.useDeviceInsets
local useDeviceOrientation = RobloxAppHooks.useDeviceOrientation
local useTokens = Foundation.Hooks.useTokens

local udim = UDim2.fromOffset(120, 160)
local udim_2 = UDim2.fromOffset(44, 120)

local function renderStashedContent(state, ref, visiblePixels: number)
	local difference = udim_2.X.Offset - visiblePixels
	return React.createElement(Foundation.View, {
		ref = ref,
		tag = "size-full col align-x-center align-y-center radius-large clip bg-surface-200 stroke-standard stroke-default",
		testId = "friends-calling-pip-stashed",
	}, {
		Padding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, if state == FloatingWindow.Edge.Left then difference else 0),
			PaddingRight = UDim.new(0, if state == FloatingWindow.Edge.Right then difference else 0),
		}),
		Icon = React.createElement(Foundation.Icon, {
			name = if state == FloatingWindow.Edge.Left
				then Foundation.Enums.IconName.ChevronLargeRight
				else Foundation.Enums.IconName.ChevronLargeLeft,
			ref = passInputThrough,
			size = Foundation.Enums.IconSize.XLarge,
		}),
	})
end

local function toggleMicrophone(muted: boolean) -- 1 equivalent call inferred from this helper
	FriendsCallingService:SetMuted(muted)
end

local function toggleConversationAudio(muted: boolean) -- 1 equivalent call inferred from this helper
	FriendsCallingService:SetVolume(if muted then 0 else 0.5)
end

local function CallPipContainer(props)
	local host = props.host
	local callPipViewModel = useCallPipViewModel(props.call)
	local isExpanded = callPipViewModel.isExpanded
	local isRinging = callPipViewModel.isRinging
	local participants = callPipViewModel.participants
	local tokens = useTokens()
	local deviceBounds = useDeviceInsets()
	local deviceOrientation = useDeviceOrientation()
	local isPortrait = deviceOrientation ~= DeviceOrientationMode.Landscape
	local dragInputTarget, setDragInputTarget = React.useState(nil)
	local onDragInputTarget = React.useCallback(function(p)
		setDragInputTarget(p)
	end, {})
	local callId = props.call.callId
	local onEndCall = React.useCallback(function()
		if FFlagFriendsCallingDebugTraceLua then
			logFriendsCallingTelemetry(
				FriendsCallingTelemetrySurface.CallPip,
				FriendsCallingTelemetryEvent.UserEndCall,
				FriendsCallingTelemetryEventType.UserAction,
				callId,
				{ reason = "LuaEndAction" }
			)
		end

		FriendsCallingService:EndCall(callId, "LuaEndAction")
	end, { callId })
	local friendsCallingExternal = FriendsCallingExternalContext.useFriendsCallingExternal()
	local tryMuteExperienceVoice = friendsCallingExternal.tryMuteExperienceVoice
	local onOpenChat = friendsCallingExternal.onOpenChat
	local conversationId = props.call.conversationId
	local callback = React.useCallback(function()
		if onOpenChat == nil or conversationId == "" then
			return
		end
		callPipViewModel.onCollapse()
		onOpenChat(conversationId)
	end, { conversationId, onOpenChat, callPipViewModel.onCollapse })
	local status = if callPipViewModel.selfParticipant then callPipViewModel.selfParticipant.status else nil
	React.useEffect(
		function()
			if status == FriendsCallingParticipantStatus.Joined then
				if FFlagFriendsCallingDebugTraceLua then
					logFriendsCallingTelemetry(
						FriendsCallingTelemetrySurface.CallPip,
						FriendsCallingTelemetryEvent.AutoMuteExperienceVoice,
						FriendsCallingTelemetryEventType.CheckPoint,
						callId
					)
				end
				tryMuteExperienceVoice(false)
			end
		end,
		if FFlagFriendsCallingDebugTraceLua then { callId, status, tryMuteExperienceVoice } else {
			status,
			tryMuteExperienceVoice,
		}
	)

	local onToggleMicrophone = React.useCallback(function(muted: boolean)
		if FFlagFriendsCallingDebugTraceLua then
			logFriendsCallingTelemetry(
				FriendsCallingTelemetrySurface.CallPip,
				FriendsCallingTelemetryEvent.UserSetMuted,
				FriendsCallingTelemetryEventType.UserAction,
				callId,
				{ muted = muted }
			)
		end
		if not muted then
			tryMuteExperienceVoice(true)

			if GetFriendsCallingStore(false).getCallId(false) ~= callId then
				if FFlagFriendsCallingDebugTraceLua then
					logFriendsCallingTelemetry(
						FriendsCallingTelemetrySurface.CallPip,
						FriendsCallingTelemetryEvent.UnmuteAbortedCallChanged,
						FriendsCallingTelemetryEventType.Error,
						callId
					)
				end
				return
			end
		end
		toggleMicrophone(muted) -- inferred equivalent call
	end, { callId, tryMuteExperienceVoice })
	local onToggleConversationAudio = toggleConversationAudio
	if FFlagFriendsCallingDebugTraceLua then
		onToggleConversationAudio = React.useCallback(function(muted: boolean)
			logFriendsCallingTelemetry(
				FriendsCallingTelemetrySurface.CallPip,
				FriendsCallingTelemetryEvent.UserSetVolume,
				FriendsCallingTelemetryEventType.UserAction,
				callId,
				{
					muted = muted,
					volume = if muted then 0 else 0.5,
				}
			)
			toggleConversationAudio(muted) -- inferred equivalent call
		end, { callId })
	end
	local volume = props.call.volume
	local state, setState = React.useState(nil)
	local callback2 = React.useCallback(function(p)
		setState(if p.kind == FloatingWindow.PlacementKind.Stashed then p.edge else nil)
	end, {})
	local onPlacementChanged = callback2
	if FFlagFriendsCallingDebugTraceLua then
		onPlacementChanged = React.useCallback(function(data)
			callback2(data)
			local v = { kind = tostring(data.kind) }
			if data.kind == FloatingWindow.PlacementKind.Stashed then
				v.edge = tostring(data.edge)
			elseif data.kind == FloatingWindow.PlacementKind.CornerDocked then
				v.corner = tostring(data.corner)
			end
			logFriendsCallingTelemetry(
				FriendsCallingTelemetrySurface.CallPip,
				FriendsCallingTelemetryEvent.PipPlacementChanged,
				FriendsCallingTelemetryEventType.CheckPoint,
				callId,
				v
			)
		end, { callId, callback2 })
		local ref = React.useRef(false)
		React.useEffect(function()
			if not ref.current and state == nil then
				return
			end
			ref.current = true
			logFriendsCallingTelemetry(
				FriendsCallingTelemetrySurface.CallPip,
				FriendsCallingTelemetryEvent.PipStashed,
				FriendsCallingTelemetryEventType.CheckPoint,
				callId,
				{
					edge = if state ~= nil then tostring(state) else "none",
				}
			)
		end, { callId, state })
	end
	local cardLayout = resolveCardLayout({
		deviceBounds = deviceBounds,
		topStaysOpen = host.isInExperience,
		isPortrait = isPortrait,
		edgeMargin = tokens.Padding.Medium,
	})
	local stashOptions = cardLayout.collapsed.stashOptions

	local element
	if isExpanded then
		element = React.createElement(ExpandedCallOverlay, {
			connectedAt = callPipViewModel.connectedAt,
			hasRoundedCorners = cardLayout.expanded.hasRoundedCorners,
			isRinging = isRinging,
			onCollapse = callPipViewModel.onCollapse,
			onDragInputTarget = onDragInputTarget,
			onEndCall = onEndCall,
			onOpenChat = if conversationId ~= "" and onOpenChat ~= nil then callback else nil,
			onToggleConversationAudio = onToggleConversationAudio,
			onToggleMicrophone = onToggleMicrophone,
			participants = participants,
			selfParticipant = callPipViewModel.selfParticipant,
			callVolume = volume,
			topPadding = cardLayout.expanded.topPadding,
		})
	else
		element = React.createElement(CollapsedCallOverlay, {
			isRinging = isRinging,
			onDragInputTarget = onDragInputTarget,
			onToggleConversationAudio = onToggleConversationAudio,
			onToggleMicrophone = onToggleMicrophone,
			participant = participants[1],
			selfParticipant = callPipViewModel.selfParticipant,
			callVolume = volume,
		})
	end

	return React.createElement(FloatingWindow.Window, {
		behavior = FloatingWindow.Behaviors.CornerDock,
		boundsInsets = if isExpanded then cardLayout.expanded.boundsInsets else cardLayout.collapsed.boundsInsets,
		children =
			if state ~= nil then renderStashedContent(state, onDragInputTarget, stashOptions.visiblePixels) else element,

		displayOrder = host.displayOrder,
		dragInputTarget = dragInputTarget,
		dragThreshold = if state ~= nil then 10 else nil,

		draggable = not (isExpanded and isPortrait),
		enableStash = not isExpanded,
		initialCenter = UDim2.fromScale(0.85, 0.2),
		onActivated = if isExpanded then nil else callPipViewModel.onExpand,
		onPlacementChanged = onPlacementChanged,
		screenInsets = Enum.ScreenInsets.None,
		size = if state ~= nil then udim_2 elseif isExpanded then cardLayout.expanded.size else udim,

		stashOptions = stashOptions,
		testId = "friends-calling-pip",
	})
end

return CallPipContainer