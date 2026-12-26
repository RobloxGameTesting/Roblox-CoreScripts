local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent

local AmpApiProvider = require(parent.AmpUpsell).AmpApiProvider
local accessResponseEnum = require(parent.AmpUpsell).AmpEnums.AccessResponseEnum
local ProfileFrameAmpConstants = require(AvatarExperienceProfilePictureEditor.Common.ProfileFrameAmpConstants)

local function getProfileFrameAmpAccess()
	local upsellFeatureAccess = AmpApiProvider.upsellFeatureAccess(
		ProfileFrameAmpConstants.FEATURE_NAME,
		{},
		ProfileFrameAmpConstants.NAME_SPACE
	)
	local access = upsellFeatureAccess.access

	if access == accessResponseEnum.Error then
		return {
			access = { granted = false, canUpsell = false },
			hasError = true,
		}
	elseif access == accessResponseEnum.Pending then
		return {
			access = { granted = false, canUpsell = false },
			hasError = false,
		}
	end

	return {
		access = {
			granted = access == accessResponseEnum.Granted,
			canUpsell = access == accessResponseEnum.Actionable,
		},
		hasError = false,
	}
end

return getProfileFrameAmpAccess