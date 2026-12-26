local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)
local SignalsReact = require(parent.SignalsReact)

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local SharedFlags = require(parent.SharedFlags)

local View = Foundation.View

local GetMomentsCapabilities = MomentsCommon.Stores.GetMomentsCapabilities
local useSignalBinding = SignalsReact.useSignalBinding
local useSignalState = SignalsReact.useSignalState

local MomentContext = require(script.Parent.Parent.Parent.MomentContext)
local RailItem = require(script.Parent.RailItem)
local ReactionButton = require(script.Parent.ReactionButton)
local ContextualMenu = require(Moments.Components.Feed.ContextualMenu)
local useMomentsSession = require(Moments.Stores.GetMomentsStore.MomentsSessionContext).useMomentsSession
local GetMomentsPreferencesStore = require(Moments.Stores.GetMomentsPreferencesStore)
local useCommentCapabilities = require(Moments.Components.Comments.useCommentCapabilities)
local FFlagMomentsActionRailNarrowWidth = require(Moments.Flags.FFlagMomentsActionRailNarrowWidth)
local FFlagMomentsActionRailSpacing = require(Moments.Flags.FFlagMomentsActionRailSpacing)
local FFlagMomentsCreatorAnalytics = require(Moments.Flags.FFlagMomentsCreatorAnalytics)
local FFlagMomentsOptimisticProfilePending = SharedFlags.FFlagMomentsOptimisticProfilePending
local FFlagMomentsComments = SharedFlags.FFlagMomentsComments
local FFlagMomentsCommentsListCountRefresh = SharedFlags.FFlagMomentsCommentsListCountRefresh
local FFlagMomentsCommentsIxpEnabled = SharedFlags.FFlagMomentsCommentsIxpEnabled
local FFlagMomentsServeEDPVideos = SharedFlags.FFlagMomentsServeEDPVideos
local useConfiguration = require(Moments.Hooks.useConfiguration)
local FeedMuteToggleContainer = require(Moments.Components.FeedMuteToggle.FeedMuteToggleContainer)
local getFeedMuteVariant = require(Moments.Components.FeedMuteToggle.getFeedMuteVariant)
local useShareMoment = require(Moments.Share.useShareMoment)
local useCommentActionImpression = require(script.Parent.useCommentActionImpression)

local ArrowThickToRight = BuilderIcons.Icon.ArrowThickToRight
local SpeechBubbleAlignLeft = BuilderIcons.Icon.SpeechBubbleAlignLeft

