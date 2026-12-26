local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local ViewRecycler = require(parent.ViewRecycler)

local CommentsListFooterView = require(script.Parent.Parent.CommentsListFooterView)
local CommentsListRowContext = require(script.Parent.CommentsListRowContext)
local CommentRowContainer = require(script.Parent.Parent.Rows.CommentRow.CommentRowContainer)
local CommentRowTypes = require(script.Parent.Parent.Rows.CommentRowTypes)
local CommentsReadOnlyNoticeView = require(Moments.Components.Comments.Panel.CommentsReadOnlyNoticeView)
local PendingCommentRowView = require(script.Parent.Parent.Rows.PendingCommentRowView)
local CommentCollectionTypes = require(Moments.Components.Comments.GetCommentCollectionStore.CommentCollectionTypes)
local FFlagMomentsCommentsAttachSheetScroller = require(Moments.Flags.FFlagMomentsCommentsAttachSheetScroller)
local FFlagMomentsEngagementToasts = require(Moments.Flags.FFlagMomentsEngagementToasts)

local useCommentsListRow = CommentsListRowContext.useCommentsListRow
local tag = FFlagMomentsCommentsAttachSheetScroller and "size-full-0 auto-y padding-x-medium"
	or "size-full-0 auto-y padding-x-small"
local tag2 = FFlagMomentsCommentsAttachSheetScroller and "size-full-0 auto-y padding-x-xlarge"
	or "size-full-0 auto-y padding-x-large"
local v = { readiness = ViewRecycler.RecyclableViewReadiness.ReadyOnCommit }

local function CommentItemView(props)
	local signalState = SignalsReact.useSignalState(props.itemSignal)
	local commentsListRow = useCommentsListRow()
	if signalState.type ~= "comment" then
		return nil
	end
	return React.createElement(Foundation.View, { tag = tag }, {
		Row = React.createElement(CommentRowContainer, {
			feedItemId = commentsListRow.feedItemId,
			commentId = signalState.commentId,
			text = signalState.text,
			createdAt = signalState.createdAt,
			viewerUsername = commentsListRow.viewerUsername,
			thumbsUpEmoteId = commentsListRow.thumbsUpEmoteId,
			creatorEnabled = commentsListRow.creatorEnabled,
			viewerCanWrite = commentsListRow.viewerCanWrite,
			scrollingFrameRef = commentsListRow.scrollingFrameRef,
			avatarBackgroundStyle = commentsListRow.avatarBackgroundStyle,
			onToggleReaction = commentsListRow.onToggleReaction,
			onAddReaction = commentsListRow.onAddReaction,
			onReportComment = commentsListRow.onReportComment,
			onBlockCommentAuthor = commentsListRow.onBlockCommentAuthor,
			onDeleteComment = commentsListRow.onDeleteComment,
			isExpanded = signalState.isExpanded,
			onToggleExpanded = commentsListRow.onToggleCommentExpanded,
			translationState = signalState.translationState,
			onToggleTranslation = commentsListRow.onToggleCommentTranslation,
			isPinned = if FFlagMomentsEngagementToasts then signalState.isPinned else nil,
		}),
	})
end

local function PendingItemView(props)
	local signalState = SignalsReact.useSignalState(props.itemSignal)
	local commentsListRow = useCommentsListRow()
	if signalState.type ~= "pending" then
		return nil
	end
	local isOutcomeUnknown = signalState.status == "OutcomeUnknown"
	return React.createElement(Foundation.View, { tag = tag }, {
		Row = React.createElement(PendingCommentRowView, {
			rowKey = signalState.key,
			text = signalState.text,
			viewerUsername = commentsListRow.viewerUsername,
			avatarBackgroundStyle = commentsListRow.avatarBackgroundStyle,
			status = signalState.status,
			onRetry = if isOutcomeUnknown then commentsListRow.onRetryPendingSubmission else nil,
			onEdit = if isOutcomeUnknown then commentsListRow.onEditPendingSubmission else nil,
		}),
	})
end

local function LoadMoreItemView(props)
	local signalState = SignalsReact.useSignalState(props.itemSignal)
	local commentsListRow = useCommentsListRow()
	if signalState.type ~= "loadMore" then
		return nil
	end
	return React.createElement(Foundation.View, { tag = tag2 }, {
		Footer = React.createElement(CommentsListFooterView, {
			status = signalState.status,
			onRetry = commentsListRow.onRetryLoadMore,
		}),
	})
end

local function ReadOnlyNoticeItemView(_)
	return React.createElement(Foundation.View, { tag = tag2 }, {
		Notice = React.createElement(CommentsReadOnlyNoticeView),
	})
end

local itemTypes = table.freeze({
	comment = ViewRecycler.createRecyclableView(CommentItemView, v),
	pending = ViewRecycler.createRecyclableView(PendingItemView, v),
	loadMore = ViewRecycler.createRecyclableView(LoadMoreItemView),
	readOnlyNotice = ViewRecycler.createRecyclableView(ReadOnlyNoticeItemView),
})

local function getItemType(p, _: number)
	local itemType = itemTypes[p.type]
	assert(itemType ~= nil, `CommentsListItems: unknown item type "{tostring(p.type)}"`)
	return itemType
end

local function getItemKey(p, _: number)
	return p.key
end

local byStatus = {}
local onlyNotice = {
	type = "readOnlyNotice",
	key = "footer:read-only-notice",
}
table.freeze(onlyNotice)

local function loadMore(status)
	local entry = byStatus[status]
	if entry == nil then
		local v = {
			type = "loadMore",
			key = "footer:load-more",
			status = status,
		}
		table.freeze(v)
		byStatus[status] = v
		return v
	end
	return entry
end

local function readOnlyNotice()
	return onlyNotice
end

return table.freeze({
	getItemType = getItemType,
	getItemKey = getItemKey,
	loadMore = loadMore,
	readOnlyNotice = readOnlyNotice,
})