local HttpService = game:GetService("HttpService")

local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)

local CommentCollectionTypes = require(script.Parent.CommentCollectionTypes)
local mergeCommentPage = require(script.Parent.mergeCommentPage)

local createCommentSessionFiltersStore = require(script.Parent.Parent.GetCommentSessionFiltersStore.createCommentSessionFiltersStore)

local LoadStatus = CommentCollectionTypes.LoadStatus
local pendingSentinel = CommentCollectionTypes.pendingSentinel
local createSignal = Signals.createSignal

local function specialOrderedIds(pendingSubmission, stickyPostedCommentIds)
	local result = {}
	local set = {}
	local stickyPostedCommentIds2 = stickyPostedCommentIds or {}
	if pendingSubmission ~= nil then
		local pendingSentinel2 = pendingSentinel(pendingSubmission.clientRequestId)
		table.insert(result, pendingSentinel2)
		set[pendingSentinel2] = true
	end
	for _, stickyPostedCommentId in stickyPostedCommentIds2 do
		if not set[stickyPostedCommentId] then
			table.insert(result, stickyPostedCommentId)
			set[stickyPostedCommentId] = true
		end
	end
	return result
end

local function defaultState(pendingSubmission, options)
	local stickyPostedCommentIds = options or {}
	return {
		orderedCommentIds = specialOrderedIds(pendingSubmission, stickyPostedCommentIds),
		channelId = nil,
		nextCursor = nil,
		hasMore = false,
		initialLoadStatus = LoadStatus.Idle,
		loadMoreStatus = LoadStatus.Idle,
		errorCode = nil,
		pendingSubmission = pendingSubmission,
		stickyPostedCommentIds = table.clone(stickyPostedCommentIds),
		pinnedCommentId = nil,
		submissionError = nil,
	}
end

