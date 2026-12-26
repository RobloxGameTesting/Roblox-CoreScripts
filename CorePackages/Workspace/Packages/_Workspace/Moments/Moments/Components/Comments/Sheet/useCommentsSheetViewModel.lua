local LocalizationService = game:GetService("LocalizationService")
local UserInputService = game:GetService("UserInputService")

local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local MomentsGetMomentsCommentsStore = require(parent.DataHydration.MomentsGetMomentsCommentsStore)

local CommentsComposerContainer = require(Moments.Components.Comments.Composer.CommentsComposerContainer)

local CommentsPanelBodyContainer = require(Moments.Components.Comments.Panel.CommentsPanelBody.CommentsPanelBodyContainer)
local GetCommentCollectionStore = require(Moments.Components.Comments.GetCommentCollectionStore)
local getCommentsPanelState = require(Moments.Components.Comments.Panel.getCommentsPanelState)
local SheetShim = require(Moments.Components.SheetShim)
local useCommentCapabilities = require(Moments.Components.Comments.useCommentCapabilities)
local FFlagMomentsCommentsAttachSheetScroller = require(Moments.Flags.FFlagMomentsCommentsAttachSheetScroller)
local FFlagMomentsCommentsTitleLoadedCountFloor = require(Moments.Flags.FFlagMomentsCommentsTitleLoadedCountFloor)
local CommentsSheetView = require(script.Parent.CommentsSheetView)
local getCommentsSheetStore = require(script.Parent.getCommentsSheetStore)
local getCommentsVideoLift = require(script.Parent.getCommentsVideoLift)
local useSheetContentScrollingFrame = require(script.Parent.useSheetContentScrollingFrame)

local useLocalization = Localization.Hooks.useLocalization

local function useCommentsSheetViewModel()
	local commentsSheetStore = getCommentsSheetStore(false)
	local isOpen = SignalsReact.useSignalState(commentsSheetStore.getIsOpen)
	local feedItemId = SignalsReact.useSignalState(commentsSheetStore.getFeedItemId)
	local sessionId = SignalsReact.useSignalState(commentsSheetStore.getOpenSessionId)
	local momentsGetMomentsCommentsStore = MomentsGetMomentsCommentsStore(false)
	local cachedMomentComments = React.useMemo(function()
		return momentsGetMomentsCommentsStore.getCachedMomentComments(feedItemId or "")
	end, { momentsGetMomentsCommentsStore, feedItemId })
	local comments = SignalsReact.useSignalState(cachedMomentComments.data)
	local commentCapabilities = useCommentCapabilities()

	local close = commentsSheetStore.close
	React.useEffect(function()
		if isOpen and not commentCapabilities.canRead then
			close()
		end
	end, { isOpen, commentCapabilities.canRead, close })
	local ref = React.useRef(nil)
	local actionsFrame, setActionsFrame = React.useState(nil)
	local commentCollectionStore = GetCommentCollectionStore(false)
	local feedItemId2 = feedItemId or ""
	local state = React.useMemo(function()
		return commentCollectionStore.getState(feedItemId2)
	end, { commentCollectionStore, feedItemId2 })
	local signalState = SignalsReact.useSignalState(state)
	local v = if signalState.pendingSubmission ~= nil then 1 else 0
	local v2
	if signalState.initialLoadStatus == "Success" and not signalState.hasMore then
		v2 = math.max(0, #signalState.orderedCommentIds - v)
	end

	local v3 = if comments ~= nil and comments.count ~= nil then comments.count else v2
	local countIsCapped = false
	if FFlagMomentsCommentsTitleLoadedCountFloor then
		countIsCapped = comments ~= nil and comments.countIsCapped == true

		if v3 ~= nil and v2 ~= nil and v3 < v2 then
			v3 = v2
			countIsCapped = false
		end
	end
	local count
	if v3 ~= nil then
		count = Localization.abbreviateCount(v3, LocalizationService.RobloxLocaleId)
	end

	local commentsPanelState = getCommentsPanelState(comments, signalState)
	local isListDisplayed = commentsPanelState.contentState == "list" and feedItemId ~= nil
	local scrollingFrame
	local onScrollingFrameChanged
	if FFlagMomentsCommentsAttachSheetScroller then
		scrollingFrame, onScrollingFrameChanged = useSheetContentScrollingFrame(isListDisplayed)
	end

	local countIsCapped2
	if FFlagMomentsCommentsTitleLoadedCountFloor then
		countIsCapped2 = countIsCapped
	else
		countIsCapped2 = comments ~= nil and comments.countIsCapped
	end
	local title = "Feature.Moments.Title.Comments"
	if v3 ~= nil and v3 > 0 and count ~= nil then
		title = {
			countIsCapped2 and "Feature.Moments.Title.CommentsWithCappedCount"
				or "Feature.Moments.Title.CommentsWithCount",
			count = count,
		}
	end
	local title2 = useLocalization({ title = title }).title
	local canCompose = isOpen
		and feedItemId ~= nil
		and feedItemId ~= ""
		and commentCapabilities.canRead
		and commentCapabilities.canWrite
		and commentsPanelState.canCompose
	local setSnapPointIndex = commentsSheetStore.setSnapPointIndex
	local onSnapPointChanged = React.useCallback(function(_: number, snapPointIndex: number)
		setSnapPointIndex(snapPointIndex)
	end, { setSnapPointIndex })

	local overlay = Foundation.Hooks.useOverlay()
	local getVideoLift = commentsSheetStore.getVideoLift
	local setVideoLift = commentsSheetStore.setVideoLift
	local onContentInsetChanged = React.useCallback(function(p)
		if overlay == nil then
			setVideoLift(nil)
			return
		end
		setVideoLift(getCommentsVideoLift({
			sheetInset = p.bottom,
			overlayTop = overlay.AbsolutePosition.Y,
			overlayHeight = overlay.AbsoluteSize.Y,
			isKeyboardVisible = UserInputService.OnScreenKeyboardVisible,
		}, getVideoLift(false)))
	end, { overlay, getVideoLift, setVideoLift })

	React.useEffect(function()
		return function()
			setVideoLift(nil)
		end
	end, { setVideoLift })

	return {
		isOpen = isOpen,
		title = title2,
		onClose = commentsSheetStore.close,
		onSnapPointChanged = onSnapPointChanged,
		onContentInsetChanged = onContentInsetChanged,
		isListDisplayed = isListDisplayed,
		scrollingFrameRef = ref,
		onScrollingFrameChanged = onScrollingFrameChanged,
		actionsRef = setActionsFrame,
		panelBodyProps = {
			isOpen = isOpen,
			feedItemId = feedItemId,
			comments = comments,
			panelState = commentsPanelState,
			sessionId = sessionId,
			scrollingFrameRef = ref,
			scrollingFrame = scrollingFrame,
			actionsFrame = actionsFrame,
			onClose = commentsSheetStore.close,
		},
		composerProps = if canCompose
			then {
				feedItemId = feedItemId,
				sessionId = sessionId,
			}
			else nil,
	}
end

return useCommentsSheetViewModel