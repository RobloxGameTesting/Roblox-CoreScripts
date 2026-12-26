local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local SocialCommon = require(parent.SocialCommon)
local SocialUpsell = require(parent.SocialUpsell)
local AppChatNetworking = require(parent.AppChatNetworking)
local socialUpsellType = require(parent.SocialUpsell).Enums.SocialUpsellType

local getDeepValue = SocialCommon.Utils.getDeepValue
local createCommonSocialUpsellBannerConfig = SocialUpsell.Utils.createCommonSocialUpsellBannerConfig

local Constants = SocialUpsell.Constants

local ChatLandingModalVariant = AppChatNetworking.Constants.ChatLandingModalVariant
local ConversationBottomModal = AppChatNetworking.Constants.ConversationBottomModal

local unknowns = {
	[ChatLandingModalVariant.ChatLandingAgeVerifiedCommsTimedModal] = socialUpsellType.FacialAgeEstimation,
	[ChatLandingModalVariant.ChatLandingAgeVerifiedCommsUpsellModal] = socialUpsellType.FacialAgeEstimation,
	[ConversationBottomModal.ConversationBottomAgeVerificationRequiredModal] = socialUpsellType.ConversationFacialAgeEstimation,
	[ConversationBottomModal.NudgeToBottomChatUpsell] = socialUpsellType.ConversationFacialAgeEstimation,
}

local dict = {}
dict.open_fae_upsell = Constants.UPSELL_BUTTON_ACTION.Primary
dict.open_fae_view_details = Constants.UPSELL_BUTTON_ACTION.Secondary
dict.dismiss = Constants.UPSELL_BUTTON_ACTION.Dismiss

local function getCountdownLabelItem(p)
	local countdownLabelItem
	local deepValue = getDeepValue(p, "modal_layout.header.additional_content")
	if deepValue then
		local key = Cryo.List.findWhere(deepValue, function(p)
			return p.type == AppChatNetworking.Constants.ModalContentType.Countdown
		end)
		if key and deepValue[key].text then
			countdownLabelItem = {
				type = Constants.UPSELL_LABEL_ITEM_TYPE_COUNTDOWN,
				text = deepValue[key].text,
			}
		end
	end

	return countdownLabelItem
end

local function getButtonAction(p) -- 1 equivalent call inferred from this helper
	if p.action and p.action.type then
		return dict[p.action.type]
	end
	return nil
end

return function(p)
	local unknown = unknowns[p.modal_variant] or socialUpsellType.Unknown
	local labelItems = {}
	local deepValue = getDeepValue(p, "modal_layout.buttons")
	local countdownLabelItem = getCountdownLabelItem(p)

	if countdownLabelItem then
		table.insert(labelItems, countdownLabelItem)
	end

	local buttons = Cryo.List.filterMap(deepValue, function(p)
		local buttonAction = getButtonAction(p) -- inferred equivalent call
		if buttonAction and p.text then
			return {
				text = p.text,
				action = buttonAction,
			}
		end
		return nil
	end)

	return createCommonSocialUpsellBannerConfig({
		type = unknown,
		title = getDeepValue(p, "modal_layout.header.text"),
		body = getDeepValue(p, "modal_layout.body.text"),
		isDismissable = getDeepValue(p, "modal_layout.dismissible"),
		labelItems = labelItems,
		buttons = buttons,
	})
end