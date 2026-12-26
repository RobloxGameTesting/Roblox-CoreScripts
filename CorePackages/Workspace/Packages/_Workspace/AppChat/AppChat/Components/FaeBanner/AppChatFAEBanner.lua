local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useIsInExperience = require(AppChat.Hooks.useIsInExperience)
local createBannerConfigFromModalConfiguration = require(AppChat.Utils.createBannerConfigFromModalConfiguration)
local fetchChatMetadata = require(AppChat.Conversations.Thunks.fetchChatMetadata)

local React = require(parent.React)
local types = require(AppChat.types)
local result = require(AppChat.Logger):new(script.Name)
local useCallback = React.useCallback

local SocialUpsell = require(parent.SocialUpsell)
local Foundation = require(parent.Foundation)

local UpsellBanner = SocialUpsell.UpsellBanner

local startFacialAgeEstimation = SocialUpsell.Thunks.startFacialAgeEstimation
local useSocialUpsellOverlayController = SocialUpsell.Hooks.useSocialUpsellOverlayController

local UpsellComponent = SocialUpsell.Analytics.Enum.UpsellComponent
local UpsellEntrySurfaceType = SocialUpsell.Analytics.Enum.UpsellEntrySurfaceType
local ChatLandingModalVariant = AppChatNetworking.Constants.ChatLandingModalVariant
local ConversationBottomModal = AppChatNetworking.Constants.ConversationBottomModal

local dict = {
	[ChatLandingModalVariant.ChatLandingAgeVerifiedCommsTimedModal] = UpsellEntrySurfaceType.PartyTab,
	[ChatLandingModalVariant.ChatLandingAgeVerifiedCommsUpsellModal] = UpsellEntrySurfaceType.PartyTab,
	[ConversationBottomModal.ConversationBottomAgeVerificationRequiredModal] = UpsellEntrySurfaceType.PartyChatConversationUA,
	[ConversationBottomModal.NudgeToBottomChatUpsell] = UpsellEntrySurfaceType.PartyChatConversationUA,
}

local inExperiences = {
	[ChatLandingModalVariant.ChatLandingAgeVerifiedCommsTimedModal] = UpsellEntrySurfaceType.PartyTabInExperience,
	[ChatLandingModalVariant.ChatLandingAgeVerifiedCommsUpsellModal] = UpsellEntrySurfaceType.PartyTabInExperience,
	[ConversationBottomModal.ConversationBottomAgeVerificationRequiredModal] = UpsellEntrySurfaceType.PartyChatConversationInExperience,
	[ConversationBottomModal.NudgeToBottomChatUpsell] = UpsellEntrySurfaceType.PartyChatConversationInExperience,
}

local dict2 = {
	[ChatLandingModalVariant.ChatLandingAgeVerifiedCommsTimedModal] = true,
	[ChatLandingModalVariant.ChatLandingAgeVerifiedCommsUpsellModal] = true,
	[ConversationBottomModal.ConversationBottomAgeVerificationRequiredModal] = false,
	[ConversationBottomModal.NudgeToBottomChatUpsell] = false,
}

local tags = {
	[ChatLandingModalVariant.ChatLandingAgeVerifiedCommsTimedModal] = "padding-x-medium padding-top-xxsmall padding-bottom-large align-x-center auto-y size-full-0",
	[ChatLandingModalVariant.ChatLandingAgeVerifiedCommsUpsellModal] = "padding-x-medium padding-top-xxsmall padding-bottom-large align-x-center auto-y size-full-0",
	[ConversationBottomModal.ConversationBottomAgeVerificationRequiredModal] = "padding-large align-x-center auto-y size-full-0 stroke-standard stroke-default bg-shift-100",
	[ConversationBottomModal.NudgeToBottomChatUpsell] = "padding-large align-x-center auto-y size-full-0 stroke-standard stroke-default bg-shift-100",
}

local function AppChatFAEBanner(props)
	local dispatch = useDispatch()
	local isInExperience = useIsInExperience()
	local callback = useCallback(function()
		dispatch(fetchChatMetadata())
	end, { dispatch, fetchChatMetadata })

	local modalConfiguration = props.modalConfiguration

	local upsellEntrySurface = if isInExperience
		then inExperiences[modalConfiguration.modal_variant]
		else dict[modalConfiguration.modal_variant]

	local socialUpsellOverlayController = useSocialUpsellOverlayController(isInExperience)
	local onPrimaryAction = React.useCallback(function(_: string)
		dispatch(
			startFacialAgeEstimation(
				SocialUpsell.Enums.SocialUpsellType.FacialAgeEstimation .. upsellEntrySurface,
				callback,
				nil,
				upsellEntrySurface,
				isInExperience
			)
		)
	end, { dispatch, upsellEntrySurface, isInExperience })
	local onSecondaryAction = React.useCallback(function(impressionId: string)
		socialUpsellOverlayController.openSocialOverlay(SocialUpsell.Enums.SocialUpsellType.FacialAgeEstimation, {
			upsellEntrySurface = upsellEntrySurface,
			upsellEntryComponent = UpsellComponent.Banner,
			impressionId = impressionId,
		})
	end, { socialUpsellOverlayController.openSocialOverlay, upsellEntrySurface })

	local bannerConfigFromModalConfiguration = createBannerConfigFromModalConfiguration(modalConfiguration)

	local callback2 = React.useCallback(function(_: string)
		if not bannerConfigFromModalConfiguration.isDismissable then
			result:warning("attempt to call AppChatFAEBanner onDismiss not provided and banner is not dismissable")
		end
	end, {})
	local onDismiss = props.onDismiss or callback2

	local isContained = dict2[modalConfiguration.modal_variant]
	local tag = tags[modalConfiguration.modal_variant]

	return React.createElement(Foundation.View, { tag = tag }, {
		UpsellBanner = React.createElement(UpsellBanner, {
			config = bannerConfigFromModalConfiguration,
			isContained = isContained,
			onPrimaryAction = onPrimaryAction,
			onSecondaryAction = onSecondaryAction,
			onDismiss = onDismiss,
			upsellEntrySurface = upsellEntrySurface,
			upsellEntryComponent = UpsellComponent.Banner,
			conversationId = props.conversationId,
		}),
	})
end

return React.memo(AppChatFAEBanner)