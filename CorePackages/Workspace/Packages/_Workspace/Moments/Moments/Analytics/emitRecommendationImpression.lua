local Moments = script:FindFirstAncestor("Moments")
local Constants = require(Moments.Constants)
local RecommendationContentType = require(script.Parent.RecommendationContentType)
local MomentsFeedType = require(Moments.Enums.MomentsFeedType)
local FFlagMomentsRecommendationFeedType = require(Moments.Flags.FFlagMomentsRecommendationFeedType)

local v = {
	eventName = "RecommendationImpressionEvent",
	backends = { "EventIngest" },
	throttlingPercentage = 10000,
	lastUpdated = { 26, 10, 29 },
	description = "Fires when a moment becomes visible in the platform feed",
}

local function emitRecommendationImpression(data)
	local TelemetryService = game:GetService("TelemetryService")

	local contentType = data.contentType
	local feedType = if FFlagMomentsRecommendationFeedType then data.feedType else nil

	TelemetryService:LogEvent(v, {
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddSessionInfo,
			Enum.TelemetryStandardizedField.AddOsInfo,
		},
		customFields = {
			playsessionid = "",

			universeid = Constants.MOMENTS_UNIVERSE_ID,
			placeid = Constants.MOMENTS_PLACE_ID,
			client_event_timestamp_ms = DateTime.now().UnixTimestampMillis,
			item_id = data.itemId,
			tracing_id = data.tracingId,
			item_position = tostring(data.position),
			duration_seconds = tostring(data.durationSeconds or 0),
			impression_type = tostring(data.impressionType or 1),
			weight = tostring(data.weight or 1),
			departure_intent = data.departureIntent,
			moments_session_id = data.momentsSessionId,
			source_surface = Constants.SOURCE_SURFACE,
			content_type = contentType,
			feed_type = feedType,
		},
	})
end

return emitRecommendationImpression