local LocalizationService = game:GetService("LocalizationService")

local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local UIBlox = require(parent.UIBlox)
local UserProfile = require(parent.DataHydration.UserProfile)

local MomentsGetMomentsCommentsStore = require(parent.DataHydration.MomentsGetMomentsCommentsStore)
local FFlagMomentsEngagementToasts = require(Moments.Flags.FFlagMomentsEngagementToasts)
local GetCommentReactionsStore = require(Moments.Stores.GetCommentReactionsStore)
local useMomentGestures = require(Moments.Components.Feed.Items.Moment.Reactions.useMomentGestures)
local usePreferredInput = require(Moments.Hooks.usePreferredInput)
local CommentLongPressTiming = require(script.Parent.CommentLongPressTiming)
local CommentRowView = require(script.Parent.CommentRowView)
local useCommentActionsMenu = require(script.Parent.useCommentActionsMenu)
local useCommentBodyClamp = require(script.Parent.useCommentBodyClamp)
local useCommentBodyPressFeedback = require(script.Parent.useCommentBodyPressFeedback)
local useCommentBodyToggle = require(script.Parent.useCommentBodyToggle)
local useCommentBodyTranslationFade = require(script.Parent.useCommentBodyTranslationFade)
local useCommentTimestamp = require(script.Parent.useCommentTimestamp)
local CommentRowTypes = require(script.Parent.Parent.CommentRowTypes)
local GetMomentsCapabilities = MomentsCommon.Stores.GetMomentsCapabilities

local FeedbackManagerInjectionContext = UIBlox.Core.Control.FeedbackManagerInjectionContext
local useLocalization = Localization.Hooks.useLocalization

local computed = Signals.createComputed(function(_)
	return nil
end)
local computed2 = Signals.createComputed(function(_)
	return "Ready"
end)
local v = {
	info = computed,
	status = computed2,
}

local function nonEmpty(kind: string?): string? -- 5 equivalent calls inferred from this helper
	return if kind ~= nil and kind ~= "" then kind else nil
end

local function getTranslationToggle(translationState, onToggle) -- 1 equivalent call inferred from this helper
	if translationState == nil or onToggle == nil then
		return nil
	end
	return {
		isShowingTranslation = translationState == "Translated",
		onToggle = onToggle,
	}
end

local function countForEmote(reactions, thumbsUpEmoteId: string?) -- 1 equivalent call inferred from this helper
	if reactions == nil or thumbsUpEmoteId == nil then
		return 0
	end
	for _, count in reactions.counts do
		if count.emoteId == thumbsUpEmoteId then
			return count.count
		end
	end
	return 0
end

