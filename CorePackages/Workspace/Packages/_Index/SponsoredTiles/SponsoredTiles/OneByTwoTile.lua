local SponsoredTiles = script:FindFirstAncestor("SponsoredTiles")

local parent = SponsoredTiles.Parent
local GameTile = require(parent.GameTile)
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Responsive = require(parent.Responsive)
local Image = Foundation.Image
local ButtonSize = Foundation.Enums.ButtonSize
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local PlayButton = require(parent.GamePlayButton).PlayButton
local useLocalization = require(parent.Localization).Hooks.useLocalization
local DiscoveryTypes = require(parent.DiscoveryTypes)
local OmniRecommendationsContentType = DiscoveryTypes.OmniRecommendationsContentType
local GameCollectionItemTypes = DiscoveryTypes.GameCollectionItemTypes
local GameHydrationReact = require(parent.GameHydrationReact)
local useNavigation = require(parent.Navigation).useNavigation
local AppPage = require(parent.RobloxAppEnums).AppPage
local RobloxAppHooks = require(parent.RobloxAppHooks)
local useRoactService = RobloxAppHooks.useRoactService
local RoactServiceTags = require(parent.RoactServiceTags)
local RoactNetworking = RoactServiceTags.RoactNetworking
local AppSessionService = RoactServiceTags.AppSessionService
local RobloxAppSessionization = require(parent.RobloxAppSessionization)
local SetGamePlaySession = RobloxAppSessionization.SetGamePlaySession
local SessionType = RobloxAppSessionization.SessionType
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local sponsoredGamesRecordClick = DiscoveryAnalytics.Requests.sponsoredGamesRecordClick
local SponsoredTilesTelemetry = require(parent.SponsoredTilesTelemetry)
local OneByTwoTileTelemetry = SponsoredTilesTelemetry.OneByTwoTileTelemetry
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger
local types = require(SponsoredTiles.types)
local SponsoredFootnoteLabel = require(SponsoredTiles.SponsoredFootnoteLabel)
local openAdClickoutUrl = require(SponsoredTiles.openAdClickoutUrl)

local VideoPlayer = require(parent.VideoPlayer)
local VideoDisplay = VideoPlayer.VideoDisplay
local VideoLoadingState = VideoPlayer.VideoLoadingState

local VideoUtils = require(parent.VideoUtils)
local VideoPlaybackDetector = VideoUtils.VideoPlaybackDetector
local VideoPlaybackDetectionMethod = VideoUtils.VideoPlaybackDetectionMethod
local VideoPlaybackCoordinator = VideoUtils.VideoPlaybackCoordinator
local useTagAsViewportAutoplayCandidate = VideoUtils.useTagAsViewportAutoplayCandidate
local AdsViewportAutoplayCandidateTag = require(script.Parent.AdsViewportAutoplayCandidateTag)
local useTagAsAdsViewportAutoplayCandidate = require(script.Parent.useTagAsAdsViewportAutoplayCandidate)
local getPlaybackDetectionMethod = VideoUtils.getPlaybackDetectionMethod
local useCanDevicePlayVideoPreview = VideoUtils.useCanDevicePlayVideoPreview
local VideoEndReason = VideoUtils.AnalyticsEnums.VideoEndReason

local SponsoredAdViewability = require(parent.SponsoredAdViewability)
local useTagAsSponsoredAdViewabilityCandidate = SponsoredAdViewability.useTagAsSponsoredAdViewabilityCandidate
local ImpressionsTagUtility = require(parent.Impressions).ImpressionsTagUtility

local useIsHoveredTile = GameTile.useIsHoveredTile
local useValidTileBadges = GameTile.useValidTileBadges
local GameTileThumbnailBadges = GameTile.GameTileThumbnailBadges
local HoverTileCoordinator = GameTile.HoverTileCoordinator
local TileVideoBlockingConfig = GameTile.TileVideoBlockingConfig
local getAvailableGameTileOverflowMenuItems = GameTile.getAvailableGameTileOverflowMenuItems
local SpanTileOverflowMenu = require(SponsoredTiles.SpanTileOverflowMenu.SpanTileOverflowMenu)

local AppBlox = require(parent.AppBlox)
local getOverflowMenuSignalStore = AppBlox.getOverflowMenuSignalStore
local useOverflowMenuOpen = AppBlox.useOverflowMenuOpen
local useTriggerFeedback = require(parent.InteractionFeedback).useTriggerFeedback

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppFeatureTileHapticsFix = SharedFlags.FFlagLuaAppFeatureTileHapticsFix
local FIntLuaAppGameTileVideoDwellTimeInSec = SharedFlags.FIntLuaAppGameTileVideoDwellTimeInSec
local FIntLuaAppGameTileVideoVisiblePercent = SharedFlags.FIntLuaAppGameTileVideoVisiblePercent
local FFlagLuaAppGameTileSelectionVideoPlayback = SharedFlags.FFlagLuaAppGameTileSelectionVideoPlayback
local FFlagLuaAppSuppressVideoDetectorDuringScroll = SharedFlags.FFlagLuaAppSuppressVideoDetectorDuringScroll

