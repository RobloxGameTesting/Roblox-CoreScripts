local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local result = require(AppChat.Logger):new(script.Name)

local Foundation = require(parent.Foundation)
local types = require(AppChat.types)
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local AppChatNetworking = require(parent.AppChatNetworking)
local ConversationTopModal = AppChatNetworking.Constants.ConversationTopModal
local ModalConfiguration = require(AppChat.Models.ModalConfiguration)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local getDeepValue2 = require(AppChat.Utils.getDeepValue2)
local useRecordModalSeenWithDelay = require(AppChat.Hooks.useRecordModalSeenWithDelay)
local ModalSequence = AppChatNetworking.Constants.ModalSequence

local useRecordModalSequenceResponseForConversation = require(AppChat.Hooks.useRecordModalSequenceResponseForConversation)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local DismissedChatModal = require(AppChat.Conversations.Actions.DismissedChatModal)
local useIsGuiInChatVisible = require(AppChat.Hooks.useIsGuiInChatVisible)

local ConversationBannerContainer = require(script.Parent.ConversationBanner.ConversationBannerContainer)

local SduiConstants = require(AppChat.Sdui.SduiConstants)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiFeatureEntryPoint = SduiSharedUtilities.SduiFeatureEntryPoint
local useComponentConfig = SduiSharedUtilities.useComponentConfig

local FIntAppChatModalSeenImpressionDelayMs = require(AppChat.Flags.FIntAppChatModalSeenImpressionDelayMs)
local FFlagAppChatUseSignalsForModals = require(AppChat.Flags.FFlagAppChatUseSignalsForModals)
local GetModalsStore = if FFlagAppChatUseSignalsForModals then require(AppChat.Stores.GetModalsStore) else nil

local useConversationModal =
	if FFlagAppChatUseSignalsForModals then require(AppChat.Hooks.useConversationModal) else nil

local functions = {
	setModalHeight = function(_) end,
}

local ConversationBannerContainers = {
	[ConversationTopModal.AddTrustedConnection] = ConversationBannerContainer,
	[ConversationTopModal.TrustedConnectionRequest] = ConversationBannerContainer,
}

local function ConversationTopModalContainer(p)
	local union = Cryo.Dictionary.union(functions, p)

	local v = if FFlagAppChatUseSignalsForModals
		then useConversationModal(GetModalsStore(false).getConversationTopModals, union.conversationId) or ModalConfiguration.defaultConversationTopModal
		else useSelector(function(p)
			return getDeepValue2(p, `ChatAppReducer.Modals.conversationTopModals.{union.conversationId}`)
				or ModalConfiguration.default
		end)

	local modal_layout = v.modal_layout
	local conversationBannerContainer = ConversationBannerContainers[v.modal_variant]
	local dispatch = useDispatch()
	local recordModalSequenceResponseForConversation = useRecordModalSequenceResponseForConversation(union.conversationId)

	local ref = React.useRef(nil)
	local isGuiInChatVisible = useIsGuiInChatVisible(ref, { ref.current, conversationBannerContainer })

	local conversationTopModalConfigKey = SduiConstants.getConversationTopModalConfigKey(union.conversationId)
	local componentConfig = useComponentConfig(
		conversationTopModalConfigKey,
		SduiConstants.ConversationTopModalIdentifier
	)

	local flag = conversationBannerContainer == nil and componentConfig ~= nil

	useRecordModalSeenWithDelay({
		modalSequence = ModalSequence.ConversationTopModal,
		modalVariant = v.modal_variant,
		actionToRecord = modal_layout.seen_record_action,
		delayMs = FIntAppChatModalSeenImpressionDelayMs,
		canRecordAction = isGuiInChatVisible and conversationBannerContainer ~= nil,
		conversationId = union.conversationId,
	})

	local onDismissed = React.useCallback(
		function()
			recordModalSequenceResponseForConversation(
				v.modal_layout.dismissed_record_action,
				ModalSequence.ConversationTopModal,
				nil,
				v.modal_variant
			):catch(function(err)
				result:warning(
					`Error in ConversationOverlayContainer {v.modal_layout.id} -> RecordModalSequenceResponse: {tostring(err)}`
				)
			end)
			dispatch(
				DismissedChatModal(AppChatNetworking.Constants.ModalSequence.ConversationTopModal, union.conversationId)
			)
		end,
		{
			union.conversationId,
			v.modal_layout.dismissed_record_action,
			v.modal_variant,
			recordModalSequenceResponseForConversation,
			dispatch,
		}
	)

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		union.setModalHeight(guiObject.AbsoluteSize.Y)
	end, { union.setModalHeight })

	local conversationTopModal
	if conversationBannerContainer then
		conversationTopModal = React.createElement(conversationBannerContainer, {
			conversationId = union.conversationId,
			modalVariant = v.modal_variant,
			onDismissed = onDismissed,
			bodyText = modal_layout.body and modal_layout.body.text,
			actionText = modal_layout.buttons and modal_layout.buttons[1] and modal_layout.buttons[1].text,
		})
	elseif flag then
		conversationTopModal = React.createElement(SduiFeatureEntryPoint, {
			configKey = conversationTopModalConfigKey,
			identifier = SduiConstants.ConversationTopModalIdentifier,
			appPage = SduiConstants.SurfaceKey,
			shouldDisplayLoading = false,
			shouldDisplayError = false,
		})
	elseif v.modal_variant ~= nil and v.modal_variant ~= ConversationTopModal.None then
		result:warning(`Unsupported ConversationTopModal variant: {v.modal_variant}`)
	end

	return React.createElement(Foundation.View, {
		LayoutOrder = union.layoutOrder,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		ref = if flag then nil else ref,
		tag = "gui-objects-default auto-y size-full-0",
	}, { conversationTopModal = conversationTopModal })
end

return React.memo(ConversationTopModalContainer)