local GiftEligibility = {
	Unknown = "Unknown",
	Eligible = "Eligible",
	IneligibleGiftingSystemDisabled = "IneligibleGiftingSystemDisabled",
	IneligibleLegalOrRegulatoryRestrictions = "IneligibleLegalOrRegulatoryRestrictions",
	IneligiblePermanentlyBanned = "IneligiblePermanentlyBanned",
	IneligibleTemporarilySuspended = "IneligibleTemporarilySuspended",
}

local set = {}
for _, key in pairs(GiftEligibility) do
	set[key] = true
end

function GiftEligibility.fromValue(key: string?): string?
	if key == nil or not set[key] then
		return nil
	end

	return key
end

return GiftEligibility