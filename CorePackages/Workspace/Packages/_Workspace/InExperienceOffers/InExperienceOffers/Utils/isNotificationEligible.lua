local InExperienceOffers = script:FindFirstAncestor("InExperienceOffers")

local Types = require(InExperienceOffers.Types)

local isOfferExpired = require(InExperienceOffers.Utils.isOfferExpired)

local defineFastInt = game:DefineFastInt("InExperienceOffersNotificationMaxExposureCount", 3)

local defineFastInt2 = game:DefineFastInt("InExperienceOffersNotificationCooldownSeconds", 86400)

local function isNotificationEligible(p, byOfferId): boolean
	if p.offerStatus ~= "AVAILABLE" then
		return false
	end

	if isOfferExpired(p) then
		return false
	end

	local entry = byOfferId[p.offerId]
	if entry == nil then
		return true
	end
	if entry.exposureCount >= defineFastInt then
		return false
	end

	local dateTime = DateTime.fromIsoDate(entry.lastExposureUTCTime)
	if dateTime == nil then
		return false
	end
	return DateTime.now().UnixTimestamp - dateTime.UnixTimestamp >= defineFastInt2
end

return isNotificationEligible