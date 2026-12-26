local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsTypes = require(parent.MomentsTypes)
local shallowEqual = require(parent.Dash).shallowEqual
local CommentCollectionTypes = require(Moments.Components.Comments.GetCommentCollectionStore.CommentCollectionTypes)
local CommentRowTypes = require(script.Parent.CommentRowTypes)
local FFlagMomentsEngagementToasts = require(Moments.Flags.FFlagMomentsEngagementToasts)

local function reusePreviousRows(previousRows, list)
	local previousRows2 = {}
	for _, previousRow in previousRows do
		previousRows2[previousRow.key] = previousRow
	end
	local v = #list == #previousRows
	for k, item in list do
		local previousRow = previousRows2[item.key]
		if previousRow ~= nil and shallowEqual(previousRow, item) then
			list[k] = previousRow
		end
		v = v and list[k] == previousRows[k]
	end
	return if v then previousRows else list
end

local function buildCommentRows(data)
	local state = data.state
	local resolveComment = data.resolveComment
	local previousRows = data.previousRows
	local expandedCommentIds = data.expandedCommentIds
	local translation = data.translation
	local result = table.create(#state.orderedCommentIds + (state.pendingSubmission ~= nil and 1 or 0))
	local pendingSubmission = state.pendingSubmission
	if pendingSubmission ~= nil then
		table.insert(result, {
			type = "pending",
			key = CommentCollectionTypes.pendingSentinel(pendingSubmission.clientRequestId),
			text = pendingSubmission.text,
			status = pendingSubmission.status,
		})
	end

	for _, commentId in state.orderedCommentIds do
		if not CommentCollectionTypes.isPendingSentinel(commentId) then
			local comment = resolveComment(commentId)
			local text = comment ~= nil and comment.text or ""
			local translatedText = if comment ~= nil then comment.translatedText else nil
			local translationState
			if translation ~= nil and translatedText ~= nil then
				if (translation.toggledCommentIds[commentId] == true) ~= translation.showsTranslationByDefault then
					translationState = "Translated"
					text = translatedText
				else
					translationState = "Original"
				end
			end
			table.insert(result, {
				type = "comment",
				key = `comment:{commentId}`,
				commentId = commentId,
				text = text,
				createdAt = if comment ~= nil then comment.createdAt else "",
				isExpanded = expandedCommentIds ~= nil and expandedCommentIds[commentId] == true,
				translationState = translationState,
				isPinned = if FFlagMomentsEngagementToasts and state.pinnedCommentId == commentId then true else nil,
			})
		end
	end
	if previousRows ~= nil then
		return reusePreviousRows(previousRows, result)
	end
	return result
end

return buildCommentRows