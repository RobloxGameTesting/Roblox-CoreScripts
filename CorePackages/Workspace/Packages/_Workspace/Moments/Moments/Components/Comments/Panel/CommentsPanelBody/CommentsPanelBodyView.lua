local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local FFlagMomentsCommentsRevealAfterMeasure = require(Moments.Flags.FFlagMomentsCommentsRevealAfterMeasure)
local FFlagMomentsCommentsAttachSheetScroller = require(Moments.Flags.FFlagMomentsCommentsAttachSheetScroller)

local CommentsListContainer = require(Moments.Components.Comments.List.CommentsList.CommentsListContainer)
local CommentsPanelStateView = require(script.Parent.Parent.CommentsPanelStateView)
local CommentsReadOnlyNoticeView = require(script.Parent.Parent.CommentsReadOnlyNoticeView)
local getCommentsPanelState = require(script.Parent.Parent.getCommentsPanelState)
local ScrollingFrameCover = require(script.Parent.ScrollingFrameCover)

local function CommentsPanelBodyView(props)
	local feedItemId = props.feedItemId
	local flag = props.contentState == "list" and feedItemId ~= nil
	local isLoading = props.contentState == "loading"

	local v = FFlagMomentsCommentsAttachSheetScroller and flag

	local v2 = flag and not v
	local text = "Content"
	local element

	if flag then
		text = `List:{feedItemId}:{props.sessionId}`
		if v and props.scrollingFrame == nil then
			element = nil
		else
			element = React.createElement(CommentsListContainer, {
				feedItemId = feedItemId,
				sessionId = props.sessionId,
				isReadOnly = props.isReadOnly,
				scrollingFrame = if FFlagMomentsCommentsAttachSheetScroller then props.scrollingFrame else nil,
				onRevealed = if FFlagMomentsCommentsRevealAfterMeasure then props.onListRevealed else nil,
				actionsFrame = props.actionsFrame,
			})
		end
	else
		element = React.createElement(CommentsPanelStateView, {
			state = props.contentState == "list" and "unavailable" or props.contentState,
			isReadOnly = props.isReadOnly,
			onRetry = if props.canRetryInitial then props.onRetryInitial else nil,
		})
	end

	local revealPlaceholders
	if FFlagMomentsCommentsRevealAfterMeasure and v and not props.isListRevealed then
		if props.scrollingFrame ~= nil then
			revealPlaceholders = React.createElement(ScrollingFrameCover, {
				scrollingFrame = props.scrollingFrame,
				Visible = props.revealPlaceholdersVisible,
				testId = "moments-comments-panel-reveal-placeholders",
			}, {
				Inset = React.createElement(
					Foundation.View,
					{ tag = "size-full padding-x-xlarge" },
					{
						Placeholders = React.createElement(CommentsPanelStateView, { state = "loading" }),
					}
				),
			})
		end
	elseif FFlagMomentsCommentsRevealAfterMeasure and flag and not props.isListRevealed then
		revealPlaceholders = React.createElement(
			Foundation.View,
			{ ZIndex = 2, tag = "size-full bg-surface-100", testId = "moments-comments-panel-reveal-placeholders" },
			{
				Placeholders = React.createElement(CommentsPanelStateView, { state = "loading" }),
			}
		)
	end

	return React.createElement(Foundation.View, {
		tag = {
			["col size-full"] = v2,
			["col size-full-0 auto-y"] = not v2,
		},
		sizeConstraint = if flag
			then nil
			else {
				MinSize = props.stateMinHeight:map(function(y: number)
					return Vector2.new(0, y)
				end),
				MaxSize = nil,
			},
		testId = "moments-comments-panel-body",
	}, {
		Content = React.createElement(Foundation.View, {
			LayoutOrder = 1,
			tag = {
				["size-full"] = v2,
				["size-full-0"] = not v2,
				["auto-y"] = not v2 and not isLoading,
				fill = not flag,
			},
			testId = "moments-comments-panel-content",
		}, {
			[text] = element,
			RevealPlaceholders = revealPlaceholders,
		}),
		ReadOnly = if props.isReadOnly and not flag
			then React.createElement(
				Foundation.View,
				{ LayoutOrder = 2, tag = "size-full-0 auto-y", testId = "moments-comments-panel-read-only" },
				{
					Notice = React.createElement(CommentsReadOnlyNoticeView),
				}
			)
			else nil,
	})
end

return CommentsPanelBodyView