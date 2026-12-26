local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Navigation = require(parent.Navigation)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local RoactUtils = require(parent.RoactUtils)
local MomentsCommon = require(parent.MomentsCommon)
local Moments = require(parent.Moments)
local GenericAbuseReporting = require(parent.GenericAbuseReporting)
local CentralOverlay = require(parent.CentralOverlay)
local OpenGameDetails = require(parent.GameDetail).OpenGameDetails
local useOpenBlockingModal = require(parent.MomentsCommon.useOpenBlockingModal)

local SharedFlags = require(parent.SharedFlags)
local FFlagMomentsOptimisticProfilePending = SharedFlags.FFlagMomentsOptimisticProfilePending
local FFlagEnableMomentsCommentReporting = SharedFlags.FFlagEnableMomentsCommentReporting
local FFlagEnableMomentsCommentBlocking = SharedFlags.FFlagEnableMomentsCommentBlocking
local FFlagAbuseReportSubmissionTargetV4 = SharedFlags.FFlagAbuseReportSubmissionTargetV4
local FFlagMomentsServeEDPVideos = SharedFlags.FFlagMomentsServeEDPVideos
local FFlagAbuseReportAttributes = SharedFlags.FFlagAbuseReportAttributes
local FFlagProfileRenderAvatarMoments = SharedFlags.FFlagProfileRenderAvatarMoments
local FFlagProfileMomentsFeedAboveSplitPane = SharedFlags.FFlagProfileMomentsFeedAboveSplitPane

local splitPaneStore = if FFlagProfileMomentsFeedAboveSplitPane then require(parent.SplitPane).SplitPaneStore else nil

local useSignalState = require(parent.SignalsReact).useSignalState

local View = Foundation.View

local useScreenSize = RobloxAppHooks.useScreenSize
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local AbuseVector = GenericAbuseReporting.Enums.AbuseVector
local OpenDynamicAbuseReport = GenericAbuseReporting.Thunks.OpenDynamicAbuseReport
local CloseCentralOverlay = CentralOverlay.Thunks.CloseCentralOverlay
local fireAnalyticsEvent = MomentsCommon.Analytics.fireAnalyticsEvent
local EventNames = MomentsCommon.Analytics.EventNames

local useNavigation = Navigation.useNavigation
local reportEdpVideo = Moments.reportEdpVideo

local MomentsImmersivePresentation = Moments.MomentsImmersivePresentation
local ImmersiveFeedKind = Moments.Constants.ImmersiveFeedKind

local reportMoment = Moments.reportMoment

