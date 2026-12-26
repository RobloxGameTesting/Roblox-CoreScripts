local Moments = script:FindFirstAncestor("Moments")
local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local FFlagMomentsCommentLevelEvents = require(Moments.Flags.FFlagMomentsCommentLevelEvents)

local function defaultGenerateEventId(): string
	return game:GetService("HttpService"):GenerateGUID(false)
end

local function createCommentsRecommendationSession(callback, p, momentsSessionId: string, callback2, sink, callback3)
	local fn = callback2 or os.clock
	local fn2 = callback3 or defaultGenerateEventId
	local clone = table.clone(p)
	local result
	local flag = false
	local v = if FFlagMomentsCommentLevelEvents and sink ~= nil
		then { sink = sink, visibleComments = {}, openImpressions = {} }
		else nil

	local function syncImpressions()
		if v == nil then
			return
		end
		local sink = v.sink
		local visibleComments = v.visibleComments
		local openImpressions = v.openImpressions
		local flag2 = result ~= nil and not flag
		local startedAt = fn()
		for commentId, openImpression in openImpressions do
			if not flag2 or visibleComments[commentId] == nil then
				openImpressions[commentId] = nil
				sink.logImpression({
					eventId = openImpression.eventId,
					commentId = commentId,
					feedItemId = clone.itemId,
					commentPosition = openImpression.position,
					durationSeconds = math.max(0, startedAt - openImpression.startedAt),
					sourceSurface = sink.sourceSurface,
				})
			end
		end
		if flag2 then
			for k, position in visibleComments do
				if openImpressions[k] == nil then
					openImpressions[k] = {
						eventId = fn2(),
						position = position,
						startedAt = startedAt,
					}
				end
			end
		end
	end

	local function finishView()
		local v = result
		result = nil
		if FFlagMomentsCommentLevelEvents then
			syncImpressions()
		end
		if v == nil or flag then
			return
		end
		callback("CommentSectionOpen", clone, {
			momentsSessionId = momentsSessionId,
			commentSectionOpenDurationSeconds = math.max(0, fn() - v),
		})
	end

	return {
		startView = function()
			if not flag and result == nil then
				result = fn()
				if FFlagMomentsCommentLevelEvents then
					syncImpressions()
				end
			end
		end,
		finishView = finishView,
		cancel = function()
			flag = true
			result = nil
			if FFlagMomentsCommentLevelEvents and v ~= nil then
				table.clear(v.openImpressions)
				table.clear(v.visibleComments)
			end
		end,
		logComment = function(commentText: string?)
			if not flag then
				callback("Comment", clone, {
					momentsSessionId = momentsSessionId,
					commentText = commentText,
				})
			end
		end,
		logCommentDelete = function()
			if not flag then
				callback("CommentDelete", clone, { momentsSessionId = momentsSessionId })
			end
		end,
		setVisibleComments = function(items)
			if flag or v == nil then
				return
			end
			local visibleComments = v.visibleComments
			table.clear(visibleComments)
			for _, item in items do
				visibleComments[item.commentId] = item.position
			end
			syncImpressions()
		end,
		logCommentAction = function(commentId: string, actionType, reactionType: string?, isOwnComment: boolean)
			if flag or sink == nil then
				return
			end
			sink.logAction({
				eventId = fn2(),
				commentId = commentId,
				feedItemId = clone.itemId,
				actionType = actionType,
				reactionType = reactionType,
				isOwnComment = isOwnComment,
				sourceSurface = sink.sourceSurface,
			})
		end,
	}
end

return createCommentsRecommendationSession