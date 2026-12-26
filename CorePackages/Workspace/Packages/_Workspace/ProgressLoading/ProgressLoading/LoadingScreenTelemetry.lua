local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local TelemetryService = game:GetService("TelemetryService")

local QueueExperimentation = require(parent.SocialExperiments).QueueExperimentation
local isJoinNewServerButtonEnabled = QueueExperimentation.getIsJoinNewServerButtonEnabled()
	or QueueExperimentation.getIsAutoJoinNewServerEnabled()

local FIntLoadingScreenQueuedStateButtonClickThrottleHundredthsPercent = require(parent.SharedFlags).FIntLoadingScreenQueuedStateButtonClickThrottleHundredthsPercent
local RatingDisplayControllerTypes = require(ProgressLoading.RatingDisplay.RatingDisplayControllerTypes)

local standardizedFields = {
	Enum.TelemetryStandardizedField.AddPlaceId,
	Enum.TelemetryStandardizedField.AddUniverseId,
	Enum.TelemetryStandardizedField.AddOsInfo,
}

local function countPlayerLocalizationChoiceNotReady()
	local v = {
		eventName = "PlayerLocalizationChoiceNotReady",
		backends = { "RobloxTelemetryCounter" },
		lastUpdated = { 2026, 2, 24 },
		description = "Counter to track when the auto translate badge doesn't mount before the API response arrived.",
		links = "https://grafana.rbx.com/goto/cfe9j31p1wge8a?orgId=1",
	}
	TelemetryService:LogCounter(v, { standardizedFields = standardizedFields }, 1)
end

local function countPlayerLocalizationChoiceFailed(player)
	local v = {
		eventName = "PlayerLocalizationChoiceFailed",
		backends = { "RobloxTelemetryCounter" },
		lastUpdated = { 2026, 2, 24 },
		description = "Counter to track when the player localization choice API returns an error.",
		links = "https://grafana.rbx.com/goto/cfe9j31p1wge8a?orgId=1",
	}
	TelemetryService:LogCounter(v, {
		standardizedFields = standardizedFields,
		customFields = { responseCode = player.responseCode, errorType = player.errorType },
	}, 1)
end

local function countAutoTranslateZeroUniverseId()
	local v = {
		eventName = "AutoTranslateZeroUniverseId",
		backends = { "RobloxTelemetryCounter" },
		lastUpdated = { 2026, 3, 11 },
		description = "Counter to track when AutoTranslateBadge skips the API request because universeId is 0.",
		links = "https://grafana.rbx.com/goto/cfe9j31p1wge8a?orgId=1",
	}
	TelemetryService:LogCounter(v, { standardizedFields = standardizedFields }, 1)
end

local function countJoiningUniverseIdHintMismatch()
	local v = {
		eventName = "JoiningUniverseIdHintMismatch",
		backends = { "RobloxTelemetryCounter" },
		lastUpdated = { 2026, 11, 19 },
		description = "Counter to track when the launch universe id hint differs from the resolved universe id.",
		links = "https://grafana.rbx.com/goto/cfe9j31p1wge8a?orgId=1",
	}
	TelemetryService:LogCounter(v, { standardizedFields = standardizedFields }, 1)
end

local v = {
	eventName = "loadingScreenQueuedStateButtonClick",
	backends = { "EventIngest" },
	throttlingPercentage = FIntLoadingScreenQueuedStateButtonClickThrottleHundredthsPercent,
	lastUpdated = { 2026, 4, 8 },
	description = "Event fired when the user clicks a queued-state action button on the loading screen.",
	links = "https://docs.google.com/document/d/1vbUe9xu9Hi6P7wpRpBC3jKHLXel03wCB-ezb9eJFCBc/edit?usp=sharing",
}

local function countRatingBadgeIconNotLoaded(outcome: string)
	local v = {
		eventName = "RatingBadgeIconNotLoaded",
		backends = { "RobloxTelemetryCounter" },
		lastUpdated = { 2026, 12, 1 },
		description = "Counter to track when the rating badge is shown without its icon: the fetch failed or timed out, or the rating has no icon.",
		links = "https://grafana.rbx.com/goto/cfe9j31p1wge8a?orgId=1",
	}
	TelemetryService:LogCounter(v, {
		standardizedFields = standardizedFields,
		customFields = { outcome = outcome },
	}, 1)
end

local function getDaysBucket(daysSinceRecorded: number?): string -- 1 equivalent call inferred from this helper
	if daysSinceRecorded == nil then
		return "None"
	elseif daysSinceRecorded <= 1 then
		return tostring(math.max(daysSinceRecorded, 0))
	elseif daysSinceRecorded <= 7 then
		return "2-7"
	elseif daysSinceRecorded <= 30 then
		return "8-30"
	elseif daysSinceRecorded <= 90 then
		return "31-90"
	end
	return "91+"
end

local function countRatingRejoinEvaluated(data)
	local v = {
		eventName = "RatingRejoinEvaluated",
		backends = { "RobloxTelemetryCounter" },
		lastUpdated = { 2026, 12, 6 },
		description = "Counter to track the re-join history check for a mature rating: why the hold was kept or skipped, days since the last recorded join, and whether the rating changed since.",
		links = "https://grafana.rbx.com/goto/cfe9j31p1wge8a?orgId=1",
	}
	TelemetryService:LogCounter(v, {
		standardizedFields = standardizedFields,
		customFields = {
			reason = data.reason,
			daysBucket = getDaysBucket(data.daysSinceRecorded), -- inferred equivalent call
			ratingChanged = data.ratingChanged == nil and "None" or tostring(data.ratingChanged),
		},
	}, 1)
end

local function countRatingRejoinRecordFailed()
	local v = {
		eventName = "RatingRejoinRecordFailed",
		backends = { "RobloxTelemetryCounter" },
		lastUpdated = { 2026, 12, 6 },
		description = "Counter to track when a completed mature rating display could not be written to the re-join history.",
		links = "https://grafana.rbx.com/goto/cfe9j31p1wge8a?orgId=1",
	}
	TelemetryService:LogCounter(v, { standardizedFields = standardizedFields }, 1)
end

local function countRatingBadgePresentTimedOut()
	local v = {
		eventName = "RatingBadgePresentTimedOut",
		backends = { "RobloxTelemetryCounter" },
		lastUpdated = { 2026, 12, 8 },
		description = "Counter to track when the rating badge's icon gives no final load status in time, so its display time starts without it.",
		links = "https://grafana.rbx.com/goto/cfe9j31p1wge8a?orgId=1",
	}
	TelemetryService:LogCounter(v, { standardizedFields = standardizedFields }, 1)
end

local function logQueuedStateButtonClick(customFields)
	if isJoinNewServerButtonEnabled then
		TelemetryService:LogEvent(v, {
			customFields = customFields or {},
		})
	end
end

return {
	countPlayerLocalizationChoiceNotReady = countPlayerLocalizationChoiceNotReady,
	countPlayerLocalizationChoiceFailed = countPlayerLocalizationChoiceFailed,
	countAutoTranslateZeroUniverseId = countAutoTranslateZeroUniverseId,
	countRatingBadgeIconNotLoaded = countRatingBadgeIconNotLoaded,
	countRatingBadgePresentTimedOut = countRatingBadgePresentTimedOut,
	countJoiningUniverseIdHintMismatch = countJoiningUniverseIdHintMismatch,
	countRatingRejoinEvaluated = countRatingRejoinEvaluated,
	countRatingRejoinRecordFailed = countRatingRejoinRecordFailed,
	logQueuedStateButtonClick = logQueuedStateButtonClick,
}