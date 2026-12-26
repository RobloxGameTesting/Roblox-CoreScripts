local InExperienceOffers = script:FindFirstAncestor("InExperienceOffers")

local OffersDebugLogger = require(InExperienceOffers.Internal.OffersDebugLogger)
local Types = require(InExperienceOffers.Types)

local function isOfferExpired(p): boolean
	local expirationTimeInUTC = p.expirationTimeInUTC
	local dateTime = if expirationTimeInUTC ~= nil then DateTime.fromIsoDate(expirationTimeInUTC) else nil
	OffersDebugLogger.logLazy(function()
		return string.format(
			"isOfferExpired parse offerId=%s expirationTimeInUTC=%s parsedUnixMillis=%s",
			tostring(p.offerId),
			tostring(expirationTimeInUTC),
			if dateTime ~= nil then tostring(dateTime.UnixTimestampMillis) else "nil"
		)
	end)
	if dateTime == nil then
		OffersDebugLogger.log("isOfferExpired return false (unparsed or missing expiry)")
		return false
	end

	local flag = dateTime.UnixTimestampMillis <= DateTime.now().UnixTimestampMillis
	OffersDebugLogger.logLazy(function()
		return string.format("isOfferExpired return %s", tostring(flag))
	end)
	return flag
end

return isOfferExpired