local function MomentsFeedPageImmersive()
	local navigation = useNavigation()
	local param = navigation.getParam("extraProps")

	local targetUserId = if param and param.targetUserId then param.targetUserId else 0
	local initialIndex = if param and param.initialIndex then param.initialIndex else 1
	local initialMomentId
	if FFlagMomentsOptimisticProfilePending and param ~= nil then
		initialMomentId = param.initialMomentId
	end

	local onBack = React.useCallback(function()
		fireAnalyticsEvent(EventNames.ProfileClosePressed, { userId = tostring(targetUserId) })
		navigation.goBack()
	end, { navigation.goBack, targetUserId })

	local dispatch = useDispatch()
	local openMomentsFeedReport = React.useCallback(function(data)
		if FFlagMomentsServeEDPVideos and data.isEdpVideo then
			local flag = false
			local function openEdpVideoIpReportDialog(_)
				flag = true
				data.onClose()
				dispatch(CloseCentralOverlay())
				if data.onEdpVideoIpReport then
					data.onEdpVideoIpReport(function()
						dispatch(OpenGameDetails(data.universeId, navigation, {
							mountAsFullView = true,
							showBackButton = true,
						}))
					end)
				end
				return {}
			end
			dispatch(OpenDynamicAbuseReport({
				abuseVector = AbuseVector.MomentsFeed,
				targetId = if FFlagAbuseReportAttributes then nil else data.feedItemId,
				attributes = if FFlagAbuseReportAttributes
					then {
						targetId = data.feedItemId,
						isEdpVideo = true,
					}
					else nil,

				analyticsTargetId = if FFlagAbuseReportAttributes then data.feedItemId else nil,
				onSubmit = function()
					if flag then
						return
					end
					data.onSubmit()
				end,
				onClose = function()
					data.onClose()
					dispatch(CloseCentralOverlay())
				end,
				clientActionHandlers = {
					["moments-edp-video"] = reportEdpVideo,
					["moments-edp-video-ip"] = openEdpVideoIpReportDialog,
				},
			}))
			return
		end

		local flag = false
		local function submitMomentsIp(_)
			flag = true

			local function showConfirmation(reportCode: string?) -- 2 equivalent calls inferred from this helper
				data.onClose()
				dispatch(CloseCentralOverlay())
				if data.onIpReportCode then
					data.onIpReportCode(reportCode)
				end
			end
			return reportMoment(data.feedItemId, "IntellectualProperty"):andThen(function(p)
				showConfirmation(p.reportCode) -- inferred equivalent call
				return p
			end, function()
				showConfirmation(nil) -- inferred equivalent call
			end)
		end
		dispatch(OpenDynamicAbuseReport({
			abuseVector = AbuseVector.MomentsFeed,
			targetId = data.feedItemId,
			onSubmit = function()
				if flag then
					return
				end
				data.onSubmit()
			end,
			onClose = function()
				data.onClose()
				dispatch(CloseCentralOverlay())
			end,
			onCustomSubmit = if not FFlagAbuseReportSubmissionTargetV4
				then function(p)
					if p.endpoint ~= "moments-ip" then
						return nil
					end
					return submitMomentsIp(p)
				end
				else nil,

			clientActionHandlers =
				if FFlagAbuseReportSubmissionTargetV4 then { ["moments-ip"] = submitMomentsIp } else nil,
		}))
	end, { dispatch, if FFlagMomentsServeEDPVideos then navigation else false })

	local openMomentCommentReport
	if FFlagEnableMomentsCommentReporting then
		openMomentCommentReport = React.useCallback(function(data)
			local attributes = {
				targetId = data.commentId,
				channelId = data.channelId,
				reportedUserId = data.reportedUserId,
			}
			dispatch(OpenDynamicAbuseReport({
				abuseVector = AbuseVector.MomentComment,
				attributes = attributes,
				analyticsTargetId = data.commentId,
				onClose = function()
					dispatch(CloseCentralOverlay())
				end,
			}))
		end, { dispatch })
	end

	local openBlockUser
	if FFlagEnableMomentsCommentBlocking then
		openBlockUser = useOpenBlockingModal(navigation)
	end

	local screenSize = useScreenSize()

	local signalState
	if FFlagProfileMomentsFeedAboveSplitPane then
		signalState = useSignalState(splitPaneStore.getStore().getIsSplitPaneActive)
	else
		signalState = false
	end

	return React.createElement(View, {
		Size = if signalState then UDim2.fromScale(1, 1) else UDim2.fromOffset(screenSize.X, screenSize.Y),
		backgroundStyle = if FFlagProfileRenderAvatarMoments then { Transparency = 1 } else nil,

		tag = {
			["bg-surface-0"] = not FFlagProfileRenderAvatarMoments,
		},
	}, {
		Presentation = React.createElement(MomentsImmersivePresentation, {
			feedKind = ImmersiveFeedKind.User,
			targetUserId = targetUserId,
			initialIndex = initialIndex,
			initialMomentId = initialMomentId,
			onBack = onBack,
			sessionSource = "profile",
			openMomentsFeedReport = openMomentsFeedReport,
			openMomentCommentReport = openMomentCommentReport,
			openBlockUser = openBlockUser,
		}),
	})
end

return MomentsFeedPageImmersive