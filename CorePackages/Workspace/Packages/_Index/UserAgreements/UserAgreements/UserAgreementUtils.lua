local parent = script.Parent
local parent2 = parent.Parent
local Logging = require(parent2.AppCommonLib).Logging

local agreementTypes = {
	TermsOfService = true,
	PrivacyPolicy = true,
	RiderTerms = true,
	ChildrenPrivacyPolicy = true,
	LuobuThirdPartyDataUse = true,
	TransferPersonalInformationPolicy = true,
	OptionalPersonalInformationPolicy = true,
	ThirdPartyPersonalInformationPolicy = true,
	PersonalInformationPolicy = true,
	StudioTermsForVNGSKU = true,
}

setmetatable(agreementTypes, {
	__index = function(self, key): boolean
		Logging.warn(string.format("Unknown User Agreement Type: %s", tostring(key)))
		return false
	end,
})

local UserAgreementUtils = {}
UserAgreementUtils.agreementTypes = agreementTypes

function UserAgreementUtils.CheckAgreementTypeExists(key)
	return agreementTypes[key]
end

return UserAgreementUtils