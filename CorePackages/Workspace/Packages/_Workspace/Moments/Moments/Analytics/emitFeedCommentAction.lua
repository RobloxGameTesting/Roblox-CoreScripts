local Moments = script:FindFirstAncestor("Moments")
local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local MomentsFeedType = require(Moments.Enums.MomentsFeedType)

local v = {
	eventName = "FeedCommentActionEvent",
	backends = { "EventIngest" },
	throttlingPercentage = 10000,
	lastUpdated = { 26, 12, 1 },
	description = "Fires after a Moments comment reaction write succeeds",
}

local function emitFeedCommentAction(data, feedType)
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
			actionType = data.actionType,
			reactionType = data.reactionType,
			isOwnComment = tostring(data.isOwnComment),
			clientEventTimestampMs = DateTime.now().UnixTimestampMillis,
			sourceSurface = data.sourceSurface,
			tracingId = data.tracingId,
			feedType = feedType,
		},
	})
end

return emitFeedCommentAction