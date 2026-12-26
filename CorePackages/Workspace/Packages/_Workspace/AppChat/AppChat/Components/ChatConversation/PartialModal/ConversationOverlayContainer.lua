local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local types = require(AppChat.types)

local result = require(AppChat.Logger):new(script.Name)
local AppChatNetworking = require(parent.AppChatNetworking)
local React = require(parent.React)
local ConversationOverlay = AppChatNetworking.Constants.ConversationOverlay
local ModalSequence = AppChatNetworking.Constants.ModalSequence
local getDeepValue2 = require(AppChat.Utils.getDeepValue2)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useShouldShowConversationOverlay = require(AppChat.Hooks.useShouldShowConversationOverlay)
local useRecordModalSeenWithDelay = require(AppChat.Hooks.useRecordModalSeenWithDelay)
local ModalConfiguration = require(AppChat.Models.ModalConfiguration)
local TrustedFriendsUpsellContainer = require(AppChat.Components.TrustedFriendsUpsell.TrustedFriendsUpsellContainer)
local useGetOneToOneFriendIdFromConversationId = require(AppChat.Hooks.useGetOneToOneFriendIdFromConversationId)

local useRecordModalSequenceResponseForConversation = require(AppChat.Hooks.useRecordModalSequenceResponseForConversation)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local DismissedChatModal = require(AppChat.Conversations.Actions.DismissedChatModal)

local FIntAppChatModalSeenImpressionDelayMs = require(AppChat.Flags.FIntAppChatModalSeenImpressionDelayMs)
local FFlagAppChatUseSignalsForModals = require(AppChat.Flags.FFlagAppChatUseSignalsForModals)
local GetModalsStore = if FFlagAppChatUseSignalsForModals then require(AppChat.Stores.GetModalsStore) else nil

local useConversationModal =
	if FFlagAppChatUseSignalsForModals then require(AppChat.Hooks.useConversationModal) else nil

local set = {
	[ConversationOverlay.TrustedConnectionCreated] = true,
	[ConversationOverlay.AddTrustedConnectionU18] = true,
	[ConversationOverlay.TrustedConnectionRequestU18] = true,
}

local function fn(p)
	local v = if FFlagAppChatUseSignalsForModals
		then useConversationModal(GetModalsStore(false).getConversationOverlays, p.conversationId) or ModalConfiguration.defaultConversationOverlay
		else useSelector(function(p2)
			return getDeepValue2(p2, `ChatAppReducer.Modals.conversationOverlays.{p.conversationId}`)
				or ModalConfiguration.default
		end)

	v = React.useMemo(function()
		return v
	end, { p.conversationId })
	local modal_layout = v.modal_layout
	local canRecordAction = useShouldShowConversationOverlay(p.conversationId) and set[v.modal_variant] == true
	local recordModalSequenceResponseForConversation = useRecordModalSequenceResponseForConversation(p.conversationId)
	local dispatch = useDispatch()
	local userId = useGetOneToOneFriendIdFromConversationId(p.conversationId)

	useRecordModalSeenWithDelay({
		modalSequence = ModalSequence.ConversationOverlay,
		modalId = modal_layout.id,
		modalVariant = v.modal_variant,
		actionToRecord = modal_layout.seen_record_action,
		delayMs = FIntAppChatModalSeenImpressionDelayMs,
		canRecordAction = canRecordAction,
		conversationId = p.conversationId,
	})

	React.useEffect(function()
		if not canRecordAction then
			p.dismissModal()
		end
	end, { canRecordAction })

	local dismissModal = React.useCallback(
		function()
			recordModalSequenceResponseForConversation(
				v.modal_layout.dismissed_record_action,
				AppChatNetworking.Constants.ModalSequence.ConversationOverlay,
				v.modal_layout.id,
				v.modal_variant
			):catch(function(err)
				result:warning(
					`Error in ConversationOverlayContainer {v.modal_layout.id} -> RecordModalSequenceResponse: {tostring(err)}`
				)
			end)
			p.dismissModal()
			dispatch(
				DismissedChatModal(AppChatNetworking.Constants.ModalSequence.ConversationOverlay, p.conversationId)
			)
		end,
		{
			p.conversationId,
			v.modal_layout.dismissed_record_action,
			v.modal_layout.id,
			v.modal_variant,
			recordModalSequenceResponseForConversation,
			dispatch,
			p.dismissModal,
		}
	)

	if canRecordAction and userId then
		return React.createElement(TrustedFriendsUpsellContainer, {
			userId = userId,
			conversationId = p.conversationId,
			analyticsModalVariant = v.modal_variant,
			dismissModal = dismissModal,
		})
	end

	return nil
end
return React.memo(fn)