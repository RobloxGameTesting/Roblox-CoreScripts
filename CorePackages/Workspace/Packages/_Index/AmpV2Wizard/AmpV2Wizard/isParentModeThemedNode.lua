local set = {
	UserAgreement = true,
	AgreementConsents = true,
	PinEntry = true,
	VerificationMethodSelection = true,
	OdpAgeEstimation = true,
	OdpGovernmentId = true,
	SessionPolling = true,
	Redirect = true,
}

local set2 = {
	NeedToReverify = true,
	ReverificationNotice = true,
}

local function isParentModeThemedNode(key: string, key2: string?): boolean
	if set[key] then
		return true
	end
	if key == "TextScreen" and key2 ~= nil then
		return set2[key2] == true
	end
	return false
end

return isParentModeThemedNode