local function useCommentRowViewModel(data)
	local cachedComment = React.useMemo(function()
		return MomentsGetMomentsCommentsStore(false).getCachedComment(data.commentId)
	end, { data.commentId })
	local signalState = SignalsReact.useSignalState(cachedComment.data)
	local userId = if signalState ~= nil and signalState.author ~= nil then signalState.author.userId else nil
	local avatarUserId = if userId ~= nil then tonumber(userId) else nil
	if avatarUserId ~= nil and avatarUserId <= 0 then
		avatarUserId = nil
	end

	local result = React.useMemo(function()
		if avatarUserId ~= nil then
			return UserProfile.getAndFetchUserInfo(avatarUserId)
		end
		return v
	end, { avatarUserId })
	local signalState2 = SignalsReact.useSignalState(result.info)
	local signalState3 = SignalsReact.useSignalState(result.status)

	local authorLabel
	if signalState ~= nil and signalState.author ~= nil then
		authorLabel = nonEmpty(signalState.author.username) -- inferred equivalent call
	end
	local v2
	if signalState ~= nil and signalState.author ~= nil then
		v2 = nonEmpty(signalState.author.displayName) -- inferred equivalent call
	end

	local v3 = if signalState2 ~= nil then nonEmpty(signalState2.username) else nil -- inferred equivalent call
	local v4 = if signalState2 ~= nil then nonEmpty(signalState2.displayName) else nil -- inferred equivalent call
	local label = useLocalization({
		label = if userId ~= nil
			then { "Feature.Moments.Label.CommentAuthorFallback", userId = userId }
			else "Feature.Moments.Label.CommentAuthorUnknown",
	}).label
	local nonEmpty2 = nonEmpty(data.viewerUsername) -- inferred equivalent call
	local nonEmpty3 = if signalState ~= nil and signalState.isAuthoredByViewer then nonEmpty2 else nil
	local v5 = authorLabel or nonEmpty3 or v2

	local createdAt
	if data.createdAt ~= "" then
		createdAt = data.createdAt
	elseif signalState ~= nil then
		createdAt = signalState.createdAt
	else
		createdAt = ""
	end
	local metadataLabel = useCommentTimestamp(createdAt)
	local reactions = if signalState ~= nil then signalState.reactions else nil
	local commentReactionsStore = GetCommentReactionsStore(false)
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return commentReactionsStore.getProjection(data.feedItemId, data.commentId, reactions, p)
		end)
	end, { commentReactionsStore, data.feedItemId, data.commentId, reactions or false })
	local signalState4 = SignalsReact.useSignalState(computed)
	local signalState5 = SignalsReact.useSignalState(commentReactionsStore.getCooldownUntilMs)
	local signalStateReactions = signalState4.reactions
	local thumbsUpEmoteId = data.thumbsUpEmoteId
	local showReactionControl = reactions ~= nil and signalStateReactions ~= nil and thumbsUpEmoteId ~= nil
	local emoteId
	if signalStateReactions ~= nil and signalStateReactions.userReaction ~= nil then
		emoteId = signalStateReactions.userReaction.emoteId
	end

	local isReactionSelected = thumbsUpEmoteId ~= nil and emoteId == thumbsUpEmoteId
	local flag = emoteId ~= nil and not isReactionSelected
	local isReactionDisabled = not data.creatorEnabled
		or not data.viewerCanWrite
		or signalState4.restriction ~= nil
		or signalState5 > DateTime.now().UnixTimestampMillis
		or flag

	local countForEmote2 = countForEmote(signalStateReactions, thumbsUpEmoteId) -- inferred equivalent call
	local reactionCountLabel = Localization.abbreviateCount(countForEmote2, LocalizationService.RobloxLocaleId)
		or tostring(countForEmote2)

	local isReactionCountHidden = not SignalsReact.useSignalState(GetMomentsCapabilities(false).getIsEngagementMetricsEnabled)
	local v6 = showReactionControl and not isReactionDisabled and not isReactionSelected

	local onReactionActivated = React.useCallback(
		function()
			if not showReactionControl or isReactionDisabled or reactions == nil or thumbsUpEmoteId == nil then
				return
			end
			data.onToggleReaction(data.commentId, thumbsUpEmoteId, reactions, isReactionSelected)
		end,
		{
			showReactionControl,
			isReactionDisabled,
			reactions,
			thumbsUpEmoteId,
			data.onToggleReaction,
			data.commentId,
			isReactionSelected,
		}
	)
	local onDoubleTap = React.useCallback(
		function()
			if
				not showReactionControl
				or isReactionDisabled
				or isReactionSelected
				or reactions == nil
				or thumbsUpEmoteId == nil
			then
				return
			end
			data.onAddReaction(data.commentId, thumbsUpEmoteId, reactions)
		end,
		{
			showReactionControl,
			isReactionDisabled,
			isReactionSelected,
			reactions,
			thumbsUpEmoteId,
			data.onAddReaction,
			data.commentId,
		}
	)

	local isTouch = usePreferredInput() == Enum.PreferredInput.Touch
	local feedbackManagerInjection = React.useContext(FeedbackManagerInjectionContext)
	local commentActionsMenu = useCommentActionsMenu({
		commentId = data.commentId,
		isAuthoredByViewer = signalState ~= nil and signalState.isAuthoredByViewer,
		authorUserId = if signalState ~= nil and avatarUserId ~= nil then tostring(avatarUserId) else nil,
		onReportComment = data.onReportComment,
		onBlockCommentAuthor = data.onBlockCommentAuthor,
		onDeleteComment = data.onDeleteComment,
	})
	local hasItems = #commentActionsMenu.items > 0
	local v7 = isTouch and hasItems
	local isExpanded = data.isExpanded == true
	local commentBodyClamp = useCommentBodyClamp(data.text, isExpanded)

	local commentBodyToggle = useCommentBodyToggle(
		commentBodyClamp,
		data.onToggleExpanded,
		data.commentId,
		isExpanded,
		v6
	)
	local commentBodyPressFeedback = useCommentBodyPressFeedback(data.commentId, commentBodyToggle.canToggle)

	local bodyTextStyle = useCommentBodyTranslationFade(
		data.commentId,
		data.translationState,
		commentBodyPressFeedback.textStyle
	)
	local isGestureSurfaceActive = v6 or v7 or commentBodyToggle.isActive

	local state, setState = React.useState(nil)
	React.useLayoutEffect(function()
		setState(nil)
	end, { data.commentId })
	local callback = React.useCallback(function()
		setState(data.commentId)
	end, { data.commentId })
	local callback2 = React.useCallback(function()
		setState(nil)
	end, {})
	local openMenu = commentActionsMenu.openMenu
	local callback3 = React.useCallback(function()
		setState(nil)
		feedbackManagerInjection("TileLongPress", "Press")
		openMenu()
	end, { feedbackManagerInjection, openMenu })

	local momentGestures = useMomentGestures(
		isGestureSurfaceActive,
		{
			onTap = commentBodyToggle.onTap,
			onSingleTapConfirmed = commentBodyToggle.onSingleTapConfirmed,
			onDoubleTap = onDoubleTap,
			onLongPress = if v7 then callback3 else nil,
			onLongPressStart = if v7 then callback else nil,
			onLongPressCancel = if v7 then callback2 else nil,
		},
		nil,
		{
			scrollingFrameRef = data.scrollingFrameRef,
			cancelWhenInactive = true,
			cancelOnUserScroll = true,
			longPressThreshold = CommentLongPressTiming.HOLD_SECONDS,
		}
	)
	local state2 = {
		commentId = 0,
		avatarUserId = 0,
		authorLabel = 0,
		isAuthorLoading = 0,
		text = 0,
		bodyText = 0,
		bodyRef = 0,
		bodyMeasureRef = 0,
		onBodyAbsoluteSizeChanged = 0,
		bodyTextStyle = 0,
		metadataLabel = 0,
		avatarBackgroundStyle = 0,
		gestureRef = 0,
		showReactionControl = 0,
		isReactionSelected = 0,
		isReactionDisabled = 0,
		reactionCountLabel = 0,
		isReactionCountHidden = 0,
		onReactionActivated = 0,
		actionsMenu = 0,
		deleteConfirmation = 0,
		translationToggle = 0,
		isPinned = 0,
		isLongPressCharging = 0,
		isGestureSurfaceActive = 0,
		onContentStateChanged = 0,
	}
	state2.commentId = data.commentId
	state2.avatarUserId = avatarUserId
	state2.authorLabel = authorLabel or nonEmpty3 or v3 or v2 or v4 or label

	state2.isAuthorLoading = v5 == nil and signalState2 == nil and signalState3 == "NotReady"
	state2.text = data.text
	state2.bodyText = commentBodyClamp.bodyText
	state2.bodyRef = commentBodyClamp.bodyRef
	state2.bodyMeasureRef = commentBodyClamp.measureRef
	state2.onBodyAbsoluteSizeChanged = commentBodyClamp.onBodyAbsoluteSizeChanged
	state2.bodyTextStyle = bodyTextStyle
	state2.metadataLabel = metadataLabel
	state2.avatarBackgroundStyle = data.avatarBackgroundStyle
	state2.gestureRef = momentGestures.ref
	state2.showReactionControl = showReactionControl
	state2.isReactionSelected = isReactionSelected
	state2.isReactionDisabled = isReactionDisabled
	state2.reactionCountLabel = reactionCountLabel
	state2.isReactionCountHidden = isReactionCountHidden
	state2.onReactionActivated = onReactionActivated
	local actionsMenu

	if hasItems then
		actionsMenu = {
			items = commentActionsMenu.items,
			isOpen = commentActionsMenu.isOpen,
			anchorRef = if isTouch then momentGestures.ref else nil,
			onButtonActivated = commentActionsMenu.toggleMenu,
			onClose = commentActionsMenu.closeMenu,
		}
	else
		actionsMenu = nil
	end

	state2.actionsMenu = actionsMenu

	state2.deleteConfirmation = commentActionsMenu.deleteConfirmation
	state2.translationToggle = getTranslationToggle(data.translationState, data.onToggleTranslation) -- inferred equivalent call
	state2.isPinned = if FFlagMomentsEngagementToasts then data.isPinned else nil
	state2.isLongPressCharging = state == data.commentId and v7
	state2.isGestureSurfaceActive = isGestureSurfaceActive
	state2.onContentStateChanged = commentBodyPressFeedback.onStateChanged
	return state2
end

return useCommentRowViewModel