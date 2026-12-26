local SocialUpsell = script:FindFirstAncestor("SocialUpsell")
local parent = SocialUpsell.Parent

local Foundation = require(parent.Foundation)

local Types = require(SocialUpsell.Types)
local SocialUpsellType = require(SocialUpsell.Enum.SocialUpsellType)

local isCompactUpsellBanner = require(script.Parent.isCompactUpsellBanner)

local ShieldCheck = Foundation.Enums.IconName.ShieldCheck
local SpeechBubbleAlignCenter = Foundation.Enums.IconName.SpeechBubbleAlignCenter

local function getBannerIcon(data) -- 1 equivalent call inferred from this helper
	if data.image then
		return nil
	end
	if data.icon then
		return data.icon
	end
	if data.type == SocialUpsellType.FacialAgeEstimation then
		return if isCompactUpsellBanner(data) then ShieldCheck else SpeechBubbleAlignCenter
	end
	if data.type == SocialUpsellType.ConversationFacialAgeEstimation then
		return nil
	end
	return nil
end

return function(data)
	data.icon = getBannerIcon(data) -- inferred equivalent call
	return data
end