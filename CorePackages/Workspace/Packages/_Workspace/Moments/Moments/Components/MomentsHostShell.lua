local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)

local MomentsSessionContext = require(Moments.Stores.GetMomentsStore.MomentsSessionContext)
local MomentsHostContext = require(Moments.MomentsHostContext)
local createMomentsStore = require(Moments.Stores.GetMomentsStore.createMomentsStore)
local ExperienceDetailsSheet = require(Moments.ExperienceDetailsSheet).ExperienceDetailsSheet
local getExperienceDetailsSheetStore = require(Moments.ExperienceDetailsSheet.Sheet.getExperienceDetailsSheetStore)
local ToastOverlay = require(Moments.Components.ToastOverlay)

local function getPostStatusCardContainer()
	return require(Moments.Components.PostFeedback.PostStatusCard.PostStatusCardContainer)
end
local useIsTopMomentsShell = require(Moments.Hooks.useIsTopMomentsShell)
local FFlagMomentsCreateAvatarPosts = SharedFlags.FFlagMomentsCreateAvatarPosts
local FFlagMomentsOverlaysInTopShellOnly = require(Moments.Flags.FFlagMomentsOverlaysInTopShellOnly)
local FFlagMomentsToastOverlayAboveSheets = require(Moments.Flags.FFlagMomentsToastOverlayAboveSheets)
local FFlagMomentsComments = SharedFlags.FFlagMomentsComments
local FFlagMomentsAvatarLookTryOn = SharedFlags.FFlagMomentsAvatarLookTryOn
local FFlagProfileRenderAvatarMoments = SharedFlags.FFlagProfileRenderAvatarMoments
local FFlagMomentsPostFeedbackResultCards = SharedFlags.FFlagMomentsPostFeedbackResultCards
local Sheet = if FFlagMomentsComments then require(Moments.Components.Comments.Sheet) else nil
local FFlagMomentsCreatorAnalytics = require(Moments.Flags.FFlagMomentsCreatorAnalytics)
local PostInsights = if FFlagMomentsCreatorAnalytics then require(Moments.Components.PostInsights) else nil
local FFlagMomentsEngagementToasts = require(Moments.Flags.FFlagMomentsEngagementToasts)

local activitySubscription =
	if FFlagMomentsEngagementToasts then require(Moments.Engagement.activitySubscription) else nil

local GetNextToastCoordinator =
	if FFlagMomentsEngagementToasts then require(Moments.Engagement.GetNextToastCoordinator) else nil

local EngagementToastPresenter =
	if FFlagMomentsEngagementToasts then require(Moments.Engagement.EngagementToastPresenter) else nil

local function closeSheets(kind: string)
	getExperienceDetailsSheetStore(false).close()
	if Sheet ~= nil then
		local commentsSheetStore = Sheet.getCommentsSheetStore(false)
		if commentsSheetStore.getIsOpen(false) then
			commentsSheetStore.close(kind == "popped" and "unmounted" or "navigation_hidden")
		end
	end
	if PostInsights ~= nil then
		PostInsights.getPostInsightsPageStore(false).close()
	end
end

local function ignoreTopShellChange(_) end

local function MomentsHostShell(props)
	local isTopShell = true
	if FFlagMomentsOverlaysInTopShellOnly or FFlagProfileRenderAvatarMoments or FFlagMomentsToastOverlayAboveSheets then
		isTopShell = useIsTopMomentsShell(if FFlagMomentsOverlaysInTopShellOnly then closeSheets else ignoreTopShellChange)
	end

	local value = React.useMemo(
		function()
			return {
				isTopShell = if FFlagProfileRenderAvatarMoments then isTopShell else nil,
				openProfile = props.openProfile,
				openOwnMoments = props.openOwnMoments,
				openAvatarMomentsCreation =
					if FFlagMomentsCreateAvatarPosts then props.openAvatarMomentsCreation else nil,

				openMomentsFeedReport = props.openMomentsFeedReport,
				openAvatarLookTryOn = if FFlagMomentsAvatarLookTryOn then props.openAvatarLookTryOn else nil,
				openMomentCommentReport = props.openMomentCommentReport,
				openBlockUser = props.openBlockUser,
			}
		end,
		{
			if FFlagProfileRenderAvatarMoments then isTopShell else nil,
			props.openProfile,
			props.openOwnMoments,
			if FFlagMomentsCreateAvatarPosts then props.openAvatarMomentsCreation else nil,
			props.openMomentsFeedReport,
			props.openMomentCommentReport,
			props.openBlockUser,
			if FFlagMomentsAvatarLookTryOn then props.openAvatarLookTryOn else nil,
		}
	)

	if FFlagMomentsEngagementToasts and activitySubscription ~= nil and GetNextToastCoordinator ~= nil then
		local subscribe = activitySubscription.subscribe
		local GetNextToastCoordinator2 = GetNextToastCoordinator

		React.useEffect(function()
			local nextToastCoordinator = GetNextToastCoordinator2(false)
			subscribe({
				onActivityPing = nextToastCoordinator.ping,
				onReconnected = function()
					nextToastCoordinator.request("live")
				end,
			})
		end, {})
	end

	local v = not FFlagMomentsOverlaysInTopShellOnly or isTopShell

	return React.createElement(MomentsSessionContext.MomentsSessionContext.Provider, {
		value = props.sessionStore,
	}, {
		Host = React.createElement(MomentsHostContext.MomentsHostContext.Provider, { value = value }, {
			Content = React.createElement(
				React.Fragment,
				nil,
				props.children,
				if v then React.createElement(ExperienceDetailsSheet) else nil,
				if FFlagMomentsComments and Sheet ~= nil and v then React.createElement(Sheet.CommentsSheetContainer) else nil,
				if FFlagMomentsCreatorAnalytics and PostInsights ~= nil and v then React.createElement(PostInsights.PostInsightsPageContainer) else nil,
				if FFlagMomentsPostFeedbackResultCards and v then React.createElement(getPostStatusCardContainer()) else nil,
				if v then React.createElement(
					ToastOverlay,
					if FFlagMomentsToastOverlayAboveSheets then { isTopShell = isTopShell } else nil
				) else nil,
				if FFlagMomentsEngagementToasts and EngagementToastPresenter ~= nil and v then React.createElement(EngagementToastPresenter) else nil
			),
		}),
	})
end

return MomentsHostShell