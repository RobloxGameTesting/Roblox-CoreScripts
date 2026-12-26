local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local types = require(AppChat.types)
local ConversationTopModal = AppChatNetworking.Constants.ConversationTopModal
local ConversationOverlay = AppChatNetworking.Constants.ConversationOverlay
local EnumScreens = require(AppChat.EnumScreens)
local useNavigation = require(parent.Navigation).useNavigation
local useTelemetry = require(AppChat.Telemetry.useTelemetry)
local ChatConversationTelemetryLayer = require(AppChat.Telemetry.Layers.ChatConversationTelemetryLayer)
local ConversationTopModalTelemetry = require(script.Parent.Parent.ConversationTopModalTelemetry)
local ModalTelemetry = require(AppChat.Components.ModalTelemetry)
local useGetConversationFromId = require(AppChat.Hooks.useGetConversationFromId)
local useGetOneToOneFriendIdFromConversationId = require(AppChat.Hooks.useGetOneToOneFriendIdFromConversationId)
local ConversationChannels = require(AppChat.Models.ConversationChannels)

local ConversationBanner = require(script.Parent.ConversationBanner)

local byModalVariant = {
	[ConversationTopModal.AddTrustedConnection] = {
		onActivatedOverlayVariant = ConversationOverlay.AddTrustedConnectionU18,
	},
	[ConversationTopModal.TrustedConnectionRequest] = {
		onActivatedOverlayVariant = ConversationOverlay.TrustedConnectionRequestU18,
	},
}

local v = {
	actionText = "PLACEHOLDER Action",
	bodyText = "PLACEHOLDER Body",
	onDismissed = function() end,
}

local function ConversationBannerContainer(p)
	local union = Cryo.Dictionary.union(v, p)
	local navigation = useNavigation()
	local entry = byModalVariant[union.modalVariant]
	local modalContext
	local telemetry = useTelemetry(ChatConversationTelemetryLayer.Context)
	local getConversationFromId = useGetConversationFromId(union.conversationId)
	if getConversationFromId and getConversationFromId.participants then
		modalContext = table.concat(getConversationFromId.participants, ",")
	end
	local userId = useGetOneToOneFriendIdFromConversationId(union.conversationId)
	React.useEffect(function()
		telemetry.emit(ConversationTopModalTelemetry.Events.ModalRendered, {
			modalVariant = union.modalVariant,
			modalContext = modalContext,
		})
	end, { union.modalVariant })

	local onDismissed = React.useCallback(function()
		union.onDismissed()
		telemetry.emit(ConversationTopModalTelemetry.Events.ModalAction, {
			modalVariant = union.modalVariant,
			action = ModalTelemetry.Enums.ModalActions.Dismiss,
			modalContext = modalContext,
		})
	end, { union.onDismissed })

	local onActivated = React.useCallback(function()
		if entry then
			navigation.navigate(EnumScreens.TrustedConnectionsUpsell, {
				userId = userId,
				modalVariant = entry.onActivatedOverlayVariant,
				conversationId = union.conversationId,
				isOverlay = true,
			})
		end
		telemetry.emit(ConversationTopModalTelemetry.Events.ModalAction, {
			modalVariant = union.modalVariant,
			action = ModalTelemetry.Enums.ModalActions.PrimaryCta,
			modalContext = modalContext,
		})
	end, { navigation, entry, userId })

	if entry then
		return React.createElement(ConversationBanner, {
			actionText = union.actionText,
			bodyText = union.bodyText,
			onDismissed = onDismissed,
			onActivated = onActivated,
			layoutOrder = union.layoutOrder,
		})
	end

	return nil
end

return React.memo(ConversationBannerContainer)