local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local ViewRecycler = require(parent.ViewRecycler)
local MomentsCommon = require(parent.MomentsCommon)
local SharedFlags = require(parent.SharedFlags)
local FFlagMomentsComments = SharedFlags.FFlagMomentsComments
local FFlagMomentsCommentActionsRealtime = require(Moments.Flags.FFlagMomentsCommentActionsRealtime)
local FFlagMomentsCommentTranslation = require(Moments.Flags.FFlagMomentsCommentTranslation)
local FFlagMomentsCommentTranslationShownByDefault = require(Moments.Flags.FFlagMomentsCommentTranslationShownByDefault)
local FFlagMomentsCommentsRevealAfterMeasure = require(Moments.Flags.FFlagMomentsCommentsRevealAfterMeasure)
local FFlagMomentsCommentsScrollToPostedComment = require(Moments.Flags.FFlagMomentsCommentsScrollToPostedComment)
local FFlagMomentsCommentsAttachSheetScroller = require(Moments.Flags.FFlagMomentsCommentsAttachSheetScroller)
local FFlagMomentsCommentLevelEvents = require(Moments.Flags.FFlagMomentsCommentLevelEvents)
local EventNames = MomentsCommon.Analytics.EventNames

local MomentsGetMomentsCommentsStore = require(parent.DataHydration.MomentsGetMomentsCommentsStore)
local MomentsGetMomentsReactionsStore = require(parent.DataHydration.MomentsGetMomentsReactionsStore)
local MomentsResolveEmoteId = require(parent.DataHydration.MomentsResolveEmoteId)
local MomentsTypes = require(parent.MomentsTypes)
local GetCommentCollectionStore = require(Moments.Components.Comments.GetCommentCollectionStore)
local CommentCollectionTypes = require(Moments.Components.Comments.GetCommentCollectionStore.CommentCollectionTypes)
local getCommentsListCoordinator = require(script.Parent.Parent.getCommentsListCoordinator)
local getCommentsSheetStore = require(Moments.Components.Comments.Sheet.getCommentsSheetStore)
local useCommentCapabilities = require(Moments.Components.Comments.useCommentCapabilities)
local GetToastStore = require(Moments.Stores.GetToastStore)
local useMomentsHost = require(Moments.MomentsHostContext).useMomentsHost
local ReactionType = require(Moments.Enums.ReactionType)
local buildCommentRows = require(script.Parent.Parent.Rows.buildCommentRows)
local CommentRowTypes = require(script.Parent.Parent.Rows.CommentRowTypes)
local CommentsListItems = require(script.Parent.CommentsListItems)
local CommentsListRowContext = require(script.Parent.CommentsListRowContext)
local CommentsListView = require(script.Parent.CommentsListView)
local createExpandedCommentsStore = require(script.Parent.createExpandedCommentsStore)
local createToggledTranslationsStore = require(script.Parent.createToggledTranslationsStore)

local getImpressionComments =
	if FFlagMomentsCommentLevelEvents then require(script.Parent.getImpressionComments) else nil

local useCommentsListReveal = require(script.Parent.useCommentsListReveal)

local Players = game:GetService("Players")

local LoadStatus = CommentCollectionTypes.LoadStatus
local useLocalization = Localization.Hooks.useLocalization

local v = { deleteFailed = "Feature.Moments.Label.CommentDeleteFailed" }

local function showDeleteFailedToast(title: string) -- 1 equivalent call inferred from this helper
	GetToastStore(false).triggerToast({
		title = title,
		text = "",
	})
end

