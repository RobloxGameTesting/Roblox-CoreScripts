local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local types = require(AppChat.types)

local AppChatNetworking = require(parent.AppChatNetworking)
local React = require(parent.React)
local TrustedContacts = require(parent.TrustedContacts)
local AppTabBarRodux = require(parent.AppTabBarRodux)
local ConversationOverlay = AppChatNetworking.Constants.ConversationOverlay
local useIsAppChatVerticallyConstrained = require(AppChat.App.Hooks.useIsAppChatVerticallyConstrained)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch

local refreshConversationUnfilteredThreadsDetails = require(AppChat.Conversations.Thunks.refreshConversationUnfilteredThreadsDetails)
local Promise = require(parent.Promise)
local useIsInExperience = require(AppChat.Hooks.useIsInExperience)

local SetTabBarVisibleFromChat = AppTabBarRodux.Thunks.SetTabBarVisibleFromChat

local ConversationOverlayTelemetry = require(AppChat.Components.ChatConversation.PartialModal.ConversationOverlayTelemetry)
local ModalTelemetry = require(AppChat.Components.ModalTelemetry)
local useTelemetry = require(AppChat.Telemetry.useTelemetry)
local AppTelemetryLayer = require(AppChat.Telemetry.Layers.AppTelemetryLayer)

local TrustedFriendsModalEntry = TrustedContacts.TrustedFriendsModalEntry

local FIntUnfilteredThreadsPvDelayMs = require(AppChat.Flags.FIntUnfilteredThreadsPvDelayMs)

local function TrustedFriendsUpsellContainer(props)
	local isVerticallyConstrained = useIsAppChatVerticallyConstrained()
	local dispatch = useDispatch()
	local isInExperience = useIsInExperience()
	local analyticsModalVariant = props.analyticsModalVariant
	local conversationId = props.conversationId

	local telemetry = useTelemetry(AppTelemetryLayer.Context)
	React.useEffect(function()
		if analyticsModalVariant == nil then
			return
		end
		telemetry.emit(ConversationOverlayTelemetry.Events.ModalRendered, {
			modalVariant = analyticsModalVariant,
		})
	end, { analyticsModalVariant })

	React.useEffect(function()
		dispatch(SetTabBarVisibleFromChat(false))
		return function()
			dispatch(SetTabBarVisibleFromChat(true))
		end
	end, { dispatch })

	local callback = React.useCallback(function()
		props.dismissModal()
		if conversationId ~= nil then
			Promise.delay(FIntUnfilteredThreadsPvDelayMs / 1000):andThen(function()
				dispatch(refreshConversationUnfilteredThreadsDetails(conversationId, isInExperience))
			end)
		end
	end, { conversationId, dispatch, props.dismissModal, isInExperience })
	local onClosed = React.useCallback(function()
		if analyticsModalVariant ~= nil then
			telemetry.emit(ConversationOverlayTelemetry.Events.ModalAction, {
				modalVariant = analyticsModalVariant,
				action = ModalTelemetry.Enums.ModalActions.Dismiss,
			})
		end
		callback()
	end, { callback, telemetry, analyticsModalVariant })
	local onAcknowledged = React.useCallback(function()
		if analyticsModalVariant ~= nil then
			telemetry.emit(ConversationOverlayTelemetry.Events.ModalAction, {
				modalVariant = analyticsModalVariant,
				action = ModalTelemetry.Enums.ModalActions.PrimaryCta,
			})
		end
		if props.onAcknowledged ~= nil then
			props.onAcknowledged()
		end
	end, { telemetry, analyticsModalVariant, props.onAcknowledged })

	return React.createElement(TrustedFriendsModalEntry, {
		userId = props.userId,
		source = props.source,
		isVerticallyConstrained = isVerticallyConstrained,
		modalVariantOverride = props.modalVariantOverride,
		onRequestSent = props.onRequestSent,
		onRequestAccepted = props.onRequestAccepted,
		onAcknowledged = onAcknowledged,
		onClosed = onClosed,
	})
end

return TrustedFriendsUpsellContainer