local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)

local MomentsCommon = require(parent.MomentsCommon)
local Analytics = MomentsCommon.Analytics

local Constants = require(Moments.Constants)
local MomentsFeedType = require(Moments.Enums.MomentsFeedType)
local emitRecommendationImpression = require(Moments.Analytics.emitRecommendationImpression)
local emitRecommendationAction = require(Moments.Analytics.emitRecommendationAction)
local emitRecommendationPreference = require(Moments.Analytics.emitRecommendationPreference)

local SignalTracker = require(Moments.SignalTracker)
local FeedTypes = require(script.Parent.FeedTypes)
local SharedFlags = require(parent.SharedFlags)
local FFlagMomentsComments = SharedFlags.FFlagMomentsComments
local FFlagMomentsCreatorFollowPreference = require(Moments.Flags.FFlagMomentsCreatorFollowPreference)
local FFlagMomentsAvatarRecommendationActions = SharedFlags.FFlagMomentsAvatarRecommendationActions
local FFlagMomentsCommentLevelEvents = require(Moments.Flags.FFlagMomentsCommentLevelEvents)
local FFlagMomentsNotInterested = require(Moments.Flags.FFlagMomentsNotInterested)

local emitFeedCommentImpression =
	if FFlagMomentsCommentLevelEvents then require(Moments.Analytics.emitFeedCommentImpression) else nil

local emitFeedCommentAction =
	if FFlagMomentsCommentLevelEvents then require(Moments.Analytics.emitFeedCommentAction) else nil

local actionTypes = {
	AddReaction = Constants.RecommendationActionType.AddReaction,
	RemoveReaction = Constants.RecommendationActionType.RemoveReaction,
	Share = Constants.RecommendationActionType.Share,
	Report = Constants.RecommendationActionType.Report,
	Join = Constants.RecommendationActionType.Play,
	Comment = if FFlagMomentsComments then Constants.RecommendationActionType.Comment else nil,
	CommentDelete = if FFlagMomentsComments then Constants.RecommendationActionType.CommentDelete else nil,
	CommentSectionOpen = if FFlagMomentsComments then Constants.RecommendationActionType.CommentSectionOpen else nil,
	AvatarOutfitTryOn =
		if FFlagMomentsAvatarRecommendationActions then Constants.RecommendationActionType.AvatarOutfitTryOn else nil,

	AvatarOutfitBuyScreenOpen = if FFlagMomentsAvatarRecommendationActions
		then Constants.RecommendationActionType.AvatarOutfitBuyScreenOpen
		else nil,

	Purchase = if FFlagMomentsAvatarRecommendationActions then Constants.RecommendationActionType.Purchase else nil,
	NotInterested = if FFlagMomentsNotInterested then Constants.RecommendationActionType.NotInterested else nil,
}

local set = {
	AddFollow = true,
	RemoveFollow = true,
}

local follows = {
	AddFollow = Constants.RecommendationPreferenceType.AddFollow,
	RemoveFollow = Constants.RecommendationPreferenceType.RemoveFollow,
}

local dict = {
	AddReaction = "reaction_add",
	RemoveReaction = "reaction_remove",
	Share = "share",
	Report = "report",
	Join = "join",
}

local function getSignalValue(kind, data) -- 2 equivalent calls inferred from this helper
	if kind == "AddReaction" or kind == "RemoveReaction" then
		return data.reactionType or ""
	end
	return ""
end

local function createRecommendationTelemetry(data)
	local getMomentsSessionId = data.getMomentsSessionId
	local signalTracker = data.signalTracker
	local feedType = data.feedType

	return {
		logView = function(data, p)
			emitRecommendationImpression({
				itemId = data.itemId,

				tracingId = data.tracingId or "",
				momentsSessionId = getMomentsSessionId(false),
				position = p.itemPosition,
				durationSeconds = p.durationSeconds,
				contentType = data.contentType,
				feedType = feedType,
			})
			if signalTracker then
				signalTracker:recordSignal(data.itemId, "View", string.format("%.1f", p.durationSeconds))
			end
		end,
		logAction = function(key, data, data2)
			local actionType = actionTypes[key]
			if actionType == nil then
				if signalTracker and set[key] then
					signalTracker:recordSignal(data.itemId, key, getSignalValue(key, data2)) -- inferred equivalent call
				end

				return nil
			end
			local entry = dict[key]
			if entry ~= nil then
				Analytics.reportMomentsEngagement(entry)
			end
			local result = emitRecommendationAction({
				itemId = data.itemId,
				tracingId = data.tracingId or "",
				momentsSessionId = if FFlagMomentsComments and data2.momentsSessionId ~= nil
					then data2.momentsSessionId
					else getMomentsSessionId(false),
				actionType = actionType,
				reactionType = data2.reactionType,
				destinationPlaceId = data2.destinationPlaceId,
				commentText = data2.commentText,
				actionWeight = data2.actionWeight,
				contentType = data.contentType,
				commentSectionOpenDurationSeconds =
					if FFlagMomentsComments then data2.commentSectionOpenDurationSeconds else nil,

				avatarOutfitTryOnDurationSeconds =
					if FFlagMomentsAvatarRecommendationActions then data2.avatarOutfitTryOnDurationSeconds else nil,

				avatarOutfitBuyScreenOpenDurationSeconds = if FFlagMomentsAvatarRecommendationActions
					then data2.avatarOutfitBuyScreenOpenDurationSeconds
					else nil,

				robuxSpent = if FFlagMomentsAvatarRecommendationActions then data2.robuxSpent else nil,
				notInterestedCategory = if FFlagMomentsNotInterested then data2.notInterestedCategory else nil,
				notInterestedComment = if FFlagMomentsNotInterested then data2.notInterestedComment else nil,
				feedType = feedType,
			})
			if signalTracker then
				signalTracker:recordSignal(data.itemId, key, getSignalValue(key, data2)) -- inferred equivalent call
			end
			return result
		end,
		logPreference = if FFlagMomentsCreatorFollowPreference
			then function(key, data)
				emitRecommendationPreference({
					targetType = Constants.RecommendationPreferenceTargetType.User,
					targetId = data.targetId,
					preferenceType = follows[key],
					tracingId = data.tracingId or "",
					itemId = data.itemId,
				})
				if signalTracker and data.itemId ~= nil and data.itemId ~= "" then
					signalTracker:recordSignal(data.itemId, key)
				end
			end
			else nil,

		logCommentImpression = if FFlagMomentsCommentLevelEvents
			then function(p)
				emitFeedCommentImpression(p, feedType)
			end
			else nil,

		logCommentAction = if FFlagMomentsCommentLevelEvents
			then function(p)
				emitFeedCommentAction(p, feedType)
			end
			else nil,
	}
end

return createRecommendationTelemetry