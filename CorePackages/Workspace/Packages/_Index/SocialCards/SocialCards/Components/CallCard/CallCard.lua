local SocialCards = script:FindFirstAncestor("SocialCards")
local parent = SocialCards.Parent

local Foundation = require(parent.Foundation)
local FFlagFriendsCallingDebugTraceLua = require(parent.FriendsCalling.FFlagFriendsCallingDebugTraceLua)
local GetFriendsCallingStore = require(parent.FriendsCalling.GetFriendsCallingStore)
local logFriendsCallingTelemetry = require(parent.FriendsCalling.logFriendsCallingTelemetry)
local startCall = require(parent.FriendsCalling.startCall)
local FriendsCallingTelemetryEvent = require(parent.FriendsCalling.FriendsCallingTelemetryEvent)
local FriendsCallingTelemetryEventType = require(parent.FriendsCalling.FriendsCallingTelemetryEventType)
local FriendsCallingTelemetrySurface = require(parent.FriendsCalling.FriendsCallingTelemetrySurface)
local React = require(parent.React)

local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize
local Text = Foundation.Text
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local CallCardStatus = require(SocialCards.Components.CallCard.CallCardStatus)
local CallDetailsDialog = require(SocialCards.Components.CallCard.CallDetailsDialog)
local mapCallCard = require(SocialCards.Components.CallCard.mapCallCard)
local parseCallCard = require(SocialCards.Components.CallCard.parseCallCard)
local RingingIndicator = require(SocialCards.Components.CallCard.RingingIndicator)
local useCallCard = require(SocialCards.Components.CallCard.useCallCard)

local FriendsCallingService = game:GetService("FriendsCallingService")

local udim = UDim.new(0, 20)

