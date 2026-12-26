local InExperienceOffers = script:FindFirstAncestor("InExperienceOffers")

local OffersDebugLogger = require(InExperienceOffers.Internal.OffersDebugLogger)
local OfferStatus = require(InExperienceOffers.Enums.OfferStatus)
local Types = require(InExperienceOffers.Types)

local function secondsUntilExpiry(item, unixTimestampMillis: number) -- 1 equivalent call inferred from this helper
	if item.offerStatus ~= OfferStatus.Available then
		return nil
	end
	local expirationTimeInUTC = item.expirationTimeInUTC
	local dateTime = if expirationTimeInUTC ~= nil then DateTime.fromIsoDate(expirationTimeInUTC) else nil
	if dateTime == nil then
		return nil
	end
	local v = (dateTime.UnixTimestampMillis - unixTimestampMillis) / 1000
	return if v > 0 then v else nil
end

local function keyEmptiesInSeconds(items, unixTimestampMillis: number)
	local maxSecondsUntilExpiry
	for _, item in items do
		local secondsUntilExpiry2 = secondsUntilExpiry(item, unixTimestampMillis) -- inferred equivalent call
		if
			secondsUntilExpiry2 ~= nil
			and (maxSecondsUntilExpiry == nil or secondsUntilExpiry2 > maxSecondsUntilExpiry)
		then
			maxSecondsUntilExpiry = secondsUntilExpiry2
		end
	end
	return maxSecondsUntilExpiry
end

local function getSecondsUntilAnyKeyEmpties(predicate)
	local unixTimestampMillis = DateTime.now().UnixTimestampMillis
	local minMaxValue
	for _, item in predicate do
		local maxValue = keyEmptiesInSeconds(item, unixTimestampMillis)
		if maxValue ~= nil and (minMaxValue == nil or maxValue < minMaxValue) then
			minMaxValue = maxValue
		end
	end

	OffersDebugLogger.logLazy(function()
		return string.format("getSecondsUntilAnyKeyEmpties return %s", tostring(minMaxValue))
	end)
	return minMaxValue
end

return getSecondsUntilAnyKeyEmpties