local Moments = script:FindFirstAncestor("Moments")
local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local MomentsFeedType = require(Moments.Enums.MomentsFeedType)

local v = {
	eventName = "FeedCommentImpressionEvent",
	backends = { "EventIngest" },
	throttlingPercentage = 10000,
	lastUpdated = { 26, 12, 1 },
	description = "Fires when a comment stops being visible in the Moments comments list",
}

local function emitFeedCommentImpression(data, feedType)
	local TelemetryService = game:GetService("TelemetryService")

	TelemetryService:LogEvent(v, {
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddSessionInfo,
			Enum.TelemetryStandardizedField.AddOsInfo,
		},
		customFields = {
			eventId = data.eventId,
			commentId = data.commentId,
			feedItemId = data.feedItemId,
			commentPosition = if data.commentPosition ~= nil then tostring(data.commentPosition) else nil,

			durationSeconds = if data.durationSeconds ~= nil then tostring(data.durationSeconds) else nil,
			clientEventTimestampMs = DateTime.now().UnixTimestampMillis,
			sourceSurface = data.sourceSurface,
			tracingId = data.tracingId,
			feedType = feedType,
		},
	})
end

return emitFeedCommentImpression