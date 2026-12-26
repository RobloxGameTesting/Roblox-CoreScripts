local HttpRbxApiService = game:GetService("HttpRbxApiService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local TelemetryService = game:GetService("TelemetryService")

local parent = script.Parent.Parent
local Url = require(parent.CoreScriptsCommon).Url

local text = `{Url.APIS_URL}ads-reward-service/v1/validateRewardAndPlacement`
local text2 = `{Url.APIS_URL}ads-reward-service/v1/validateRewardAndPlacementStudio`
local text3 = `{Url.APIS_URL}ads-reward-service/v1/grantAdReward`

local _ = {
	CALLED = "called",
	SUCCESS = "success",
	FAILED = "failed",
}

local v = {
	eventName = "AdsRewardServiceHttpValidateCounter",
	backends = { "RobloxTelemetryCounter" },
	lastUpdated = { 2026, 10, 27 },
	description = "Counter for ValidateReward http calls",
}

local v2 = {
	eventName = "AdsRewardServiceHttpGrantAdCounter",
	backends = { "RobloxTelemetryCounter" },
	lastUpdated = { 2026, 10, 27 },
	description = "Counter for GrantAd http calls",
}

local v3 = {
	eventName = "AdsRewardServiceHttpError",
	backends = { "Points" },
	throttlingPercentage = game:DefineFastInt("AdsRewardServiceHttpErrorThrottleHundredthsPercent", 0),
	lastUpdated = { 2026, 10, 27 },
	description = "This event is sent whenever a ads-reward-service error occurs",
}

local function reportHttpError(endpoint: string, unixTimestampMillis: number, errorMessage: string)
	local latency = DateTime.now().UnixTimestampMillis - unixTimestampMillis
	TelemetryService:LogEvent(v3, {
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddUniverseId,
			Enum.TelemetryStandardizedField.AddPlaceId,
		},
		customFields = {
			endpoint = endpoint,
			latency = latency,
			errorMessage = errorMessage,
		},
	})
end

local function reportHttpStatusCounter(p, status: string)
	TelemetryService:LogCounter(p, {
		customFields = { status = status },
	}, 1)
end

local AdsRewardServiceApi = {}

function AdsRewardServiceApi.validateRewardAndPlacement(productId: number, placementId: number?)
	local text4 = if RunService:IsStudio() then text2 else text
	local unixTimestampMillis = DateTime.now().UnixTimestampMillis

	reportHttpStatusCounter(v, "called")
	local success, result = pcall(function()
		local json = HttpService:JSONEncode({
			universeId = game.GameId,
			productId = productId,
			placementId = placementId,
		})
		return HttpRbxApiService:PostAsyncFullUrl(
			text4,
			json,
			Enum.ThrottlingPriority.Extreme,
			Enum.HttpContentType.ApplicationJson
		)
	end)

	if not success then
		reportHttpStatusCounter(v, "failed")
		reportHttpError(text4, unixTimestampMillis, `Validate Ad Reward failed: {result}`)
		return nil, `Validate Ad Reward failed: {result}`
	end

	local success2, result2 = pcall(function()
		local decoded = HttpService:JSONDecode(result)
		if type(decoded) == "table" and type(decoded.rewardDetails) == "table" then
			return decoded
		end
		error("Failed to parse rewardDetails")
	end)
	if not success2 or type(result2) ~= "table" then
		reportHttpStatusCounter(v, "failed")
		reportHttpError(text4, unixTimestampMillis, `Validate Ad Reward failed to parse response: {result}`)
		return nil, `Validate Ad Reward failed to parse response: {result}`
	end

	reportHttpStatusCounter(v, "success")
	local rewardDetails = result2.rewardDetails
	return {
		isValidReward = result2.isValidReward == true,
		isValidPlacement = result2.isValidPlacement == true,
		defaultPlacementId = result2.defaultPlacement,
		productName = if type(rewardDetails.productName) == "string" then rewardDetails.productName else "",
		imageAssetIdString = rewardDetails.imageAssetIdString,
	}, nil
end

function AdsRewardServiceApi.grantAdReward(
	userId: number,
	productId: number,
	encryptedAdTrackingData: string,
	encryptionMetadata: string
): (boolean, string?)
	local unixTimestampMillis = DateTime.now().UnixTimestampMillis
	reportHttpStatusCounter(v2, "called")
	local success, result = pcall(function()
		local json = HttpService:JSONEncode({
			encryptionMetadata = encryptionMetadata,
			encryptedAdTrackingData = encryptedAdTrackingData,
			productId = productId,
			userId = userId,
		})
		return HttpRbxApiService:PostAsyncFullUrl(
			text3,
			json,
			Enum.ThrottlingPriority.Extreme,
			Enum.HttpContentType.ApplicationJson
		)
	end)

	if not success then
		reportHttpStatusCounter(v2, "failed")
		reportHttpError(text3, unixTimestampMillis, `Grant Ad Reward failed: {result}`)
		return false, `Grant Ad Reward failed: {result}`
	end
	reportHttpStatusCounter(v2, "success")
	return true, nil
end

return AdsRewardServiceApi