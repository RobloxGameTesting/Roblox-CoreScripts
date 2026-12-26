local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local SignalsReact = require(parent.SignalsReact)

local ButtonVariant = Foundation.Enums.ButtonVariant
local EventNames = MomentsCommon.Analytics.EventNames
local feedPlaybackSuspension = MomentsCommon.Media.feedPlaybackSuspension
local fireAnalyticsEvent = MomentsCommon.Analytics.fireAnalyticsEvent
local reportModalCovering = MomentsCommon.Media.reportModalCovering
local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useLocalization = Localization.Hooks.useLocalization
local useSignalState = SignalsReact.useSignalState
local useStatusBarHeight = MomentsCommon.Hooks.useStatusBarHeight
local useTokens = Foundation.Hooks.useTokens
local FFlagEnableArgus = SharedFlags.FFlagEnableArgus
local FFlagMomentsPostFeedbackListener = SharedFlags.FFlagMomentsPostFeedbackListener

local PostStatusCardView = require(script.Parent.PostStatusCardView)
local GetPostStatusCardStore = require(Moments.Stores.GetPostStatusCardStore)
local makePostFeedbackEventFields = require(Moments.Analytics.makePostFeedbackEventFields)
local createPostStatusCardStore = require(Moments.Stores.GetPostStatusCardStore.createPostStatusCardStore)
local createRecommendationTelemetry = require(Moments.Components.Feed.createRecommendationTelemetry)
local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local makeRecommendationAttribution = require(Moments.Analytics.makeRecommendationAttribution)
local SignalActionType = require(Moments.Enums.SignalActionType)
local useMomentsSession = require(Moments.Stores.GetMomentsStore.MomentsSessionContext).useMomentsSession
local shareMoment = require(Moments.Share.shareMoment)
local useMomentsTabIsVisible = require(Moments.Hooks.useMomentsTabIsVisible)
local usePostStatusCardMotion = require(script.Parent.usePostStatusCardMotion)
local usePostFeedbackStrings = require(Moments.Components.PostFeedback.usePostFeedbackStrings)
local FFlagMomentsFollowingFeed = require(Moments.Flags.FFlagMomentsFollowingFeed)
local FFlagMomentsComments = SharedFlags.FFlagMomentsComments

local getCommentsSheetStore =
	if FFlagMomentsComments then require(Moments.Components.Comments.Sheet.getCommentsSheetStore) else nil

local FFlagMomentsCreatorAnalytics = require(Moments.Flags.FFlagMomentsCreatorAnalytics)

local getPostInsightsPageStore =
	if FFlagMomentsCreatorAnalytics then require(Moments.Components.PostInsights.getPostInsightsPageStore) else nil

game:DefineFastInt("MomentsPostStatusLiveDismissSeconds", 5)
game:DefineFastInt("MomentsPostStatusFailedDismissSeconds", 5)

local options = {
	shareLinkTitle = "Feature.Moments.Label.ShareLinkTitle",
	linkCopied = "Feature.Moments.Label.LinkCopied",
	linkCopyFailed = "Feature.Moments.Label.LinkCopyFailed",
}

local function isShownCardType(item) -- 1 equivalent call inferred from this helper
	return item.cardType == "Live"
		or item.cardType == "UploadFailed"
		or FFlagMomentsPostFeedbackListener and item.cardType == "Moderated"
end

local function getOldestShownCard(signalState) -- 1 equivalent call inferred from this helper
	for i = #signalState, 1, -1 do
		if isShownCardType(signalState[i]) then -- inferred equivalent call
			return signalState[i]
		end
	end
	return nil
end

local function getShareFeedItemId(oldestShownCard) -- 1 equivalent call inferred from this helper
	local publishedMoment = oldestShownCard.publishedMoment
	if publishedMoment == nil then
		return nil
	end
	local feedItemId = publishedMoment.recommendationMetadata.feedItemId
	return if feedItemId ~= nil and feedItemId ~= "" then feedItemId else nil
end

local function makeMedia(oldestShownCard)
	if FFlagMomentsPostFeedbackListener and oldestShownCard.cardType == "Moderated" then
		return { kind = "moderated" }
	end
	if oldestShownCard.cardType ~= "Live" then
		return { kind = "unavailable" }
	end
	local localContent = oldestShownCard.localContent
	if localContent == nil then
		return { kind = "momentsIcon" }
	end
	local captureType = oldestShownCard.captureType or Enum.CaptureType.Screenshot
	return {
		kind = "thumbnail",
		mediaItem = {
			momentId = oldestShownCard.id,
			content = localContent,
			posterContent = if captureType ~= Enum.CaptureType.Video then localContent else nil,
			captureType = captureType,
		},
	}
end