local FFlagLuaAppSuppressOneByTwoVideoDetectorDuringScroll = SharedFlags.FFlagLuaAppSuppressOneByTwoVideoDetectorDuringScroll
local FFlagLuaAppSduiSponsoredOneByTwoTile = SharedFlags.FFlagLuaAppSduiSponsoredOneByTwoTile
local FFlagLuaAppAdClickoutDeeplink = SharedFlags.FFlagLuaAppAdClickoutDeeplink
local FFlagLuaAppOneByTwoHoverIdleAutoplay = SharedFlags.FFlagLuaAppOneByTwoHoverIdleAutoplay

local FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback = SharedFlags.FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback
local FFlagLuaAppEnableReportExperience = SharedFlags.FFlagLuaAppEnableReportExperience
local FFlagLuaAppEnableOneByTwoTileFunnelTelemetry = SharedFlags.FFlagLuaAppEnableOneByTwoTileFunnelTelemetry
local FFlagLuaAppAllowNoCtaGameOneByTwoTiles = SharedFlags.FFlagLuaAppAllowNoCtaGameOneByTwoTiles
local FFlagLuaAppSponsoredTileFootnoteText = SharedFlags.FFlagLuaAppSponsoredTileFootnoteText

local FFlagLuaAppSponsoredTileBadgeContentPadding = require(SponsoredTiles.Flags.FFlagLuaAppSponsoredTileBadgeContentPadding)
local FFlagLuaAppAdClickoutEvent = require(SponsoredTiles.Flags.FFlagLuaAppAdClickoutEvent)

local defineFastInt = game:DefineFastInt("LuaAppOneByTwoTileLogoWidthPercentLandscape", 40)
local defineFastInt2 = game:DefineFastInt("LuaAppOneByTwoTileLogoWidthPercentSquare", 25)

local defineFastInt3 = game:DefineFastInt("LuaAppOneByTwoTileGradientBottomTransparencyPercent", 25)

local defineFastInt4 = game:DefineFastInt("LuaAppOneByTwoTileGradientTopTransparencyPercent", 100)

local defineFastInt5 = game:DefineFastInt("LuaAppOneByTwoTileGradientBottomHeightPercent", 50)

local v = defineFastInt / 100
local v2 = defineFastInt2 / 100
local text = FFlagLuaAppFeatureTileHapticsFix and "TileLongPress" or "OneByTwoTileLongPress"
local value = defineFastInt3 / 100
local value2 = defineFastInt4 / 100
local v3 = defineFastInt5 / 100

local function getTextOrDefault(kind: string?, name: string?): string? -- 2 equivalent calls inferred from this helper
	if kind == nil or kind == "" then
		return if name ~= nil and name ~= "" then name else nil
	end
	return kind
end