local function createCommentCollectionStore(options)
	local options2 = options or {}
	local v = if options2.sessionFilters ~= nil then options2.sessionFilters else createCommentSessionFiltersStore()

	local signal, fn = createSignal(nil)
	local signal2, set = createSignal(defaultState())
	local v2 = {
		get = signal2,
		set = set,
	}
	local lastValue
	local flag = false

	local function requireSelectedSlot(p: string) -- 15 equivalent calls inferred from this helper
		assert(not flag, "Comment collection store is disposed")
		assert(signal(false) == p, "Comment feed must be selected before mutation")
		return v2
	end

	local function getState(p: string)
		return function(p2)
			if signal(p2) ~= p then
				return defaultState()
			end
			return v2.get(p2)
		end
	end

	local function clear() -- 1 equivalent call inferred from this helper
		if flag then
			return
		end
		v2.set(defaultState())
		lastValue = nil
		fn(nil)
		v.reset()
	end

	local function selectFeed(p: string, p2: number)
		assert(not flag, "Comment collection store is disposed")
		if signal(false) == p and lastValue == p2 then
			return
		end
		v2.set(defaultState())
		lastValue = p2
		fn(p)
		v.reset()
	end

	local function dispose()
		if flag then
			return
		end
		clear() -- inferred equivalent call
		flag = true
	end

	local function currentFilters(p) -- 1 equivalent call inferred from this helper
		if p ~= nil then
			return p
		end
		return v.getFilters(false)
	end

	local function pendingSentinelFor(p) -- 2 equivalent calls inferred from this helper
		local pendingSubmission = p.pendingSubmission
		if pendingSubmission == nil then
			return nil
		end
		return pendingSentinel(pendingSubmission.clientRequestId)
	end

	local function applyMerge(p: string, data, replace: boolean, p2)
		local result = requireSelectedSlot(p) -- inferred equivalent call
		local result2 = result.get(false)
		local visibleIdsBeforeReconciliation = {}
		for _, orderedCommentId in result2.orderedCommentIds do
			visibleIdsBeforeReconciliation[orderedCommentId] = true
		end
		local commentIdSet = {}
		for _, comment in data.comments do
			commentIdSet[comment.commentId] = true
		end
		local stickyPostedCommentIds = {}
		local stickyPostedCommentIdSet = {}
		for _, stickyPostedCommentId in result2.stickyPostedCommentIds do
			if commentIdSet[stickyPostedCommentId] then
				stickyPostedCommentIdSet[stickyPostedCommentId] = true
			else
				table.insert(stickyPostedCommentIds, stickyPostedCommentId)
			end
		end
		local existingIds = {}
		for _, orderedCommentId in result2.orderedCommentIds do
			if not stickyPostedCommentIdSet[orderedCommentId] then
				table.insert(existingIds, orderedCommentId)
			end
		end
		local mergedCommentPage = mergeCommentPage({
			existingIds = existingIds,
			pageComments = data.comments,
			filters = currentFilters(p2), -- inferred equivalent call
			replace = replace,
			pendingSentinel = pendingSentinelFor(result2), -- inferred equivalent call
			stickyPostedCommentIds = stickyPostedCommentIds,
			pinnedCommentId = result2.pinnedCommentId,
			visibleIdsBeforeReconciliation = visibleIdsBeforeReconciliation,
			hasMore = data.hasMore,
		})
		result.set({
			orderedCommentIds = mergedCommentPage.orderedCommentIds,
			channelId = data.channelId or result2.channelId,
			nextCursor = data.nextCursor,
			hasMore = data.hasMore,
			initialLoadStatus = if replace then LoadStatus.Success else result2.initialLoadStatus,
			loadMoreStatus = if replace then LoadStatus.Idle else LoadStatus.Success,
			errorCode = nil,
			pendingSubmission = result2.pendingSubmission,
			stickyPostedCommentIds = stickyPostedCommentIds,
			pinnedCommentId = result2.pinnedCommentId,
			submissionError = result2.submissionError,
		})
		return mergedCommentPage
	end

	local function beginListSession(p: string)
		local result = requireSelectedSlot(p) -- inferred equivalent call
		local result2 = result.get(false)
		result.set(defaultState(result2.pendingSubmission, result2.stickyPostedCommentIds))
	end

	local function resetListSession(p: string)
		local result = requireSelectedSlot(p) -- inferred equivalent call
		local result2 = result.get(false)
		result.set({
			orderedCommentIds = specialOrderedIds(result2.pendingSubmission, result2.stickyPostedCommentIds),
			channelId = nil,
			nextCursor = nil,
			hasMore = false,
			initialLoadStatus = LoadStatus.Idle,
			loadMoreStatus = LoadStatus.Idle,
			errorCode = nil,
			pendingSubmission = result2.pendingSubmission,
			stickyPostedCommentIds = result2.stickyPostedCommentIds,
			pinnedCommentId = result2.pinnedCommentId,
			submissionError = result2.submissionError,
		})
	end

	local function beginInitialLoad(p: string)
		local result = requireSelectedSlot(p) -- inferred equivalent call
		local result2 = result.get(false)
		result.set({
			orderedCommentIds = result2.orderedCommentIds,
			channelId = result2.channelId,
			nextCursor = result2.nextCursor,
			hasMore = result2.hasMore,
			initialLoadStatus = LoadStatus.Loading,
			loadMoreStatus = result2.loadMoreStatus,
			errorCode = nil,
			pendingSubmission = result2.pendingSubmission,
			stickyPostedCommentIds = result2.stickyPostedCommentIds,
			pinnedCommentId = result2.pinnedCommentId,
			submissionError = result2.submissionError,
		})
	end

	local function completeInitialLoad(p: string, data, p2)
		return applyMerge(p, data, true, p2)
	end

	local function beginLoadMore(p: string)
		local result = requireSelectedSlot(p) -- inferred equivalent call
		local result2 = result.get(false)
		result.set({
			orderedCommentIds = result2.orderedCommentIds,
			channelId = result2.channelId,
			nextCursor = result2.nextCursor,
			hasMore = result2.hasMore,
			initialLoadStatus = result2.initialLoadStatus,
			loadMoreStatus = LoadStatus.Loading,
			errorCode = result2.errorCode,
			pendingSubmission = result2.pendingSubmission,
			stickyPostedCommentIds = result2.stickyPostedCommentIds,
			pinnedCommentId = result2.pinnedCommentId,
			submissionError = result2.submissionError,
		})
	end

	local function completeLoadMore(p: string, data, p2)
		return applyMerge(p, data, false, p2)
	end

	local function failLoad(message: string, kind: string, errorCode: string)
		local result = requireSelectedSlot(message) -- inferred equivalent call
		local result2 = result.get(false)
		result.set({
			orderedCommentIds = result2.orderedCommentIds,
			channelId = result2.channelId,
			nextCursor = result2.nextCursor,
			hasMore = result2.hasMore,
			initialLoadStatus = if kind == "initial" then LoadStatus.Failed else result2.initialLoadStatus,
			loadMoreStatus = if kind == "more" then LoadStatus.Failed else result2.loadMoreStatus,
			errorCode = errorCode,
			pendingSubmission = result2.pendingSubmission,
			stickyPostedCommentIds = result2.stickyPostedCommentIds,
			pinnedCommentId = result2.pinnedCommentId,
			submissionError = result2.submissionError,
		})
	end

	local function dropId(commentIds, p: string) -- 4 equivalent calls inferred from this helper
		local commentIds2 = {}
		for _, commentId in commentIds do
			if commentId ~= p then
				table.insert(commentIds2, commentId)
			end
		end
		return commentIds2
	end

	local function beginPendingSubmission(p: string, text: string)
		local result = requireSelectedSlot(p) -- inferred equivalent call
		local result2 = result.get(false)
		local pendingSubmission = result2.pendingSubmission
		if pendingSubmission ~= nil and pendingSubmission.text == text then
			if result2.submissionError ~= nil then
				result.set({
					orderedCommentIds = result2.orderedCommentIds,
					channelId = result2.channelId,
					nextCursor = result2.nextCursor,
					hasMore = result2.hasMore,
					initialLoadStatus = result2.initialLoadStatus,
					loadMoreStatus = result2.loadMoreStatus,
					errorCode = result2.errorCode,
					pendingSubmission = pendingSubmission,
					stickyPostedCommentIds = result2.stickyPostedCommentIds,
					pinnedCommentId = result2.pinnedCommentId,
					submissionError = nil,
				})
			end
			return pendingSubmission.clientRequestId
		end

		local clientRequestId = HttpService:GenerateGUID(false)
		local orderedCommentId = pendingSentinel(clientRequestId)
		local orderedCommentIds
		if pendingSubmission ~= nil then
			orderedCommentIds = dropId(result2.orderedCommentIds, pendingSentinel(pendingSubmission.clientRequestId)) -- inferred equivalent call
		else
			orderedCommentIds = table.clone(result2.orderedCommentIds)
		end
		table.insert(orderedCommentIds, 1, orderedCommentId)
		result.set({
			orderedCommentIds = orderedCommentIds,
			channelId = result2.channelId,
			nextCursor = result2.nextCursor,
			hasMore = result2.hasMore,
			initialLoadStatus = result2.initialLoadStatus,
			loadMoreStatus = result2.loadMoreStatus,
			errorCode = result2.errorCode,
			pendingSubmission = {
				clientRequestId = clientRequestId,
				text = text,
				status = "Sending",
			},
			stickyPostedCommentIds = result2.stickyPostedCommentIds,
			pinnedCommentId = result2.pinnedCommentId,
			submissionError = nil,
		})
		return clientRequestId
	end

	local function markPendingSending(p: string)
		local result = requireSelectedSlot(p) -- inferred equivalent call
		local result2 = result.get(false)
		local pendingSubmission = result2.pendingSubmission
		if pendingSubmission == nil then
			return
		end
		result.set({
			orderedCommentIds = result2.orderedCommentIds,
			channelId = result2.channelId,
			nextCursor = result2.nextCursor,
			hasMore = result2.hasMore,
			initialLoadStatus = result2.initialLoadStatus,
			loadMoreStatus = result2.loadMoreStatus,
			errorCode = result2.errorCode,
			pendingSubmission = {
				clientRequestId = pendingSubmission.clientRequestId,
				text = pendingSubmission.text,
				status = "Sending",
			},
			stickyPostedCommentIds = result2.stickyPostedCommentIds,
			pinnedCommentId = result2.pinnedCommentId,
			submissionError = result2.submissionError,
		})
	end

	local function markPendingOutcomeUnknown(p: string)
		local result = requireSelectedSlot(p) -- inferred equivalent call
		local result2 = result.get(false)
		local pendingSubmission = result2.pendingSubmission
		if pendingSubmission == nil then
			return
		end
		result.set({
			orderedCommentIds = result2.orderedCommentIds,
			channelId = result2.channelId,
			nextCursor = result2.nextCursor,
			hasMore = result2.hasMore,
			initialLoadStatus = result2.initialLoadStatus,
			loadMoreStatus = result2.loadMoreStatus,
			errorCode = result2.errorCode,
			pendingSubmission = {
				clientRequestId = pendingSubmission.clientRequestId,
				text = pendingSubmission.text,
				status = "OutcomeUnknown",
			},
			stickyPostedCommentIds = result2.stickyPostedCommentIds,
			pinnedCommentId = result2.pinnedCommentId,
			submissionError = result2.submissionError,
		})
	end

	local function replaceId(orderedCommentIds, pendingSentinel: string, commentId: string)
		local commentIds = {}
		local flag = false
		local commentIdSet = {}
		for _, orderedCommentId in orderedCommentIds do
			local commentId2 = if orderedCommentId == pendingSentinel then commentId else orderedCommentId
			if not commentIdSet[commentId2] then
				table.insert(commentIds, commentId2)
				commentIdSet[commentId2] = true
				if orderedCommentId == pendingSentinel then
					flag = true
				end
			end
		end
		if not flag and not commentIdSet[commentId] then
			table.insert(commentIds, 1, commentId)
		end
		return commentIds
	end

	local function moveToFront(stickyPostedCommentIds, commentId: string) -- 1 equivalent call inferred from this helper
		local stickyPostedCommentIds2 = { commentId }
		for _, stickyPostedCommentId in stickyPostedCommentIds do
			if stickyPostedCommentId ~= commentId then
				table.insert(stickyPostedCommentIds2, stickyPostedCommentId)
			end
		end
		return stickyPostedCommentIds2
	end

	local function resolvePendingSubmission(p: string, p2)
		local result = requireSelectedSlot(p) -- inferred equivalent call
		local result2 = result.get(false)
		local pendingSubmission = result2.pendingSubmission
		if pendingSubmission == nil then
			return
		end
		local pendingSentinel2 = pendingSentinel(pendingSubmission.clientRequestId)
		result.set({
			orderedCommentIds = replaceId(result2.orderedCommentIds, pendingSentinel2, p2.commentId),
			channelId = result2.channelId,
			nextCursor = result2.nextCursor,
			hasMore = result2.hasMore,
			initialLoadStatus = result2.initialLoadStatus,
			loadMoreStatus = result2.loadMoreStatus,
			errorCode = result2.errorCode,
			pendingSubmission = nil,
			stickyPostedCommentIds = moveToFront(result2.stickyPostedCommentIds, p2.commentId), -- inferred equivalent call
			pinnedCommentId = result2.pinnedCommentId,
			submissionError = nil,
		})
	end

	local function rejectPendingSubmission(p: string, errorCode: string?)
		local result = requireSelectedSlot(p) -- inferred equivalent call
		local result2 = result.get(false)
		local pendingSubmission = result2.pendingSubmission
		if pendingSubmission == nil then
			return
		end
		local submissionError
		if errorCode ~= nil then
			submissionError = {
				errorCode = errorCode,
				text = pendingSubmission.text,
			}
		end

		result.set({
			orderedCommentIds = dropId(result2.orderedCommentIds, pendingSentinel(pendingSubmission.clientRequestId)), -- inferred equivalent call
			channelId = result2.channelId,
			nextCursor = result2.nextCursor,
			hasMore = result2.hasMore,
			initialLoadStatus = result2.initialLoadStatus,
			loadMoreStatus = result2.loadMoreStatus,
			errorCode = result2.errorCode,
			pendingSubmission = nil,
			stickyPostedCommentIds = result2.stickyPostedCommentIds,
			pinnedCommentId = result2.pinnedCommentId,
			submissionError = submissionError,
		})
	end

	local function clearSubmissionError(message: string)
		local result = requireSelectedSlot(message) -- inferred equivalent call
		local result2 = result.get(false)
		if result2.submissionError == nil then
			return
		end
		result.set({
			orderedCommentIds = result2.orderedCommentIds,
			channelId = result2.channelId,
			nextCursor = result2.nextCursor,
			hasMore = result2.hasMore,
			initialLoadStatus = result2.initialLoadStatus,
			loadMoreStatus = result2.loadMoreStatus,
			errorCode = result2.errorCode,
			pendingSubmission = result2.pendingSubmission,
			stickyPostedCommentIds = result2.stickyPostedCommentIds,
			pinnedCommentId = result2.pinnedCommentId,
			submissionError = nil,
		})
	end

	local function getPendingSubmission(p: string)
		if signal(false) ~= p then
			return nil
		end
		return v2.get(false).pendingSubmission
	end

	local function removeCommentId(p: string, pinnedCommentId: string)
		local result = requireSelectedSlot(p) -- inferred equivalent call
		local result2 = result.get(false)
		result.set({
			orderedCommentIds = dropId(result2.orderedCommentIds, pinnedCommentId), -- inferred equivalent call
			channelId = result2.channelId,
			nextCursor = result2.nextCursor,
			hasMore = result2.hasMore,
			initialLoadStatus = result2.initialLoadStatus,
			loadMoreStatus = result2.loadMoreStatus,
			errorCode = result2.errorCode,
			pendingSubmission = result2.pendingSubmission,
			stickyPostedCommentIds = dropId(result2.stickyPostedCommentIds, pinnedCommentId), -- inferred equivalent call
			pinnedCommentId = if result2.pinnedCommentId ~= pinnedCommentId then result2.pinnedCommentId else nil,
			submissionError = result2.submissionError,
		})
	end

	local function removeCommentIdsByAuthor(p: string, p2: string, callback)
		local result = requireSelectedSlot(p) -- inferred equivalent call
		local result2 = result.get(false)
		local orderedCommentIds = {}
		for _, orderedCommentId in result2.orderedCommentIds do
			if callback(orderedCommentId) ~= p2 then
				table.insert(orderedCommentIds, orderedCommentId)
			end
		end
		local stickyPostedCommentIds = {}
		for _, stickyPostedCommentId in result2.stickyPostedCommentIds do
			if callback(stickyPostedCommentId) ~= p2 then
				table.insert(stickyPostedCommentIds, stickyPostedCommentId)
			end
		end
		result.set({
			orderedCommentIds = orderedCommentIds,
			channelId = result2.channelId,
			nextCursor = result2.nextCursor,
			hasMore = result2.hasMore,
			initialLoadStatus = result2.initialLoadStatus,
			loadMoreStatus = result2.loadMoreStatus,
			errorCode = result2.errorCode,
			pendingSubmission = result2.pendingSubmission,
			stickyPostedCommentIds = stickyPostedCommentIds,
			pinnedCommentId = if result2.pinnedCommentId ~= nil and callback(result2.pinnedCommentId) == p2
				then nil
				else result2.pinnedCommentId,
			submissionError = result2.submissionError,
		})
	end

	local function setPinnedComment(p: string, pinnedCommentId: string)
		local result = requireSelectedSlot(p) -- inferred equivalent call
		local result2 = result.get(false)
		local orderedCommentIds = result2.orderedCommentIds
		if result2.initialLoadStatus == LoadStatus.Success then
			local set = {}
			local pendingSentinel = pendingSentinelFor(result2) -- inferred equivalent call
			if pendingSentinel ~= nil then
				set[pendingSentinel] = true
			end
			for _, stickyPostedCommentId in result2.stickyPostedCommentIds do
				set[stickyPostedCommentId] = true
			end
			orderedCommentIds = {}
			local flag = false
			for _, orderedCommentId in result2.orderedCommentIds do
				if not flag and not set[orderedCommentId] then
					table.insert(orderedCommentIds, pinnedCommentId)
					flag = true
				end
				if orderedCommentId ~= pinnedCommentId then
					table.insert(orderedCommentIds, orderedCommentId)
				end
			end
			if not flag then
				table.insert(orderedCommentIds, pinnedCommentId)
			end
		end
		result.set({
			orderedCommentIds = orderedCommentIds,
			channelId = result2.channelId,
			nextCursor = result2.nextCursor,
			hasMore = result2.hasMore,
			initialLoadStatus = result2.initialLoadStatus,
			loadMoreStatus = result2.loadMoreStatus,
			errorCode = result2.errorCode,
			pendingSubmission = result2.pendingSubmission,
			stickyPostedCommentIds = result2.stickyPostedCommentIds,
			pinnedCommentId = pinnedCommentId,
			submissionError = result2.submissionError,
		})
	end

	return {
		getState = getState,
		selectFeed = selectFeed,
		clear = clear,
		dispose = dispose,
		beginListSession = beginListSession,
		resetListSession = resetListSession,
		beginInitialLoad = beginInitialLoad,
		completeInitialLoad = completeInitialLoad,
		beginLoadMore = beginLoadMore,
		completeLoadMore = completeLoadMore,
		failLoad = failLoad,
		beginPendingSubmission = beginPendingSubmission,
		markPendingSending = markPendingSending,
		markPendingOutcomeUnknown = markPendingOutcomeUnknown,
		resolvePendingSubmission = resolvePendingSubmission,
		rejectPendingSubmission = rejectPendingSubmission,
		clearSubmissionError = clearSubmissionError,
		getPendingSubmission = getPendingSubmission,
		removeCommentId = removeCommentId,
		removeCommentIdsByAuthor = removeCommentIdsByAuthor,
		setPinnedComment = setPinnedComment,
	}
end

return createCommentCollectionStore