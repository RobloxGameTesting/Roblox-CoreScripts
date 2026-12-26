local InExperienceOffers = script:FindFirstAncestor("InExperienceOffers")

local OffersDebugLogger = require(InExperienceOffers.Internal.OffersDebugLogger)
local FeatureKey = require(InExperienceOffers.Enums.FeatureKey)
local OfferStatus = require(InExperienceOffers.Enums.OfferStatus)
local Types = require(InExperienceOffers.Types)

local function getSecondsUntilNextExpiration(seconds)
	local unixTimestampMillis = DateTime.now().UnixTimestampMillis
	local maxValue

	local second = seconds[FeatureKey.RobloxShop]
	if second == nil then
		return nil
	end
	for _, v in second do
		if v.offerStatus ~= OfferStatus.Available then
			continue
		end

		local expirationTimeInUTC = v.expirationTimeInUTC
		local dateTime = if expirationTimeInUTC ~= nil then DateTime.fromIsoDate(expirationTimeInUTC) else nil
		OffersDebugLogger.logLazy(function()
			return string.format(
				"getSecondsUntilNextExpiration parse offerId=%s expirationTimeInUTC=%s parsedUnixMillis=%s",
				tostring(v.offerId),
				tostring(expirationTimeInUTC),
				if dateTime ~= nil then tostring(dateTime.UnixTimestampMillis) else "nil"
			)
		end)
		if dateTime == nil then
			continue
		end

		local v2 = (dateTime.UnixTimestampMillis - unixTimestampMillis) / 1000
		if v2 > 0 and (maxValue == nil or v2 > maxValue) then
			maxValue = v2
		end
	end

	OffersDebugLogger.logLazy(function()
		return string.format("getSecondsUntilNextExpiration return %s", tostring(maxValue))
	end)
	return maxValue
end

return getSecondsUntilNextExpiration