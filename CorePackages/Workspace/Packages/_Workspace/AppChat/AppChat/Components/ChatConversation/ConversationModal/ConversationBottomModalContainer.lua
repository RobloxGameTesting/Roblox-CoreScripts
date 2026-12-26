local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Foundation = require(parent.Foundation)

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local types = require(AppChat.types)

local AppChatNetworking = require(parent.AppChatNetworking)
local ConversationBottomModal = AppChatNetworking.Constants.ConversationBottomModal
local ModalConfiguration = require(AppChat.Models.ModalConfiguration)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local getDeepValue2 = require(AppChat.Utils.getDeepValue2)
local SocialExperiments = require(parent.SocialExperiments)
local FFlagTestDeviceForFAEUpsell = SocialExperiments.FFlagTestDeviceForFAEUpsell
local FFlagAppChatUseSignalsForModals = require(AppChat.Flags.FFlagAppChatUseSignalsForModals)
local GetModalsStore = if FFlagAppChatUseSignalsForModals then require(AppChat.Stores.GetModalsStore) else nil

local useConversationModal =
	if FFlagAppChatUseSignalsForModals then require(AppChat.Hooks.useConversationModal) else nil

local deviceMeetsRequirementsForFAE = SocialExperiments.deviceMeetsRequirementsForFAE

local ConversationModal = require(script.Parent.ConversationModal)
local AppChatFAEBanner = require(AppChat.Components.FaeBanner.AppChatFAEBanner)

local v = {
	shouldShowLegacyBottomModal = false,
	onHeightChanged = function(_) end,
}

local function ConversationBottomModalContainer(p)
	local union = Cryo.Dictionary.union(v, p)

	local modalConfiguration = if FFlagAppChatUseSignalsForModals
		then useConversationModal(
			GetModalsStore(false).getConversationBottomModals,
			union.conversationId
		) or ModalConfiguration.defaultConversationBottomModal
		else useSelector(function(p)
			return getDeepValue2(p, `ChatAppReducer.Modals.conversationBottomModals.{union.conversationId}`)
				or ModalConfiguration.default
		end)

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		union.onHeightChanged(guiObject.AbsoluteSize.Y)
	end, { union.onHeightChanged })

	local conversationBottomModal

	if
		not union.shouldShowChatInputBar
		and modalConfiguration
		and modalConfiguration.modal_variant ~= nil
		and modalConfiguration.modal_variant ~= ConversationBottomModal.None
	then
		conversationBottomModal = React.createElement(AppChatFAEBanner, {
			modalConfiguration = modalConfiguration,
			conversationId = union.conversationId,
		})
	end

	if FFlagTestDeviceForFAEUpsell and not deviceMeetsRequirementsForFAE() then
		return nil
	end

	if not conversationBottomModal and union.shouldShowLegacyBottomModal then
		conversationBottomModal = React.createElement(ConversationModal, {
			bodyText = union.legacyBottomModalText,
		})
	end
	return React.createElement(Foundation.View, {
		LayoutOrder = union.layoutOrder,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		tag = "auto-y size-full-0",
	}, { ConversationBottomModal = conversationBottomModal })
end

return React.memo(ConversationBottomModalContainer)