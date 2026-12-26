local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsTypes = require(parent.MomentsTypes)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local FFlagMomentsCommentsRevealAfterMeasure = require(Moments.Flags.FFlagMomentsCommentsRevealAfterMeasure)
local FFlagMomentsCommentsAttachSheetScroller = require(Moments.Flags.FFlagMomentsCommentsAttachSheetScroller)
local FFlagMomentsCommentLevelEvents = require(Moments.Flags.FFlagMomentsCommentLevelEvents)
local GetCommentCollectionStore = require(Moments.Components.Comments.GetCommentCollectionStore)
local getCommentsListCoordinator = require(Moments.Components.Comments.List.getCommentsListCoordinator)
local getCommentsPanelState = require(script.Parent.Parent.getCommentsPanelState)
local CommentsPanelBodyView = require(script.Parent.CommentsPanelBodyView)
local useVisibleContentHeight = require(script.Parent.useVisibleContentHeight)

local function useCommentsPanelBodyViewModel(data)
	local feedItemId = data.feedItemId
	local result = React.useMemo(function()
		if not data.isOpen or feedItemId == nil or feedItemId == "" then
			return nil
		end
		return {
			feedItemId = feedItemId,
			sessionId = data.sessionId,
		}
	end, { data.isOpen, data.sessionId, feedItemId })
	local state, setState = React.useState(nil)
	local commentCollectionStore = GetCommentCollectionStore(false)
	local feedItemId2 = feedItemId or ""
	local state2 = React.useMemo(function()
		return commentCollectionStore.getState(feedItemId2)
	end, { commentCollectionStore, feedItemId2 })
	local signalState = SignalsReact.useSignalState(state2)
	local commentsListCoordinator = getCommentsListCoordinator(false)

	React.useEffect(
		function()
			if result == nil then
				return
			end

			local session = commentsListCoordinator.acquireSession(result.feedItemId, result.sessionId)
			setState(result)
			return session
		end,
		{
			commentsListCoordinator,
			result,
		}
	)

	local comments = data.comments
	local v = comments == nil or comments.viewerCanRead
	local pendingSubmission = signalState.pendingSubmission
	local clientRequestId = if pendingSubmission ~= nil then pendingSubmission.clientRequestId else ""
	local status = if pendingSubmission ~= nil then pendingSubmission.status else ""
	React.useEffect(
		function()
			if result ~= nil and state == result and v then
				commentsListCoordinator.ensureInitialLoad(result.feedItemId, result.sessionId)
			end
		end,
		{
			state,
			commentsListCoordinator,
			result,
			v,
			signalState.initialLoadStatus,
			signalState.loadMoreStatus,
			clientRequestId,
			status,
		}
	)

	local panelState = data.panelState
	React.useEffect(
		function()
			if result ~= nil and state == result and panelState.shouldClose then
				data.onClose()
			end
		end,
		{
			state,
			data.onClose,
			panelState.shouldClose,
			result,
		}
	)

	local onRetryInitial = React.useCallback(function()
		if feedItemId ~= nil and feedItemId ~= "" then
			commentsListCoordinator.retryInitial(feedItemId, data.sessionId)
		end
	end, { commentsListCoordinator, data.sessionId, feedItemId })

	local stateMinHeight = useVisibleContentHeight(data.scrollingFrameRef, data.actionsFrame)

	local isListRevealed = true
	local onListRevealed
	local state3
	if FFlagMomentsCommentsRevealAfterMeasure then
		local text = `{feedItemId or ""}:{data.sessionId}`
		local state4, setState2 = React.useState(nil)
		isListRevealed = state4 == text
		local setState3
		if FFlagMomentsCommentsAttachSheetScroller then
			state3, setState3 = React.useBinding(true)
			React.useLayoutEffect(function()
				if not isListRevealed then
					setState3(true)
				end
			end, { isListRevealed })
		end
		onListRevealed = React.useCallback(function()
			if setState3 ~= nil then
				setState3(false)
			end
			setState2(text)
		end, { text })

		local flag = panelState.contentState == "list" and feedItemId ~= nil
		React.useEffect(function()
			if not flag then
				setState2(nil)
			end
		end, { flag })
	end

	return {
		contentState = panelState.contentState,
		isReadOnly = panelState.isReadOnly,
		canRetryInitial = panelState.canRetryInitial,
		feedItemId = feedItemId,
		sessionId = data.sessionId,
		stateMinHeight = stateMinHeight,
		onRetryInitial = onRetryInitial,
		isListRevealed = isListRevealed,
		onListRevealed = onListRevealed,
		scrollingFrame = if FFlagMomentsCommentsAttachSheetScroller then data.scrollingFrame else nil,
		revealPlaceholdersVisible = state3,
		actionsFrame = if FFlagMomentsCommentLevelEvents then data.actionsFrame else nil,
	}
end

return useCommentsPanelBodyViewModel