local function OneByTwoTile(props)
	local tokens = useTokens()
	local responsive = Responsive.useResponsive({ Responsive.BreakpointConfig.sizes.Small })
	local isSmall = responsive == Responsive.Keys.Small

	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local hoverKey = props.hoverKey
	local lastInput = Responsive.useLastInput()
	local flag = lastInput ~= Responsive.Input.Touch
	local isHovered = useIsHoveredTile(ref, hoverKey, flag)
	local preferredInput = Responsive.usePreferredInput()

	local isSponsored = props.adId ~= nil and props.adId ~= ""
	local isAdLink = props.contentType == OmniRecommendationsContentType.AdLink
	if isAdLink then
		assert(props.clickoutUrl ~= nil and props.clickoutUrl ~= "", "OneByTwoTile AdLink requires clickoutUrl")
	else
		assert(props.universeId ~= nil and props.universeId ~= "", "OneByTwoTile Game requires universeId")
	end

	local headline = props.headline
	local subtitle = props.subtitle
	local name
	local gameAgeDisplayName
	local gameInfo = GameHydrationReact.useGameInfo(props.universeId or "")
	if gameInfo then
		name = gameInfo.name
		gameAgeDisplayName = gameInfo.gameAgeDisplayName
	end
	if props.contentType == OmniRecommendationsContentType.Game then
		headline = getTextOrDefault(headline, name) -- inferred equivalent call
		subtitle = getTextOrDefault(subtitle, gameAgeDisplayName) -- inferred equivalent call
	end

	local isSelected, setIsSelected = React.useState(false)
	local overflowMenuOpen = useOverflowMenuOpen(hoverKey)
	local triggerFeedback = useTriggerFeedback()
	local ref3 = React.useRef(false)

	local v4
	if props.cellVerticalPadding ~= nil then
		v4 = props.cellVerticalPadding
	elseif props.size ~= nil and props.size.Height.Scale > 1 then
		v4 = props.size.Height.Offset / (props.size.Height.Scale - 1)
	end

	local flag2 = v4 == nil
	local v5 = v4 or tokens.Gap.Large

	React.useEffect(function()
		if flag2 then
			DiscoveryEventErrorLogger.reportError(
				"SponsoredTiles",
				"OneByTwoTile: could not resolve cellVerticalPadding for a 1x2 tile"
			)
		end
	end, { flag2 })

	React.useEffect(function()
		if
			props.alignmentType ~= GameCollectionItemTypes.AlignmentType.LeftPin
			and props.alignmentType ~= GameCollectionItemTypes.AlignmentType.RightPin
		then
			DiscoveryEventErrorLogger.reportError(
				"SponsoredTiles",
				"OneByTwoTile: 1x2 tile is neither left- nor right-pinned",
				{ alignmentType = tostring(props.alignmentType) }
			)
		end
	end, { props.alignmentType })

	if FFlagLuaAppEnableOneByTwoTileFunnelTelemetry then
		React.useEffect(
			function()
				if props.oneByTwoTileFlowId then
					OneByTwoTileTelemetry.logOneByTwoTileRendered({
						oneByTwoTileFlowId = props.oneByTwoTileFlowId,
						recommendationsRequestId = props.recommendationsRequestId,
						topicId = props.topicId,
						contentType = props.contentType,
						adId = props.adId,
						componentType = GameCollectionItemTypes.GameCollectionItemType.OneByTwoTile,
						alignmentType = props.alignmentType,
						isSdui = props.isSdui == true,
					})
				end
			end,
			{
				props.oneByTwoTileFlowId,
				props.recommendationsRequestId,
				props.topicId,
				props.contentType,
				props.adId,
				props.alignmentType,
				props.isSdui,
			}
		)
	end

	local viewportVideoAutoplayController
	local result
	local callback
	if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback then
		if props.videoPlaybackContext then
			viewportVideoAutoplayController = props.videoPlaybackContext.viewportVideoAutoplayController
		else
			viewportVideoAutoplayController = nil
		end

		local userIntentWithSelectiveAutoplay = FFlagLuaAppOneByTwoHoverIdleAutoplay
			and viewportVideoAutoplayController ~= nil
			and viewportVideoAutoplayController:isUserIntentWithSelectiveAutoplay()
		local v6 = if isSponsored then `{hoverKey}|{props.adId}` else hoverKey
		local state, setState = React.useState(nil)
		local v7 = state == v6
			or viewportVideoAutoplayController ~= nil and viewportVideoAutoplayController:hasCompletedAdsPlayback(v6)

		result = React.useMemo(
			function()
				if not viewportVideoAutoplayController or userIntentWithSelectiveAutoplay or v7 then
					return nil
				end

				local adsPlaybackCoordinator = viewportVideoAutoplayController:getAdsPlaybackCoordinator()
				if adsPlaybackCoordinator then
					return adsPlaybackCoordinator
				end

				local videoPlaybackCoordinator = VideoPlaybackCoordinator.new()
				viewportVideoAutoplayController:attachAdsPlaybackCoordinator(
					videoPlaybackCoordinator,
					AdsViewportAutoplayCandidateTag
				)
				return videoPlaybackCoordinator
			end,
			{
				viewportVideoAutoplayController,
				userIntentWithSelectiveAutoplay,
				v7,
			}
		)
		useTagAsAdsViewportAutoplayCandidate(
			ref,
			if result then viewportVideoAutoplayController else nil
		)

		local flag3 = result ~= nil
		callback = React.useCallback(
			function()
				local current = ref.current
				if not flag3 or not viewportVideoAutoplayController or not current then
					return
				end

				viewportVideoAutoplayController:completeAdsPlayback(current, v6)
				setState(v6)
			end,
			{
				flag3,
				viewportVideoAutoplayController,
				v6,
			}
		)
	end

	local videoKey
	if FFlagLuaAppOneByTwoHoverIdleAutoplay and isSponsored then
		videoKey = `{hoverKey}|{props.adId}`
	else
		videoKey = hoverKey
	end

	useTagAsViewportAutoplayCandidate(
		ref,
		if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback and result then nil else props.videoPlaybackContext,
		true,
		nil,
		2,
		v5,
		props.alignmentType,
		if FFlagLuaAppOneByTwoHoverIdleAutoplay then {
			videoKey = videoKey,
			isUserIntentModeAutoplayCandidate = true,
		} else nil
	)

	local ref4 = React.useRef(nil)
	local v6
	if isSponsored then
		v6 = {
			encryptedAdTrackingData = props.adId,
			tileType = GameCollectionItemTypes.GameCollectionItemType.OneByTwoTile,
			mediaType = "video",
			videoPlaybackStateRef = ref4,
			videoSource = `rbxassetid://{props.primaryVideoAssetId}`,
		}
	end
	useTagAsSponsoredAdViewabilityCandidate(ref, v6)

	local videoPlaybackCoordinator = if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback and result then result
		elseif props.videoPlaybackContext then props.videoPlaybackContext.videoPlaybackCoordinator
		else VideoPlaybackCoordinator.default
	if not FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback then
		if FFlagLuaAppOneByTwoHoverIdleAutoplay and props.videoPlaybackContext then
			viewportVideoAutoplayController = props.videoPlaybackContext.viewportVideoAutoplayController
		else
			viewportVideoAutoplayController = nil
		end
	end
	local userIntentWithSelectiveAutoplay = FFlagLuaAppOneByTwoHoverIdleAutoplay
		and flag
		and viewportVideoAutoplayController ~= nil
		and viewportVideoAutoplayController:isUserIntentWithSelectiveAutoplay()

	local availableGameTileOverflowMenuItems = React.useMemo(
		function()
			return getAvailableGameTileOverflowMenuItems({
				isSponsored = isSponsored,
				enableSponsoredFeedback = props.enableSponsoredFeedback,
				enableReportAd = props.enableReportAd,
				enableReportExperience = if FFlagLuaAppEnableReportExperience
					then (if isAdLink then nil else props.enableReportExperience)
					else nil,

				enableExplicitFeedback = if isAdLink then nil else props.enableExplicitFeedback,
			})
		end,
		{
			isSponsored,
			isAdLink,
			props.enableSponsoredFeedback,
			props.enableReportAd,
			if FFlagLuaAppEnableReportExperience then props.enableReportExperience else nil,
			props.enableExplicitFeedback,
		}
	)

	local callback2 = React.useCallback(function()
		ref3.current = false
	end, {})

	local onSelectionGained = props.onSelectionGained
	local callback3 = React.useCallback(function()
		setIsSelected(true)
		if onSelectionGained then
			onSelectionGained()
		end
	end, { onSelectionGained })

	local onSelectionLost = props.onSelectionLost
	local callback4 = React.useCallback(function()
		setIsSelected(false)
		if onSelectionLost then
			onSelectionLost()
		end
	end, { onSelectionLost })

	local callback5 = React.useCallback(
		function()
			local current = ref3.current
			ref3.current = true
			if FFlagLuaAppSduiSponsoredOneByTwoTile and current == false and props.onTouchLongPress then
				props.onTouchLongPress()
			elseif current == false and next(availableGameTileOverflowMenuItems) ~= nil then
				if triggerFeedback and not overflowMenuOpen then
					local v = {
						universeId = tostring(props.universeId or ""),
						sortId = props.topicId,
					}
					triggerFeedback(text, "Press", props.appPage or "Unknown", v)
				end
				getOverflowMenuSignalStore().openMenu(hoverKey)
			end
		end,
		{
			hoverKey,
			props.appPage,
			props.topicId,
			props.universeId,
			triggerFeedback,
			overflowMenuOpen,
			availableGameTileOverflowMenuItems,
			if FFlagLuaAppSduiSponsoredOneByTwoTile then props.onTouchLongPress else nil,
		}
	)

	local ref5 = React.useRef(0)

	local state, setState = React.useState(nil)

	local state2, setState2 = React.useState(VideoLoadingState.Idle)
	local function onLoadingStateChanged(p)
		if p ~= VideoLoadingState.Idle then
			setState2(p)
		end
	end
	local onVideoLoaded = React.useCallback(
		function(duration: number, loadTime: number)
			ref5.current = 0
			OneByTwoTileTelemetry.logOneByTwoTileVideoLoaded(duration, loadTime, props.adId)
			setState({
				duration = duration,
				loadTime = loadTime,
			})
		end,
		{
			setState,
			props.adId,
		}
	)

	local onVideoLooped = React.useCallback(
		function()
			ref5.current = 0
			if props.videoAnalytics then
				props.videoAnalytics.reportVideoLoop(props.index, videoPlaybackCoordinator.currentPlaybackSessionId)
			end
			if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback and callback then
				callback()
			end
		end,
		{
			props.videoAnalytics,
			videoPlaybackCoordinator,
			props.index,
			if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback then callback else nil,
		}
	)

	local callback6
	if FFlagLuaAppOneByTwoHoverIdleAutoplay then
		callback6 = React.useCallback(function()
			local current = ref.current
			if current == nil then
				DiscoveryEventErrorLogger.reportError(
					"SponsoredTiles",
					"OneByTwoTile: tile ref missing when reporting video completion"
				)
				return
			end

			if viewportVideoAutoplayController then
				viewportVideoAutoplayController:onVideoCompleted(current)
			end
		end, { viewportVideoAutoplayController, ref })
	end

	local onVideoProgressChanged = React.useCallback(function(current: number)
		ref5.current = current
	end, {})

	local shouldStartPlayback, setShouldStartPlayback = React.useState(false)
	React.useEffect(
		function()
			if not shouldStartPlayback or state == nil then
				return
			end
			local currentPlaybackSessionId = videoPlaybackCoordinator.currentPlaybackSessionId
			if currentPlaybackSessionId == nil then
				return
			end
			if props.videoAnalytics then
				props.videoAnalytics.reportVideoLoad(
					props.index,
					currentPlaybackSessionId,
					state.duration,
					state.loadTime
				)
				setState(nil)
			end
		end,
		{
			shouldStartPlayback,
			state,
			videoPlaybackCoordinator,
			props.videoAnalytics,
			props.index,
			setState,
		}
	)
	local disablePlayback = props.videoPlaybackContext ~= nil and props.videoPlaybackContext.disablePlayback == true

	local disableDetectors = FFlagLuaAppSuppressVideoDetectorDuringScroll
		and FFlagLuaAppSuppressOneByTwoVideoDetectorDuringScroll
		and props.videoPlaybackContext ~= nil
		and props.videoPlaybackContext.disableDetectors == true
	React.useEffect(function()
		if disablePlayback then
			setShouldStartPlayback(false)
		end
	end, { disablePlayback })

	local isVideoEligible, setIsVideoEligible = React.useState(false)

	local canDevicePlayVideoPreview = useCanDevicePlayVideoPreview(
		TileVideoBlockingConfig,
		props.universeId or "",
		props.pageContext or ""
	)

	local onPlaybackCandidate = React.useCallback(function()
		setIsVideoEligible(canDevicePlayVideoPreview())
	end, { canDevicePlayVideoPreview })
	React.useEffect(onPlaybackCandidate, { onPlaybackCandidate })

	local roactService = useRoactService(RoactNetworking)
	local roactService2 = useRoactService(AppSessionService)
	local navigation = useNavigation()
	local localization = useLocalization({ joinButtonText = "Common.VisitGame.Label.Play" })

	local text2
	if FFlagLuaAppAllowNoCtaGameOneByTwoTiles or isAdLink then
		text2 = props.ctaText
	elseif props.ctaText ~= "" then
		text2 = props.ctaText
	else
		text2 = localization.joinButtonText
	end
	local v7 = isAdLink and props.clickoutUrl ~= nil and props.clickoutUrl ~= "" and text2 ~= ""
	local launchExperienceEventContext = props.launchExperienceEventContext
		or DiscoveryAnalytics.Constants.Context.ExperienceTile

	local callback7 = React.useCallback(function()
		if props.adId then
			sponsoredGamesRecordClick(roactService, props.adId)
		end
	end, { roactService, props.adId })

	local reportExperienceLaunched = React.useCallback(
		function(p: string?)
			if roactService2 then
				SetGamePlaySession(roactService2, SessionType.StructuralIdentifier.GamePlayFromHoverTile, true)
			end

			if isHovered then
				HoverTileCoordinator.default:reset()
			end

			if props.reportExperienceLaunched then
				local v = {
					placeId = props.placeId,
					universeId = props.universeId,
					adId = props.adId,
					tileType = GameCollectionItemTypes.GameCollectionItemType.OneByTwoTile,
					placeIdOverride = props.placeIdOverride,
					launchDataOverride = props.launchDataOverride,
				}
				props.reportExperienceLaunched(
					v,
					props.referralSource,
					"OneByTwoTile",
					launchExperienceEventContext,
					props.index,
					p
				)
			end
		end,
		{
			roactService2,
			props.reportExperienceLaunched,
			props.placeId,
			props.universeId,
			props.adId,
			props.placeIdOverride,
			props.launchDataOverride,
			props.referralSource,
			launchExperienceEventContext,
			props.index,
			isHovered,
		}
	)
	local callback8 = React.useCallback(
		function()
			if ref3.current then
				ref3.current = false
				return
			end

			if isHovered then
				HoverTileCoordinator.default:reset()
			end

			if not isVideoEligible or state2 ~= VideoLoadingState.Loaded then
				return
			end

			OneByTwoTileTelemetry.logOneByTwoTileActivated()
			local current = ref5.current
			videoPlaybackCoordinator:reset(VideoEndReason.TileClicked, nil, props.universeId, nil)
			navigation.navigate(AppPage.FeatureTileAdPlayer, {
				extraProps = {
					videoAssetId = props.primaryVideoAssetId,
					imageAssetId = props.primaryImageAssetId,
					startPlaybackProgress = current,
					attributionThumbnailAssetId = props.attributionThumbnailAssetId,
					videoPlaybackContext = props.videoPlaybackContext,
					title = headline,
					subtitle = subtitle,
					contentType = props.contentType,
					payerName = props.payerName,
					sponsoredUserCohort = props.sponsoredUserCohort,
					adId = props.adId,
					enableReportAd = props.enableReportAd,
					clickoutUrl = props.clickoutUrl,
					ctaText = props.ctaText,
					universeId = props.universeId,
					index = props.index,
					placeId = props.placeId,
					placeIdOverride = props.placeIdOverride,
					launchDataOverride = props.launchDataOverride,
					referralSource = props.referralSource,
					source = GameCollectionItemTypes.GameCollectionItemType.OneByTwoTile,
					launchExperienceEventContext = launchExperienceEventContext,
					reportGameDetailOpened = props.reportGameDetailOpened,
					reportExperienceLaunched = props.reportExperienceLaunched,
					onOpenGameDetails = if FFlagLuaAppSduiSponsoredOneByTwoTile then props.onOpenGameDetails else nil,
					disableGameLaunchSponsoredClickRecording = if FFlagLuaAppSduiSponsoredOneByTwoTile
						then props.disableGameLaunchSponsoredClickRecording
						else nil,
				},
			})
		end,
		{
			isHovered,
			navigation,
			videoPlaybackCoordinator,
			props.universeId,
			props.primaryVideoAssetId,
			props.primaryImageAssetId,
			props.attributionThumbnailAssetId,
			props.videoPlaybackContext,
			headline,
			subtitle,
			props.contentType,
			props.payerName,
			props.sponsoredUserCohort,
			props.adId,
			props.enableReportAd,
			props.clickoutUrl,
			props.ctaText,
			props.placeId,
			props.placeIdOverride,
			props.launchDataOverride,
			props.referralSource,
			launchExperienceEventContext,
			props.index,
			props.reportGameDetailOpened,
			props.reportExperienceLaunched,
			if FFlagLuaAppSduiSponsoredOneByTwoTile then props.onOpenGameDetails else nil,
			if FFlagLuaAppSduiSponsoredOneByTwoTile then props.disableGameLaunchSponsoredClickRecording else nil,
			isVideoEligible,
			state2,
		}
	)

	local onActivated = React.useCallback(
		function()
			OneByTwoTileTelemetry.logOneByTwoTileGameJoinInitiated()
			OneByTwoTileTelemetry.logOneByTwoTileCtaActivated(OneByTwoTileTelemetry.CtaType.GameJoin)
			if FFlagLuaAppSduiSponsoredOneByTwoTile then
				if not props.disableGameLaunchSponsoredClickRecording then
					callback7()
				end
			else
				callback7()
			end
		end,
		{
			callback7,
			if FFlagLuaAppSduiSponsoredOneByTwoTile then props.disableGameLaunchSponsoredClickRecording else nil,
		}
	)

	local callback9 = React.useCallback(
		function()
			if not v7 then
				return
			end

			OneByTwoTileTelemetry.logOneByTwoTileCtaActivated(OneByTwoTileTelemetry.CtaType.Clickout)
			callback7()
			if FFlagLuaAppAdClickoutEvent then
				local adId = props.adId
				if adId ~= nil and adId ~= "" then
					SponsoredTilesTelemetry.Events.adClickout(
						adId,
						GameCollectionItemTypes.GameCollectionItemType.OneByTwoTile,
						props.clickoutUrl
					)
				end
			end
			if FFlagLuaAppAdClickoutDeeplink then
				openAdClickoutUrl(navigation, props.clickoutUrl)
			else
				navigation.navigate(AppPage.GenericWebPage, {
					detail = props.clickoutUrl,
					extraProps = { showDomainAsTitle = true },
				})
			end
		end,
		{
			v7,
			navigation,
			props.clickoutUrl,
			callback7,
			if FFlagLuaAppAdClickoutEvent then props.adId else nil,
		}
	)

	React.useEffect(function()
		ImpressionsTagUtility.AddTag(ref2, props.impressionsTag, props.index)
		return function()
			ImpressionsTagUtility.RemoveTag(ref2, props.impressionsTag, props.index)
		end
	end, { props.impressionsTag, props.index })

	local tileBadgesByPosition = useValidTileBadges(props.universeId or "", props.topicId, props.badgeOverride)

	local logoAspectRatio = tonumber(props.logoAspectRatio)
	local aspectRatio = if logoAspectRatio and logoAspectRatio > 0 then logoAspectRatio else 1
	local xScale = if aspectRatio == 3 then v else v2
	local xOffset, v8, v9, size_, size_500, small, buttonSize, size_2, v10

	if isSmall then
		xOffset = tokens.Padding.Medium
		v8 = tokens.Typography.TitleLarge
		v9 = tokens.Typography.BodySmall
		size_ = tokens.Size.Size_600
		size_500 = tokens.Size.Size_500
		small = tokens.Gap.XXSmall
		buttonSize = ButtonSize.Small
		size_2 = tokens.Size.Size_800
		v10 = tokens.Typography.TitleSmall
	else
		xOffset = tokens.Padding.Large
		v8 = tokens.Typography.HeadingMedium
		v9 = tokens.Typography.BodyMedium
		size_ = tokens.Size.Size_800
		size_500 = tokens.Size.Size_500
		small = tokens.Gap.XSmall
		buttonSize = ButtonSize.Medium
		size_2 = tokens.Size.Size_1000
		v10 = tokens.Typography.TitleMedium
	end

	local v11 = FFlagLuaAppSponsoredTileFootnoteText and props.footnoteText ~= nil and props.footnoteText ~= ""

	local tile = React.createElement("Frame", {
		Size = if FFlagLuaAppSduiSponsoredOneByTwoTile then props.rootSize else nil,
		LayoutOrder = props.index,
		ZIndex = props.zIndex,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ref = ref2,
	}, {
		Container = React.createElement("TextButton", {
			ref = ref,
			Size = props.size or UDim2.fromScale(1, 1),
			BackgroundColor3 = tokens.Color.Surface.Surface_100.Color3,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Text = "",
			AutoButtonColor = false,
			SelectionOrder = props.SelectionOrder,
			[React.Event.Activated] = callback8,
			[React.Event.TouchLongPress] = callback5,
			[React.Event.SelectionGained] = callback3,
			[React.Event.SelectionLost] = callback4,
			[React.Change.GuiState] = callback2,
		}, {
			UICorner = React.createElement("UICorner", {
				CornerRadius = UDim.new(0, tokens.Radius.Medium),
			}),
			Video = React.createElement(VideoDisplay, {
				video = `rbxassetid://{props.primaryVideoAssetId}`,
				thumbnail = `rbxassetid://{props.primaryImageAssetId}`,
				shouldStartPlayback = shouldStartPlayback,
				loadImmediately = isVideoEligible and state2 ~= VideoLoadingState.Failed,
				muted = true,
				looped = not FFlagLuaAppOneByTwoHoverIdleAutoplay or not userIntentWithSelectiveAutoplay or isHovered,

				Size = UDim2.fromScale(1, 1),
				ScaleType = Enum.ScaleType.Crop,
				cornerRadius = tokens.Radius.Medium,
				ZIndex = 0,
				onVideoLoaded = onVideoLoaded,
				onLoadingStateChanged = onLoadingStateChanged,
				onVideoEnded =
					if FFlagLuaAppOneByTwoHoverIdleAutoplay and userIntentWithSelectiveAutoplay then callback6 else nil,

				onVideoLooped = onVideoLooped,
				onVideoProgressChanged = onVideoProgressChanged,
				videoPlaybackStateRef = if isSponsored then ref4 else nil,
			}),
			GradientOverlayBottom = React.createElement("Frame", {
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 0, 1, 0),
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = tokens.Color.Extended.Black.Black_100.Color3,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ZIndex = 1,
			}, {
				UICorner = React.createElement("UICorner", {
					CornerRadius = UDim.new(0, tokens.Radius.Medium),
				}),
				UIGradientBottom = React.createElement("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, value2),
						NumberSequenceKeypoint.new(1 - v3, value2),
						NumberSequenceKeypoint.new(1, value),
					}),
				}),
			}),
			TileBadge = if tileBadgesByPosition
				then React.createElement("Frame", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					ZIndex = 2,
				}, {
					Badge = React.createElement(GameTileThumbnailBadges, {
						tileBadgesByPosition = tileBadgesByPosition,
						padding = if FFlagLuaAppSponsoredTileBadgeContentPadding then xOffset else nil,
					}),
				})
				else nil,

			Logo = if props.logoImageAssetId
				then React.createElement(Image, {
					Image = `rbxassetid://{props.logoImageAssetId}`,
					Position = UDim2.new(1, -tokens.Padding.Medium, 0, tokens.Padding.Medium),
					tag = "anchor-top-right",
					Size = UDim2.new(xScale, 0, 1, 0),
					aspectRatio = aspectRatio,
					ZIndex = 2,
				})
				else nil,

			OverflowMenu = if FFlagLuaAppSduiSponsoredOneByTwoTile and props.renderOverflowMenu
				then props.renderOverflowMenu({
					isHovered = isHovered,
					isSelected = isSelected,
					menuKey = hoverKey,
					parentRef = ref,
				})
				else React.createElement(SpanTileOverflowMenu, {
					hoverKey = hoverKey,
					parentRef = ref,
					zIndex = 4,
					universeId = props.universeId,
					placeId = props.placeId,
					adId = props.adId,
					payerName = props.payerName,
					sponsoredUserCohort = props.sponsoredUserCohort,
					appPage = props.appPage,
					topicId = props.topicId,
					isSponsored = isSponsored,
					contentType = props.contentType,
					setGameHidden = if FFlagLuaAppSduiSponsoredOneByTwoTile
						then props.setGameHidden or function() end
						else props.setGameHidden,
					isHovered = isHovered,
					isSelected = isSelected,
					availableMenuItems = availableGameTileOverflowMenuItems,
				}),
			BottomStack = React.createElement("Frame", {
				Size = UDim2.new(1, -2 * xOffset, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Position = UDim2.new(0, xOffset, 1, -xOffset),
				AnchorPoint = Vector2.new(0, 1),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 2,
			}, {
				UIListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					Padding = UDim.new(0, if v11 then tokens.Gap.Medium else xOffset),
				}),
				TextStack = React.createElement("Frame", {
					LayoutOrder = 1,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
				}, {
					UIPadding = if v11
						then React.createElement("UIPadding", {
							PaddingBottom = UDim.new(0, xOffset - tokens.Gap.Medium),
						})
						else nil,

					UIListLayout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						Padding = UDim.new(0, small),
					}),
					Headline = if headline
						then React.createElement("TextLabel", {
							LayoutOrder = 1,
							Size = UDim2.new(1, 0, 0, 2 * size_),
							BackgroundTransparency = 1,
							Text = headline,
							FontFace = normalizeFontFace(v8.Font),
							LineHeight = v8.LineHeight,
							TextSize = v8.FontSize,
							TextColor3 = tokens.LightMode.ActionOverMedia.Foreground.Color3,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextYAlignment = Enum.TextYAlignment.Bottom,
							TextWrapped = true,
							TextTruncate = Enum.TextTruncate.AtEnd,
						})
						else nil,

					Subtitle = if subtitle
						then React.createElement("TextLabel", {
							LayoutOrder = 2,
							Size = UDim2.new(1, 0, 0, size_500),
							BackgroundTransparency = 1,
							Text = subtitle,
							FontFace = normalizeFontFace(v9.Font),
							LineHeight = v9.LineHeight,
							TextSize = v9.FontSize,
							TextColor3 = tokens.LightMode.ActionOverMedia.Foreground.Color3,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextYAlignment = Enum.TextYAlignment.Top,
							TextWrapped = false,
							TextTruncate = Enum.TextTruncate.AtEnd,
						})
						else nil,
				}),

				CtaButton = if isAdLink then (if v7 then React.createElement("TextButton", {
						LayoutOrder = 2,
						Size = UDim2.fromOffset(0, size_2),
						AutomaticSize = Enum.AutomaticSize.X,
						BackgroundColor3 = tokens.Color.Extended.White.White_20.Color3,
						BackgroundTransparency = tokens.Color.Extended.White.White_20.Transparency,
						BorderSizePixel = 0,
						Text = text2,
						TextColor3 = tokens.LightMode.ActionOverMedia.Foreground.Color3,
						FontFace = normalizeFontFace(v10.Font),
						TextSize = v10.FontSize,
						[React.Event.Activated] = callback9,
					}, {
						UICorner = React.createElement("UICorner", {
							CornerRadius = UDim.new(0, tokens.Radius.Medium),
						}),
						UIPadding = React.createElement("UIPadding", {
							PaddingLeft = UDim.new(0, tokens.Padding.Large),
							PaddingRight = UDim.new(0, tokens.Padding.Large),
						}),
					}) else nil)
					elseif FFlagLuaAppAllowNoCtaGameOneByTwoTiles and text2 == "" then nil
					elseif props.universeId
					then React.createElement(PlayButton, {
						LayoutOrder = 2,
						universeId = props.universeId,
						placeId = if props.placeIdOverride then props.placeIdOverride else props.placeId,
						referralSource = props.referralSource,
						eventContext = launchExperienceEventContext,
						launchSource = "OneByTwoTile",
						playableText = text2,
						hidePlayableIcon = true,
						buttonSize = buttonSize,
						preferSecondaryPlayButton = true,
						onActivated = onActivated,
						reportExperienceLaunched = reportExperienceLaunched,
						experienceJoinData = {
							launchData = props.launchDataOverride,
							tileType = GameCollectionItemTypes.GameCollectionItemType.OneByTwoTile,
							nativeAdData = props.adId,
						},
					})
					else nil,

				FootnoteLabel = if v11
					then React.createElement(SponsoredFootnoteLabel, {
						text = props.footnoteText,
						layoutOrder = 3,
						textXAlignment = Enum.TextXAlignment.Left,
						textColor = tokens.DarkMode.Content.Default.Color3,
					})
					else nil,
			}),
		}),
	})

	local playbackDetectionMethod
	if FFlagLuaAppOneByTwoHoverIdleAutoplay or FFlagLuaAppGameTileSelectionVideoPlayback then
		playbackDetectionMethod = getPlaybackDetectionMethod(preferredInput, flag)
	end

	return React.createElement(React.Fragment, nil, {
		Tile = tile,
		VideoPlaybackDetector = if not (disablePlayback or FFlagLuaAppSuppressVideoDetectorDuringScroll and disableDetectors)
			then React.createElement(VideoPlaybackDetector, {
				videoKey = if FFlagLuaAppOneByTwoHoverIdleAutoplay then videoKey else hoverKey,
				itemIndex = props.index,
				itemFrameRef = ref,
				playbackDetectionMethod = if FFlagLuaAppGameTileSelectionVideoPlayback or FFlagLuaAppOneByTwoHoverIdleAutoplay
					then playbackDetectionMethod
					else nil,

				isHoverSupported = if FFlagLuaAppGameTileSelectionVideoPlayback then nil else flag,
				autoplay = if FFlagLuaAppGameTileSelectionVideoPlayback then nil else true,
				isHovered = isHovered,
				hasVideoPlaybackUserIntent = if FFlagLuaAppOneByTwoHoverIdleAutoplay and playbackDetectionMethod == VideoPlaybackDetectionMethod.Hover
					then isHovered
					else nil,

				onPlaybackChange = setShouldStartPlayback,
				videoAnalytics = props.videoAnalytics,
				videoDwellTimeInSec = FIntLuaAppGameTileVideoDwellTimeInSec,
				videoVisiblePercent = FIntLuaAppGameTileVideoVisiblePercent,
				videoPlaybackCoordinator = videoPlaybackCoordinator,
				viewportVideoAutoplayController = if FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback
					then viewportVideoAutoplayController
					elseif props.videoPlaybackContext then props.videoPlaybackContext.viewportVideoAutoplayController
					else nil,

				isVideoEligible = isVideoEligible,
				onPlaybackCandidate = onPlaybackCandidate,
			})
			else nil,
	})
end

return React.memo(OneByTwoTile)