local function CallCard(props)
	local tokens = useTokens()
	local messageCard = React.useMemo(function()
		return parseCallCard.parseMessageCard({
			call_id = props.call_id,
			duration_seconds = props.duration_seconds,
			enable_join = props.enable_join,
			is_initiator = props.is_initiator,
			status = props.status,
		})
	end, { props.call_id, props.duration_seconds, props.enable_join, props.is_initiator, props.status })
	local callCard, v, hasLocalCall, liveStatus, cardSource = useCallCard(messageCard)
	local callId = callCard.callId
	local conversationId = props.conversationId
	local state, setState = React.useState(false)
	local callback = React.useCallback(function()
		if FFlagFriendsCallingDebugTraceLua then
			logFriendsCallingTelemetry(
				FriendsCallingTelemetrySurface.CallCard,
				FriendsCallingTelemetryEvent.UserExpandPip,
				FriendsCallingTelemetryEventType.UserAction,
				callId
			)
		end
		GetFriendsCallingStore(false).expand()
	end, if FFlagFriendsCallingDebugTraceLua then { callId } else {})
	local onAccept = React.useCallback(function()
		setState(false)
		if FFlagFriendsCallingDebugTraceLua then
			logFriendsCallingTelemetry(
				FriendsCallingTelemetrySurface.CallCard,
				FriendsCallingTelemetryEvent.UserAnswerCall,
				FriendsCallingTelemetryEventType.UserAction,
				callId
			)
		end
		local success, result = pcall(function()
			FriendsCallingService:AnswerCall(callId)
		end)
		if not success and FFlagFriendsCallingDebugTraceLua then
			logFriendsCallingTelemetry(
				FriendsCallingTelemetrySurface.CallCard,
				FriendsCallingTelemetryEvent.UserAnswerCallFailed,
				FriendsCallingTelemetryEventType.Error,
				callId,
				{ error = tostring(result) }
			)
		end
	end, { callId })
	local onDecline = React.useCallback(function()
		setState(false)
		pcall(function()
			FriendsCallingService:EndCall(callId, "LuaEndAction")
		end)
	end, { callId })
	local onCall = React.useCallback(function()
		setState(false)
		local v = { conversationId = conversationId }
		local v2 = { conversationId = conversationId }
		startCall(v, FriendsCallingTelemetrySurface.CallCard, v2)
	end, { conversationId })
	local callback2 = React.useCallback(function()
		setState(true)
	end, {})
	local onClose = React.useCallback(function()
		setState(false)
	end, {})
	if FFlagFriendsCallingDebugTraceLua then
		React.useEffect(function()
			logFriendsCallingTelemetry(
				FriendsCallingTelemetrySurface.CallCard,
				FriendsCallingTelemetryEvent.CallCardRendered,
				FriendsCallingTelemetryEventType.CheckPoint,
				callId,
				{
					cardSource = cardSource,
					liveStatus = if liveStatus ~= nil then liveStatus else "none",
					status = callCard.status,
				}
			)
		end, { callId, callCard.status, cardSource, liveStatus })
	end
	local mappedCallCard = mapCallCard(
		callCard,
		if hasLocalCall and v == nil then onAccept else nil,
		if v == nil then onCall else nil,
		if hasLocalCall then callback else nil
	)

	React.useEffect(function()
		setState(false)
	end, { callId, callCard.status, v })
	local v2 = if callCard.status == CallCardStatus.Ongoing then mappedCallCard.onActivated else callback2
	if FFlagFriendsCallingDebugTraceLua and mappedCallCard.onActivated ~= nil and v2 ~= nil then
		local fn = v2
		v2 = function()
			local branch = fn == callback2 and "openDialog"
				or fn == onAccept and "answer"
				or fn == callback and "expand"
				or "startCall"

			logFriendsCallingTelemetry(
				FriendsCallingTelemetrySurface.CallCard,
				FriendsCallingTelemetryEvent.UserCallCardClicked,
				FriendsCallingTelemetryEventType.UserAction,
				callId,
				{
					branch = branch,
					cardSource = cardSource,
					conversationId = conversationId,
					description = mappedCallCard.description,
					durationSeconds = callCard.durationSeconds,
					enableJoin = callCard.enableJoin,
					hasLocalCall = hasLocalCall,
					hasOtherCall = v ~= nil,
					isInitiator = callCard.isInitiator,
					isRinging = mappedCallCard.isRinging,
					liveStatus = if liveStatus ~= nil then liveStatus else "none",
					status = callCard.status,
					title = mappedCallCard.title,
				}
			)
			fn()
		end
	end
	return React.createElement(View, {
		Size = UDim2.fromOffset(200, 0),
		cornerRadius = udim,
		onActivated = if mappedCallCard.onActivated ~= nil then v2 else nil,
		tag = "row align-y-center gap-small auto-y padding-x-medium padding-y-small bg-shift-400",
		testId = props.testId,
	}, {
		Icon = React.createElement(Icon, {
			LayoutOrder = 1,
			name = mappedCallCard.icon,
			size = IconSize.Large,
			style = tokens.Color.Content.Muted,
		}),
		Content = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "col fill auto-y" },
			{
				Title = React.createElement(Text, {
					LayoutOrder = 1,
					Text = mappedCallCard.title,
					tag = "size-full-0 auto-y text-title-medium text-no-wrap text-align-x-left text-truncate-end content-emphasis",
				}),
				Status = if mappedCallCard.description ~= nil
					then React.createElement(
						View,
						{ LayoutOrder = 2, tag = "row align-y-center gap-xsmall size-full-0 auto-y" },
						{
							Description = React.createElement(Text, {
								LayoutOrder = 1,
								Text = mappedCallCard.description,
								tag = "shrink auto-xy text-body-medium text-no-wrap text-align-x-left text-truncate-end content-default",
							}),
							Ringing = if mappedCallCard.isRinging
								then React.createElement(RingingIndicator, { LayoutOrder = 2 })
								else nil,
						}
					)
					else nil,
			}
		),

		Dialog = if state
			then React.createElement(CallDetailsDialog, {
				participantIds = props.otherParticipantIds,
				isIncoming = mappedCallCard.isRinging,
				onAccept = onAccept,
				onDecline = onDecline,
				onCall = onCall,
				onClose = onClose,
			})
			else nil,
	})
end

return CallCard