local CommentCollectionTypes = require(script.Parent.CommentCollectionTypes)

local v = {
	sessionHiddenCommentIds = {},
	recentlyBlockedAuthorIds = {},
}

local function mergeCommentPage(data)
	local filters = data.filters or v
	local stickyPostedCommentIds = data.stickyPostedCommentIds or {}
	local visibleIdsBeforeReconciliation = data.visibleIdsBeforeReconciliation or {}
	local set = {}
	local orderedCommentIds = {}

	if data.pendingSentinel ~= nil then
		table.insert(orderedCommentIds, data.pendingSentinel)
		set[data.pendingSentinel] = true
	end

	for _, stickyPostedCommentId in stickyPostedCommentIds do
		if not set[stickyPostedCommentId] then
			table.insert(orderedCommentIds, stickyPostedCommentId)
			set[stickyPostedCommentId] = true
		end
	end

	local pinnedCommentId = data.pinnedCommentId
	if
		pinnedCommentId ~= nil
		and not set[pinnedCommentId]
		and filters.sessionHiddenCommentIds[pinnedCommentId] ~= true
	then
		table.insert(orderedCommentIds, pinnedCommentId)
		set[pinnedCommentId] = true
	end

	if not data.replace then
		for _, existingId in data.existingIds do
			if not set[existingId] then
				table.insert(orderedCommentIds, existingId)
				set[existingId] = true
			end
		end
	end

	local addedIds = {}
	for _, pageComment in data.pageComments do
		if pageComment.status ~= "Active" then
			continue
		end
		if set[pageComment.commentId] then
			continue
		end
		if filters.sessionHiddenCommentIds[pageComment.commentId] == true then
			continue
		end

		local userId = if pageComment.author ~= nil then pageComment.author.userId else nil
		if userId ~= nil and filters.recentlyBlockedAuthorIds[userId] == true then
			continue
		end
		table.insert(orderedCommentIds, pageComment.commentId)
		set[pageComment.commentId] = true
		if not visibleIdsBeforeReconciliation[pageComment.commentId] then
			table.insert(addedIds, pageComment.commentId)
		end
	end

	return {
		orderedCommentIds = orderedCommentIds,
		addedIds = addedIds,
		visibleCount = #addedIds,
		shouldContinuePaging = data.hasMore == true and #addedIds == 0,
	}
end

return mergeCommentPage