local function usePostStatusCardViewModel()
	local postStatusCardStore = GetPostStatusCardStore(false)
	local signalState = useSignalState(postStatusCardStore.getCards)
	local momentsTabIsVisible = useMomentsTabIsVisible()

	local signalState2 = useSignalState(reportModalCovering.getCovering)
	local signalState3 = useSignalState(feedPlaybackSuspension.getSuspended)
	local signalState4 = false
	if FFlagMomentsComments and getCommentsSheetStore ~= nil then
		signalState4 = useSignalState(getCommentsSheetStore(false).getIsExpanded)
	end
	local signalState5 = false
	if FFlagMomentsCreatorAnalytics and getPostInsightsPageStore ~= nil then
		signalState5 = useSignalState(getPostInsightsPageStore(false).getIsOpen)
	end
	local postFeedbackStrings = usePostFeedbackStrings()
	local localization = useLocalization(options)
	local tokens = useTokens()
	local statusBarHeight = useStatusBarHeight()
	local deviceInsets = useDeviceInsets()
	local momentsSession = useMomentsSession()

	local recommendationTelemetry = React.useMemo(function()
		if not FFlagEnableArgus then
			return nil
		end
		return createRecommendationTelemetry({ getMomentsSessionId = momentsSession.getMomentsSessionId })
	end, { momentsSession })

	local ref = React.useRef(nil)
	local oldestShownCard = if momentsTabIsVisible and not (signalState2 or signalState3 or signalState4 or signalState5)
		then getOldestShownCard(signalState) -- inferred equivalent call
		else nil
	local id = if oldestShownCard ~= nil then oldestShownCard.id else nil
	local cardType = if oldestShownCard ~= nil then oldestShownCard.cardType else nil
	local postStatusCardMotion = usePostStatusCardMotion(id)
	local hide = postStatusCardMotion.hide

	React.useEffect(function()
		if id == nil then
			return nil
		end
		local dismissSeconds
		if cardType == "Live" then
			dismissSeconds = game:GetFastInt("MomentsPostStatusLiveDismissSeconds")
		else
			dismissSeconds = game:GetFastInt("MomentsPostStatusFailedDismissSeconds")
		end
		local thread = task.delay(dismissSeconds, function()
			ref.current = id
			hide(function()
				postStatusCardStore.dismiss(id)
			end)
		end)
		return function()
			task.cancel(thread)
		end
	end, { postStatusCardStore, id, cardType, hide })

	local ref2 = React.useRef(oldestShownCard)
	ref2.current = oldestShownCard
	React.useEffect(function()
		local current = ref2.current
		if current == nil or not postStatusCardStore.markShown(current.id) then
			return
		end
		local postFeedbackEventFields = makePostFeedbackEventFields(current)
		postFeedbackEventFields.cardType = current.cardType
		fireAnalyticsEvent(EventNames.MomentPostStatusCardShown, postFeedbackEventFields)
	end, { postStatusCardStore, id })

	local media = React.useMemo(function()
		return if oldestShownCard ~= nil then makeMedia(oldestShownCard) else nil
	end, { oldestShownCard })

	if oldestShownCard == nil then
		return nil
	end

	local function close(): boolean -- 2 equivalent calls inferred from this helper
		if ref.current == oldestShownCard.id then
			return false
		end
		ref.current = oldestShownCard.id
		hide(function()
			postStatusCardStore.dismiss(oldestShownCard.id)
		end)
		return true
	end

	local actions = {}
	local shareFeedItemId = getShareFeedItemId(oldestShownCard) -- inferred equivalent call
	local publishedMoment = oldestShownCard.publishedMoment
	if oldestShownCard.cardType == "Live" and publishedMoment ~= nil and shareFeedItemId ~= nil then
		table.insert(actions, {
			text = postFeedbackStrings.share,
			variant = ButtonVariant.SoftEmphasis,
			onActivated = function()
				if not close() then -- inferred equivalent call
					return
				end
				fireAnalyticsEvent(
					EventNames.MomentPostStatusCardShareTapped,
					makePostFeedbackEventFields(oldestShownCard)
				)
				local recommendationAttribution = makeRecommendationAttribution(
					publishedMoment.recommendationMetadata,
					publishedMoment
				)
				shareMoment({
					momentId = publishedMoment.momentId,
					feedItemId = shareFeedItemId,
					feedSessionId = publishedMoment.recommendationMetadata.tracingId,
					description = publishedMoment.metadata.description,
					logAction = if recommendationTelemetry ~= nil and recommendationAttribution ~= nil
						then function(p)
							return recommendationTelemetry.logAction(
								SignalActionType.Share,
								recommendationAttribution,
								p
							)
						end
						else nil,

					strings = {
						linkPreviewTitle = localization.shareLinkTitle,
						linkCopied = localization.linkCopied,
						linkCopyFailed = localization.linkCopyFailed,
					},
				})
			end,
		})
	end
	table.insert(actions, {
		text = postFeedbackStrings.dismiss,
		variant = ButtonVariant.Standard,
		onActivated = function()
			if close() then -- inferred equivalent call
				local postFeedbackEventFields = makePostFeedbackEventFields(oldestShownCard)
				postFeedbackEventFields.cardType = oldestShownCard.cardType
				postFeedbackEventFields.dismissMethod = "button"
				fireAnalyticsEvent(EventNames.MomentPostStatusCardDismissed, postFeedbackEventFields)
			end
		end,
	})

	local isLive = oldestShownCard.cardType == "Live"
	local isModerated = FFlagMomentsPostFeedbackListener and oldestShownCard.cardType == "Moderated"
	return {
		title = if isLive then postFeedbackStrings.liveTitle
			elseif isModerated then postFeedbackStrings.moderatedTitle
			else postFeedbackStrings.failedTitle,
		body = if isLive then postFeedbackStrings.liveBody
			elseif isModerated then postFeedbackStrings.moderatedBody
			else postFeedbackStrings.failedBody,
		media = media,
		actions = actions,
		shown = postStatusCardMotion.shown,

		topInset = statusBarHeight
			+ tokens.Size.Size_1400
			+ (if FFlagMomentsFollowingFeed then tokens.Size.Size_800 else 0)
			+ tokens.Padding.Small,
		leftInset = deviceInsets.left,
		rightInset = deviceInsets.right,
	}
end

return usePostStatusCardViewModel