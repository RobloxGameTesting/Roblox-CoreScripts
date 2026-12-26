local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsComments = require(parent.DataHydration.MomentsComments)
local MomentsGetMomentsCommentsStore = require(parent.DataHydration.MomentsGetMomentsCommentsStore)
local SharedFlags = require(parent.SharedFlags)
local MomentsGetMomentsReactionsStore = require(parent.DataHydration.MomentsGetMomentsReactionsStore)
local Signals = require(parent.Signals)

local GetCommentCollectionStore = require(Moments.Components.Comments.GetCommentCollectionStore)
local GetCommentSessionFiltersStore = require(Moments.Components.Comments.GetCommentSessionFiltersStore)
local GetCommentReactionsStore = require(Moments.Stores.GetCommentReactionsStore)
local createCommentsListCoordinator = require(script.Parent.createCommentsListCoordinator)
local FFlagMomentsComments = SharedFlags.FFlagMomentsComments
local FFlagMomentsCommentDeepLinks = SharedFlags.FFlagMomentsCommentDeepLinks
local FFlagMomentsCommentLevelEvents = require(Moments.Flags.FFlagMomentsCommentLevelEvents)

local function getCommentPostedCallback(p: string, p2: number)
	local getCommentsSheetStore = require(script.Parent.Parent.Sheet.getCommentsSheetStore)
	local recommendationSession = getCommentsSheetStore(false).getRecommendationSession(p, p2)
	return if recommendationSession ~= nil then recommendationSession.logComment else nil
end

local function getPinnedCommentId(p: string, p2: number)
	local getCommentsSheetStore = require(script.Parent.Parent.Sheet.getCommentsSheetStore)
	local target = getCommentsSheetStore(false).getTarget(p, p2)
	return if target ~= nil then target.commentId else nil
end

local function getCommentDeletedCallback(p: string, p2: number)
	local getCommentsSheetStore = require(script.Parent.Parent.Sheet.getCommentsSheetStore)
	local recommendationSession = getCommentsSheetStore(false).getRecommendationSession(p, p2)
	return if recommendationSession ~= nil then recommendationSession.logCommentDelete else nil
end

local function getCommentActionLogger(p: string, p2: number)
	local getCommentsSheetStore = require(script.Parent.Parent.Sheet.getCommentsSheetStore)
	local recommendationSession = getCommentsSheetStore(false).getRecommendationSession(p, p2)
	return if recommendationSession ~= nil then recommendationSession.logCommentAction else nil
end

return Signals.createComputed(function(_)
	local commentsStore = MomentsGetMomentsCommentsStore(false)
	return createCommentsListCoordinator({
		collectionStore = GetCommentCollectionStore(false),
		commentsStore = commentsStore,
		reactionStore = if FFlagMomentsComments then GetCommentReactionsStore(false) else nil,
		catalogStore = if FFlagMomentsComments then MomentsGetMomentsReactionsStore(false) else nil,
		sessionFilters = GetCommentSessionFiltersStore(false),
		network = MomentsComments.resolveCommentsNetwork(nil),
		getCommentPostedCallback = if FFlagMomentsComments then getCommentPostedCallback else nil,
		getAnalyticsSession = if FFlagMomentsComments
			then function(a, b)
				local getCommentsSheetStore = require(script.Parent.Parent.Sheet.getCommentsSheetStore)
				return getCommentsSheetStore(false).getAnalyticsSession(a, b)
			end
			else nil,

		getCommentDeletedCallback = if FFlagMomentsComments then getCommentDeletedCallback else nil,
		getPinnedCommentId = if FFlagMomentsCommentDeepLinks then getPinnedCommentId else nil,
		getCommentActionLogger = if FFlagMomentsCommentLevelEvents then getCommentActionLogger else nil,
	})
end)