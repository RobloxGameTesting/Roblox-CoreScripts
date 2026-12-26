local LocalizationService = game:GetService("LocalizationService")

local IdentityVerification = script:FindFirstAncestor("IdentityVerification")
local parent = IdentityVerification.Parent

local Localization = require(parent.RobloxAppLocales).Localization
local UniversalFeatureRestrictions = require(parent.UniversalFeatureRestrictions)

local function buildAgeVerificationFeatureRestrictionOverrides()
	local localization = Localization.new(LocalizationService.RobloxLocaleId)

	return {
		titleOverride = localization:Format("Feature.UniversalFeatureRestrictions.AbuseVector.AgeVerification.DialogTitle.Suspended"),
		bodyOverride = localization:Format("Feature.UniversalFeatureRestrictions.AbuseVector.AgeVerification.DialogBody.Suspended"),
	}
end

return buildAgeVerificationFeatureRestrictionOverrides