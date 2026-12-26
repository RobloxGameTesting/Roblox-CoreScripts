local SocialUpsell = script:FindFirstAncestor("SocialUpsell")
local parent = SocialUpsell.Parent

local SocialCommon = require(parent.SocialCommon)

local getDeepValue = SocialCommon.Utils.getDeepValue
local createCommonSocialUpsellBannerConfig = require(script.Parent.createCommonSocialUpsellBannerConfig)

local Types = require(SocialUpsell.Types)
local Constants = require(SocialUpsell.Constants)
local SocialUpsellType = require(SocialUpsell.Enum.SocialUpsellType)
local SharedFlags = require(parent.SharedFlags)
local FFlagAgeBasedUXHomepageVerificationBannerLockIcon = SharedFlags.FFlagAgeBasedUXHomepageVerificationBannerLockIcon

local FFlagAgeBasedUXHomepageVerificationBannerGreyButton = SharedFlags.FFlagAgeBasedUXHomepageVerificationBannerGreyButton

local dict = {}
dict.OpenFaeUpsell = Constants.UPSELL_BUTTON_ACTION.Primary
dict.OpenFaeViewDetails = Constants.UPSELL_BUTTON_ACTION.Secondary
dict.Dismiss = Constants.UPSELL_BUTTON_ACTION.Dismiss

local unknowns = { Fae = SocialUpsellType.FacialAgeEstimation }

local function getButtonAction(button) -- 1 equivalent call inferred from this helper
	if button.action and button.action.type then
		return dict[button.action.type]
	end
	return nil
end

return function(p, p2)
	local unknown = unknowns[p.upsellCardType] or SocialUpsellType.Unknown
	local upsellCardV2Config = p.upsellCardV2Config

	local labelItems = {}
	local buttons = {}

	if upsellCardV2Config.label_items then
		for _, label_item in upsellCardV2Config.label_items do
			if label_item.type == "Countdown" and label_item.metadata and label_item.metadata.countdown_text then
				table.insert(labelItems, {
					type = Constants.UPSELL_LABEL_ITEM_TYPE_COUNTDOWN,
					text = label_item.metadata.countdown_text,
				})
			end
		end
	end

	if upsellCardV2Config.buttons then
		for _, button in upsellCardV2Config.buttons do
			local buttonAction = getButtonAction(button) -- inferred equivalent call
			if buttonAction then
				table.insert(buttons, {
					text = button.text,
					action = buttonAction,
					variantOverride = if FFlagAgeBasedUXHomepageVerificationBannerGreyButton and p2 and buttonAction == Constants.UPSELL_BUTTON_ACTION.Primary
						then p2.primaryButtonVariantOverride
						else nil,
				})
			end
		end
	end

	return createCommonSocialUpsellBannerConfig({
		type = unknown,
		title = getDeepValue(upsellCardV2Config, "header.text"),
		body = getDeepValue(upsellCardV2Config, "body.text"),
		image = getDeepValue(upsellCardV2Config, "image"),
		isDismissable = getDeepValue(upsellCardV2Config, "dismissable"),
		labelItems = labelItems,
		buttons = buttons,
		icon = if FFlagAgeBasedUXHomepageVerificationBannerLockIcon and p2 then p2.iconOverride else nil,
	})
end