local function useCommentsListViewModel(data)
	local deleteFailed = useLocalization(v).deleteFailed
	local localPlayer = Players.LocalPlayer
	local name = if localPlayer ~= nil then localPlayer.Name else ""
	local commentCollectionStore = GetCommentCollectionStore(false)
	local state = React.useMemo(function()
		return commentCollectionStore.getState(data.feedItemId)
	end, { commentCollectionStore, data.feedItemId })
	local signalState = SignalsReact.useSignalState(state)

	local result = React.useState(createExpandedCommentsStore)
	local getExpandedCommentIds = result.getExpandedCommentIds
	local result2
	if FFlagMomentsCommentTranslation then
		result2 = React.useState(createToggledTranslationsStore)
	end
	local getToggledCommentIds = if result2 ~= nil then result2.getToggledCommentIds else nil
	local computed = React.useMemo(function()
		local previousRows
		return Signals.createComputed(function(p)
			local commentRows = buildCommentRows({
				state = state(p),

				resolveComment = function(p2)
					return MomentsGetMomentsCommentsStore(false).getCachedComment(p2).data(p)
				end,
				previousRows = previousRows,
				expandedCommentIds = getExpandedCommentIds(p),
				translation = if getToggledCommentIds ~= nil
					then {
						showsTranslationByDefault = FFlagMomentsCommentTranslationShownByDefault,
						toggledCommentIds = getToggledCommentIds(p),
					}
					else nil,
			})

			previousRows = commentRows
			return commentRows
		end)
	end, { state, getExpandedCommentIds, getToggledCommentIds or false })
	local signalState2 = SignalsReact.useSignalState(computed)
	local momentsGetMomentsCommentsStore = MomentsGetMomentsCommentsStore(false)
	local cachedMomentComments = React.useMemo(function()
		return momentsGetMomentsCommentsStore.getCachedMomentComments(data.feedItemId)
	end, { momentsGetMomentsCommentsStore, data.feedItemId })
	local signalState3 = SignalsReact.useSignalState(cachedMomentComments.data)

	local momentsGetMomentsReactionsStore = MomentsGetMomentsReactionsStore(false)
	local computed2 = React.useMemo(function()
		return Signals.createComputed(function(p)
			local getCachedEmojiCatalog = momentsGetMomentsReactionsStore.getCachedEmojiCatalog
			if getCachedEmojiCatalog == nil then
				return nil
			end
			local cachedEmojiCatalog = getCachedEmojiCatalog(p)
			if cachedEmojiCatalog.source ~= "cache" or cachedEmojiCatalog.status ~= "Ready" then
				return nil
			end
			return MomentsResolveEmoteId.resolveOptionalEmoteIdForReaction(
				cachedEmojiCatalog.emojis,
				ReactionType.ThumbsUp
			)
		end)
	end, { momentsGetMomentsReactionsStore })
	local signalState4 = SignalsReact.useSignalState(computed2)
	local canReact = useCommentCapabilities().canReact
	local thumbsUpEmoteId = if canReact then signalState4 else nil
	local tokens = Foundation.Hooks.useTokens()

	local small = tokens.Padding.Small

	local size_2000 = tokens.Size.Size_2000
	local layout = React.useState(function()
		return ViewRecycler.Layout.measured({ estimatedItemLength = size_2000 })
	end)
	React.useEffect(function()
		return function()
			layout.destroy()
		end
	end, { layout })

	local loadMoreStatus = signalState.loadMoreStatus
	local isReadOnly = data.isReadOnly
	local items = React.useMemo(function()
		local result = table.create(#signalState2 + 2)
		for k, state in signalState2 do
			result[k] = state
		end
		if loadMoreStatus == LoadStatus.Loading or loadMoreStatus == LoadStatus.Failed then
			table.insert(result, CommentsListItems.loadMore(loadMoreStatus))
		end
		if isReadOnly then
			table.insert(result, CommentsListItems.readOnlyNotice())
		end
		return result
	end, { signalState2, loadMoreStatus, isReadOnly })
	local data2 = React.useMemo(function()
		return {
			items = items,
			getItemKey = CommentsListItems.getItemKey,
		}
	end, { items })

	local current = data.onRevealed

	local v2 = true
	if FFlagMomentsCommentLevelEvents and FFlagMomentsCommentsRevealAfterMeasure then
		local state2, setState = React.useState(false)
		v2 = state2
		local onRevealed = data.onRevealed
		current = React.useCallback(function()
			setState(true)
			if onRevealed ~= nil then
				onRevealed()
			end
		end, { onRevealed or false })
	end
	local commentsListReveal
	local onVisibleItemsPresented
	if FFlagMomentsCommentsRevealAfterMeasure and FFlagMomentsCommentsAttachSheetScroller then
		local ref = React.useRef(current)
		ref.current = current
		local callback = React.useCallback(function()
			local current = ref.current
			if current ~= nil then
				current()
			end
		end, {})
		onVisibleItemsPresented = callback
		React.useEffect(function()
			local thread = task.delay(1, callback)
			return function()
				pcall(task.cancel, thread)
			end
		end, { callback })
	elseif FFlagMomentsCommentsRevealAfterMeasure then
		commentsListReveal = useCommentsListReveal(layout, items, current)
	end
	local onVisibleRangeChanged = if commentsListReveal ~= nil then commentsListReveal.onVisibleRangeChanged else nil
	local ref = React.useRef(nil)
	local onScrollOffsetChanged
	local fn
	if FFlagMomentsCommentLevelEvents then
		local commentsSheetStore = getCommentsSheetStore(false)

		local recommendationSession = commentsSheetStore.getRecommendationSession(data.feedItemId, data.sessionId)
		local ref2 = React.useRef(nil)
		local ref3 = React.useRef(0)
		local ref4 = React.useRef(nil)
		local actionsFrame = data.actionsFrame
		local callback = React.useCallback(
			function()
				local current = ref2.current

				if recommendationSession == nil or current == nil or actionsFrame == nil or not v2 then
					return
				end

				local lastIndex = current.lastIndex
				local refCurrent = ref.current
				if refCurrent ~= nil then
					local dy = math.clamp(
						actionsFrame.AbsolutePosition.Y - refCurrent.AbsolutePosition.Y,
						0,
						refCurrent.AbsoluteWindowSize.Y
					)

					local sum = ref3.current + dy

					while lastIndex >= current.firstIndex and sum <= layout.getItemLayout(lastIndex).startOffset do
						lastIndex -= 1
					end
				end
				local current2 = ref4.current
				if
					current2 ~= nil
					and current2.firstIndex == current.firstIndex
					and current2.lastIndex == lastIndex
				then
					return
				end
				local indices = { firstIndex = current.firstIndex, lastIndex = lastIndex }
				ref4.current = indices
				recommendationSession.setVisibleComments(getImpressionComments({
					items = items,
					visibleRange = indices,
					resolveComment = function(p)
						return momentsGetMomentsCommentsStore.getCachedComment(p).data(false)
					end,
				}))
			end,
			{
				recommendationSession or false,
				items,
				layout,
				actionsFrame or false,
				v2,
				momentsGetMomentsCommentsStore,
			}
		)
		React.useEffect(function()
			ref4.current = nil
			callback()

			local connections = {}
			local current = ref.current
			if current ~= nil then
				table.insert(
					connections,
					current:GetPropertyChangedSignal("AbsolutePosition"):Connect(callback)
				)

				table.insert(
					connections,
					current:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(callback)
				)
			end

			if actionsFrame ~= nil then
				table.insert(
					connections,
					actionsFrame:GetPropertyChangedSignal("AbsolutePosition"):Connect(callback)
				)
			end

			return function()
				for _, connection in connections do
					connection:Disconnect()
				end
			end
		end, { callback, data.scrollingFrame or false })
		React.useEffect(function()
			return function()
				if recommendationSession ~= nil then
					recommendationSession.setVisibleComments({})
				end
			end
		end, { recommendationSession or false })

		fn = callback
		onScrollOffsetChanged = React.useCallback(function(current: number)
			ref3.current = current
			callback()
		end, { callback })
		local onVisibleRangeChanged2 = onVisibleRangeChanged
		onVisibleRangeChanged = React.useCallback(function(current)
			ref2.current = current
			callback()
			if onVisibleRangeChanged2 ~= nil then
				onVisibleRangeChanged2(current)
			end
		end, { callback, onVisibleRangeChanged2 or false })
	end

	local commentsListCoordinator = getCommentsListCoordinator(false)
	local callback = React.useCallback(function()
		return commentsListCoordinator.loadMore(data.feedItemId, data.sessionId)
	end, { commentsListCoordinator, data.feedItemId, data.sessionId })
	local callback2 = React.useCallback(function()
		callback()
	end, { callback })

	local ref2 = React.useRef(0)
	local ref3 = React.useRef(0)
	local callback3 = React.useCallback(function()
		if ref2.current > 0 and ref3.current > 0 and ref3.current <= ref2.current then
			callback()
		end
	end, { callback })
	local onViewportChanged = React.useCallback(function(vector2: Vector2)
		ref2.current = vector2.Y
		callback3()
	end, { callback3 })
	local onContentLengthChanged = React.useCallback(function(current: number)
		ref3.current = current
		callback3()
		if fn ~= nil then
			fn()
		end
	end, { callback3, fn or false })

	local onRetryLoadMore = React.useCallback(function()
		commentsListCoordinator.retryLoadMore(data.feedItemId, data.sessionId)
	end, { commentsListCoordinator, data.feedItemId, data.sessionId })
	local onRetryPendingSubmission = React.useCallback(function()
		commentsListCoordinator.retryPendingSubmission(data.feedItemId, data.sessionId)
	end, { commentsListCoordinator, data.feedItemId, data.sessionId })
	local onEditPendingSubmission = React.useCallback(function()
		commentsListCoordinator.editPendingSubmission(data.feedItemId, data.sessionId)
	end, { commentsListCoordinator, data.feedItemId, data.sessionId })

	local analyticsSession = if FFlagMomentsComments
		then getCommentsSheetStore(false).getAnalyticsSession(data.feedItemId, data.sessionId)
		else nil

	local onToggleReaction = React.useCallback(
		function(commentId: string, p: string, p2, flag: boolean)
			if FFlagMomentsComments and analyticsSession ~= nil then
				analyticsSession.logEvent(EventNames.MomentCommentReactButtonClicked, {
					commentId = commentId,
					reactionSelected = tostring(not flag),
				})
			end
			if flag then
				return commentsListCoordinator.ensureReactionAbsent(data.feedItemId, commentId, p, p2)
			end
			return commentsListCoordinator.ensureReactionPresent(data.feedItemId, commentId, p, p2)
		end,
		{ commentsListCoordinator, data.feedItemId, analyticsSession }
	)
	local onAddReaction = React.useCallback(
		function(p: string, p2: string, p3)
			return commentsListCoordinator.ensureReactionPresent(data.feedItemId, p, p2, p3)
		end,
		{ commentsListCoordinator, data.feedItemId }
	)
	local onToggleCommentTranslation
	if FFlagMomentsCommentTranslation then
		local v3 = result2
		onToggleCommentTranslation = React.useCallback(function(commentId: string)
			local flag = v3.getToggledCommentIds(false)[commentId] ~= true
			v3.toggle(commentId)
			if analyticsSession ~= nil then
				analyticsSession.logEvent(EventNames.MomentCommentTranslationToggled, {
					commentId = commentId,
					isTranslationShown = tostring(flag ~= FFlagMomentsCommentTranslationShownByDefault),
				})
			end
		end, { v3, analyticsSession })
	end
	local momentsHost = useMomentsHost()
	local openMomentCommentReport = momentsHost.openMomentCommentReport
	local channelId = signalState.channelId
	local onReportComment = React.useMemo(function()
		if openMomentCommentReport == nil or channelId == nil then
			return nil
		end
		return function(commentId: string, reportedUserId: string)
			if FFlagMomentsComments and analyticsSession ~= nil then
				analyticsSession.logEvent(EventNames.MomentCommentReportClicked, { commentId = commentId })
			end
			if FFlagMomentsCommentActionsRealtime and analyticsSession ~= nil then
				analyticsSession.logRealtimeEvent("MomentsCommentReport", { status = "clicked" })
			end
			openMomentCommentReport({
				commentId = commentId,
				channelId = channelId,
				reportedUserId = reportedUserId,
			})
		end
	end, { openMomentCommentReport, channelId, analyticsSession })
	local openBlockUser = momentsHost.openBlockUser
	local onBlockCommentAuthor = React.useMemo(function()
		if openBlockUser == nil then
			return nil
		end
		return function(p: string, userId: string)
			openBlockUser({
				userId = userId,
				onBlockConfirmed = function()
					if FFlagMomentsCommentActionsRealtime and analyticsSession ~= nil then
						analyticsSession.logRealtimeEvent("MomentsCommentAuthorBlock", { status = "attempted" })
					end
					commentsListCoordinator.hideCommentsByAuthor(data.feedItemId, userId)
				end,
				onBlockFailed = function()
					if FFlagMomentsCommentActionsRealtime and analyticsSession ~= nil then
						analyticsSession.logRealtimeEvent("MomentsCommentAuthorBlock", { status = "failed" })
					end
					commentsListCoordinator.restoreCommentsByAuthor(data.feedItemId, userId)
				end,
				onBlockSucceeded = if FFlagMomentsCommentActionsRealtime and analyticsSession ~= nil
					then function()
						analyticsSession.logRealtimeEvent("MomentsCommentAuthorBlock", {
							status = "succeeded",
						})
					end
					else nil,

				openReportUser = if onReportComment ~= nil
					then function()
						onReportComment(p, userId)
					end
					else nil,
			})
		end
	end, { openBlockUser, onReportComment, commentsListCoordinator, data.feedItemId, analyticsSession })
	local onDeleteComment = React.useCallback(function(commentId: string)
		local fn = if FFlagMomentsComments and analyticsSession ~= nil
			then function()
				analyticsSession.logEvent(EventNames.MomentCommentDeleted, { commentId = commentId })
			end
			else nil

		local function onDeleteFailed()
			showDeleteFailedToast(deleteFailed) -- inferred equivalent call
		end
		return commentsListCoordinator.deleteComment(data.feedItemId, commentId, onDeleteFailed, fn)
	end, { commentsListCoordinator, data.feedItemId, analyticsSession, deleteFailed })

	local listRef
	if FFlagMomentsCommentsScrollToPostedComment then
		local ref4 = React.useRef(nil)
		listRef = ref4

		local pendingSubmission = signalState.pendingSubmission
		local clientRequestId = if pendingSubmission ~= nil then pendingSubmission.clientRequestId else nil

		local ref5 = React.useRef(clientRequestId)
		React.useEffect(function()
			if clientRequestId == nil or clientRequestId == ref5.current then
				return
			end
			ref5.current = clientRequestId
			local current = ref4.current
			if current ~= nil then
				current.scrollToOffset(0)
			end
		end, { clientRequestId })
	end

	local shift_300 = tokens.Color.Shift.Shift_300
	local creatorEnabled = signalState3 ~= nil and signalState3.creatorEnabled
	local viewerCanWrite = signalState3 ~= nil and signalState3.viewerCanWrite
	local row = React.useMemo(
		function()
			return {
				viewerUsername = name,
				feedItemId = data.feedItemId,
				thumbsUpEmoteId = thumbsUpEmoteId,
				creatorEnabled = creatorEnabled,
				viewerCanWrite = viewerCanWrite,
				avatarBackgroundStyle = shift_300,
				scrollingFrameRef = ref,
				onToggleReaction = onToggleReaction,
				onAddReaction = onAddReaction,
				onReportComment = onReportComment,
				onBlockCommentAuthor = onBlockCommentAuthor,
				onDeleteComment = onDeleteComment,
				onToggleCommentExpanded = result.toggle,
				onToggleCommentTranslation = onToggleCommentTranslation,
				onRetryPendingSubmission = onRetryPendingSubmission,
				onEditPendingSubmission = onEditPendingSubmission,
				onRetryLoadMore = onRetryLoadMore,
			}
		end,
		{
			name,
			data.feedItemId,
			thumbsUpEmoteId,
			creatorEnabled,
			viewerCanWrite,
			shift_300,
			onToggleReaction,
			onAddReaction,
			onReportComment,
			onBlockCommentAuthor,
			onDeleteComment,
			result,
			onToggleCommentTranslation or false,
			onRetryPendingSubmission,
			onEditPendingSubmission,
			onRetryLoadMore,
		}
	)

	local isScrollingEnabled
	if not FFlagMomentsCommentsAttachSheetScroller then
		local commentsSheetStore = getCommentsSheetStore(false)
		isScrollingEnabled = SignalsReact.useSignalBinding(commentsSheetStore.getIsListScrollingEnabled)
	end

	return {
		data = data2,
		layout = layout,
		rowBleed = small,
		row = row,
		scrollingFrame = if FFlagMomentsCommentsAttachSheetScroller then data.scrollingFrame else nil,
		listScrollingFrameRef = ref,
		listRef = listRef,
		isScrollingEnabled = isScrollingEnabled,
		onEndReached = if signalState.hasMore then callback2 else nil,
		onViewportChanged = onViewportChanged,
		onContentLengthChanged = onContentLengthChanged,
		onVisibleRangeChanged = onVisibleRangeChanged,
		onScrollOffsetChanged = onScrollOffsetChanged,
		onVisibleItemsPresented = onVisibleItemsPresented,
	}
end

return useCommentsListViewModel