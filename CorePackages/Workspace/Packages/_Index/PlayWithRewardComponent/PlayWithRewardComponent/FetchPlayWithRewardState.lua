local HttpService = game:GetService("HttpService")

local PlayWithRewardComponent = script:FindFirstAncestor("PlayWithRewardComponent")
local PlayWithRewardTelemetry = require(PlayWithRewardComponent.PlayWithRewardTelemetry)

local parent = PlayWithRewardComponent.Parent
local Promise = require(parent.Promise)
local Logger = require(parent.Loggers).Logger
local mutedError = require(parent.Loggers).mutedError
local t = require(parent.t)

local PlayWithRewardState = require(parent.PlayWithRewardState)
local PlayWithRewardAdData = PlayWithRewardState.PlayWithRewardAdData
local SetPlayWithRewardState = PlayWithRewardState.SetPlayWithRewardState

local interface = t.interface({
	AdAvailabilityResult = t.userdata,
	ProductId = t.optional(t.string),
	ProductName = t.optional(t.string),
	ProductImageAssetId = t.optional(t.string),
	ExperimentVariantData = t.optional(t.string),
})

local interface2 = t.interface({ IsEligible = t.boolean })

local function getDurationSinceStartFetchMs(now: number): number -- 3 equivalent calls inferred from this helper
	return (os.clock() - now) * 1000
end

local function fetchAd(object, p, _) -- 1 equivalent call inferred from this helper
	local adAvailabilityNow = object:GetAdAvailabilityNowForUniverseAsync(
		Enum.AdFormat.RewardedVideo,
		tonumber(p),
		true
	)

	if adAvailabilityNow then
		return adAvailabilityNow
	end
	return nil
end

local function fetchPlayWithRewardStateAsync(object, value: string, _: number, guid: string)
	if not object then
		Logger:warning(`AdService is not available. Cannot fetch Play with Reward data for universe ID {value}.`)
		return nil
	end

	local now = os.clock()
	PlayWithRewardTelemetry.logPlayWithRewardAdRequested(guid, value)
	local ad = fetchAd(object, value) -- inferred equivalent call
	if ad == nil then
		Logger:warning(`Could not fetch Play with Reward ad for universe ID {value}.`)
		PlayWithRewardTelemetry.logPlayWithRewardAdReceived(
			guid,
			value,
			false,
			nil,
			getDurationSinceStartFetchMs(now), -- inferred equivalent call
			nil
		)
		return nil
	end

	local success, result = interface(ad)
	if not success then
		mutedError(`PlayWithRewardAdData invalid: {tostring(result)}`)
		PlayWithRewardTelemetry.logPlayWithRewardAdReceived(
			guid,
			value,
			false,
			nil,
			getDurationSinceStartFetchMs(now), -- inferred equivalent call
			nil
		)
		return nil
	end

	local adAvailabilityResult = ad.AdAvailabilityResult
	local productId = ad.ProductId
	local productName = ad.ProductName
	local productImageAssetId = ad.ProductImageAssetId
	local experimentVariantData = ad.ExperimentVariantData

	PlayWithRewardTelemetry.logPlayWithRewardAdReceived(
		guid,
		value,
		true,
		tostring(adAvailabilityResult),
		getDurationSinceStartFetchMs(now), -- inferred equivalent call
		productId
	)

	return PlayWithRewardAdData.new(
		adAvailabilityResult,
		productId,
		productName,
		productImageAssetId,
		experimentVariantData
	)
end

local function shouldShowShimmer(object, p: string): boolean
	if not object then
		Logger:warning(
			`AdService is not available. Cannot determine whether to show shimmer for universe ID {p}.`
		)
		return false
	end
	local success, result = pcall(function()
		return object:GetUniversalAppAdsEligibility()
	end)
	if not success or not result then
		return false
	end
	local result2 = interface2(result)
	if result2 and result.IsEligible then
		return true
	end
	return false
end

local function FetchPlayWithRewardState(object, p: string, p2: number)
	return function(object2)
		local guid = HttpService:GenerateGUID(false)
		if shouldShowShimmer(object, p) then
			PlayWithRewardTelemetry.logPlayWithRewardShimmerShown(guid, p)
			object2:dispatch(SetPlayWithRewardState(guid, p, true, nil))
		end

		return Promise.new(function(resolve, reject)
			local success, result = pcall(function()
				return fetchPlayWithRewardStateAsync(object, p, p2, guid)
			end)
			if success and result then
				object2:dispatch(SetPlayWithRewardState(guid, p, false, result))
				resolve()
			else
				object2:dispatch(SetPlayWithRewardState(guid, p, false, nil))
				reject(result)
			end
		end):catch(function(err)
			Logger:warning(
				`Promise for fetching Play With Reward data rejected for universe ID {p}: {tostring(err)}`
			)
		end)
	end
end

return FetchPlayWithRewardState