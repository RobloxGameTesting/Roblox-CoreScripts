local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local Constants = require(Moments.Constants)
local SharedFlags = require(parent.SharedFlags)
local FFlagMomentsComments = SharedFlags.FFlagMomentsComments
local FFlagMomentsAvatarRecommendationActions = SharedFlags.FFlagMomentsAvatarRecommendationActions
local RecommendationContentType = require(script.Parent.RecommendationContentType)
local MomentsFeedType = require(Moments.Enums.MomentsFeedType)
local FFlagMomentsRecommendationFeedType = require(Moments.Flags.FFlagMomentsRecommendationFeedType)
local FFlagMomentsNotInterested = require(Moments.Flags.FFlagMomentsNotInterested)

local v = {
	eventName = "RecommendationActionEvent",
	backends = { "EventIngest" },
	throttlingPercentage = 10000,
	lastUpdated = { 26, 10, 29 },
	description = "Fires on user actions in the moments platform feed",
}

local function emitRecommendationAction(data)
	local TelemetryService = game:GetService("TelemetryService")
	local HttpService = game:GetService("HttpService")

	local moments_play_intent_id
	if data.actionType == Constants.RecommendationActionType.Play then
		moments_play_intent_id = HttpService:GenerateGUID(false)
	end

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
			action_type = tostring(data.actionType),
			moments_session_id = data.momentsSessionId,
			source_surface = Constants.SOURCE_SURFACE,
			reaction_type = data.reactionType,
			destination_placeid = if data.destinationPlaceId then tostring(data.destinationPlaceId) else nil,
			comment_text = data.commentText,
			comment_section_open_duration_seconds = if FFlagMomentsComments and data.commentSectionOpenDurationSeconds ~= nil
				then tostring(data.commentSectionOpenDurationSeconds)
				else nil,

			avatar_outfit_try_on_duration_seconds = if FFlagMomentsAvatarRecommendationActions and data.avatarOutfitTryOnDurationSeconds ~= nil
				then tostring(data.avatarOutfitTryOnDurationSeconds)
				else nil,

			avatar_outfit_buy_screen_open_duration_seconds = if FFlagMomentsAvatarRecommendationActions and data.avatarOutfitBuyScreenOpenDurationSeconds ~= nil
				then tostring(data.avatarOutfitBuyScreenOpenDurationSeconds)
				else nil,

			robux_spent = if FFlagMomentsAvatarRecommendationActions and data.robuxSpent ~= nil
				then tostring(data.robuxSpent)
				else nil,

			not_interested_category = if FFlagMomentsNotInterested then data.notInterestedCategory else nil,
			not_interested_comment = if FFlagMomentsNotInterested then data.notInterestedComment else nil,
			action_weight = if data.actionWeight then tostring(data.actionWeight) else nil,
			moments_play_intent_id = moments_play_intent_id,
			content_type = contentType,
			feed_type = feedType,
		},
	})

	return moments_play_intent_id
end

return emitRecommendationAction