local function ActionRail(props)
	local nextOrder = ReactUtils.createNextOrder()

	local moment = MomentContext.useMoment()
	local store = moment.store
	local data = store.getData(false)
	local flag = data.kind == "ad"
	local signalState = useSignalState(GetMomentsCapabilities(false).getIsEngagementMetricsEnabled)

	local signalState2 = useSignalState(GetMomentsCapabilities(false).getCanReactToMoments)

	local shareMoment = useShareMoment(props.moment)

	local animationRatio = moment.animationRatio
	local signalBinding = useSignalBinding(store.getShareCount)
	local signalBinding2
	if FFlagMomentsComments then
		signalBinding2 = useSignalBinding(store.getCommentCount)
	end
	local signalState3
	local getCommentCountIsCapped = store.getCommentCountIsCapped
	if FFlagMomentsComments and FFlagMomentsCommentsListCountRefresh and getCommentCountIsCapped ~= nil then
		signalState3 = useSignalState(getCommentCountIsCapped)
	end

	local isDisabled = useSignalState(store.getIsModerated)
	local isPending = FFlagMomentsOptimisticProfilePending and data.isPending == true
	local isDisabled2 = isDisabled or isPending
	local feedItemId = if props.moment ~= nil and props.moment.recommendationMetadata ~= nil
		then props.moment.recommendationMetadata.feedItemId
		else nil

	local isDisabled3 = isDisabled2 or feedItemId == nil or feedItemId == ""

	local feedMuteVariant = getFeedMuteVariant()
	local isFeedMuteEnabled = useConfiguration("feed_mute_enabled", false) and feedMuteVariant == nil
	local isFeedMuteButtonAnalyticsEnabled = useConfiguration("feed_mute_button_analytics_enabled", false)

	local momentsSession = useMomentsSession()
	local momentsPreferencesStore = GetMomentsPreferencesStore(false)

	local signalState4 = useSignalState(momentsSession.getHideDetails)
	local comments = if props.moment ~= nil then props.moment.comments else nil
	local canRead = useCommentCapabilities().canRead
	local isEdpVideo = FFlagMomentsServeEDPVideos and props.moment ~= nil and props.moment.entityType == "edpVideo"

	local v = canRead
		and not signalState4
		and not flag
		and not isEdpVideo
		and (comments == nil or comments.viewerCanRead)
	if FFlagMomentsComments or FFlagMomentsCommentsIxpEnabled then
		useCommentActionImpression(v and props.moment ~= nil)
	end
	local isMuted = useSignalState(momentsPreferencesStore.getFeedGlobalMute)
	local playbackVolume = React.useMemo(function()
		return {
			isMuted = isMuted,
			toggle = momentsPreferencesStore.toggleFeedGlobalMute,
		}
	end, { isMuted, momentsPreferencesStore.toggleFeedGlobalMute })

	local children = {}

	if signalState2 and not signalState4 and not flag then
		children.React = React.createElement(ReactionButton, {
			animationRatio = animationRatio,
			isDisabled = isDisabled2,
			LayoutOrder = nextOrder(),
		})
	end

	if FFlagMomentsComments and v then
		children.Comment = React.createElement(RailItem, {
			LayoutOrder = nextOrder(),
			slot = SpeechBubbleAlignLeft,
			count = if signalState then signalBinding2 else nil,
			countIsCapped = if FFlagMomentsCommentsListCountRefresh and signalState3 ~= nil
				then signalState3
				else comments ~= nil and comments.countIsCapped == true,
			animationRatio = animationRatio,
			isDisabled = isDisabled2,
			onActivated = function()
				if not isDisabled2 and feedItemId ~= nil and feedItemId ~= "" and props.onOpenComments ~= nil then
					props.onOpenComments()
				end
			end,
			testId = "moments-comment-button",
		})
	end

	if not signalState4 then
		children.Share = React.createElement(RailItem, {
			LayoutOrder = nextOrder(),
			slot = ArrowThickToRight,
			count = if signalState then signalBinding else nil,
			animationRatio = animationRatio,
			isDisabled = isDisabled3,
			onActivated = shareMoment.onShareActivated,
		})
		local MusicButton = require(script.Parent.MusicButton)
		children.Music = React.createElement(MusicButton, {
			LayoutOrder = nextOrder(),
			moment = props.moment,
			animationRatio = animationRatio,
			isDisabled = isDisabled,
		})
	end

	if props.moment ~= nil then
		children.ContextualMenu = React.createElement(ContextualMenu, {
			isFeedMuteEnabled = isFeedMuteEnabled,
			isFeedMuteButtonAnalyticsEnabled = isFeedMuteButtonAnalyticsEnabled,
			isDisabled = isDisabled,
			layoutOrder = nextOrder(),
			moment = props.moment,
			contentType = data.contentType,
			momentStore = if FFlagMomentsCreatorAnalytics then store else nil,
			playbackVolume = playbackVolume,
		})
	end

	if feedMuteVariant == "UnderMore" then
		children.ContextualMenu = React.createElement(View, {
			LayoutOrder = nextOrder(),
			tag = "col align-x-center gap-xsmall auto-xy",
		}, {
			ContextualMenu = children.ContextualMenu,
			FeedMuteToggle = React.createElement(FeedMuteToggleContainer, {
				placement = "UnderMore",
				LayoutOrder = nextOrder(),
			}),
		})
	end

	local tag = FFlagMomentsActionRailSpacing and "col align-x-center gap-large size-1200-0 auto-y"
		or "col size-1200-0 auto-y"

	if FFlagMomentsActionRailNarrowWidth then
		if FFlagMomentsActionRailSpacing then
			tag = "col align-x-center gap-large size-1000-0 auto-y"
		else
			tag = "col align-x-center size-1000-0 auto-y"
		end
	end
	return React.createElement(
		View,
		{
			LayoutOrder = props.LayoutOrder,
			tag = tag,
			testId = (FFlagMomentsActionRailSpacing or FFlagMomentsActionRailNarrowWidth) and "moments-action-rail"
				or nil,
		},
		children
	)
end

return React.memo(ActionRail)