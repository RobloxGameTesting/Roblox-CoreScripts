local GameTile = script:FindFirstAncestor("GameTile")
local parent = GameTile.Parent

local React = require(parent.React)
local retrievalStatus = require(parent.Http).Enum.RetrievalStatus
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local useIsVideoEligible = require(GameTile.Video.useIsVideoEligible)
local Responsive = require(parent.Responsive)
local usePreferredInput = Responsive.usePreferredInput

local VideoUtils = require(parent.VideoUtils)
local getPlaybackDetectionMethod = VideoUtils.getPlaybackDetectionMethod
local VideoPlaybackDetectionMethod = VideoUtils.VideoPlaybackDetectionMethod
local VideoPlaybackDetector = VideoUtils.VideoPlaybackDetector
local VideoEndReason = VideoUtils.AnalyticsEnums.VideoEndReason
local useCanDevicePlayVideoPreview = VideoUtils.useCanDevicePlayVideoPreview
local TileVideoBlockingConfig = require(GameTile.Video.TileVideoBlockingConfig)

local FetchGamePlayabilityAndProductInfo = require(parent.GameDetailRodux).FetchGamePlayabilityAndProductInfo

local FFlagLuaAppEdpMediaGalleryVideoPreview = require(parent.SharedFlags).FFlagLuaAppEdpMediaGalleryVideoPreview

local FFlagLuaAppUsePrevalidatedVideoGamePlayability = require(parent.SharedFlags).FFlagLuaAppUsePrevalidatedVideoGamePlayability

local FFlagLuaAppGameTileSelectionVideoPlayback = require(parent.SharedFlags).FFlagLuaAppGameTileSelectionVideoPlayback
local FFlagLuaAppOneByTwoHoverIdleAutoplay = require(parent.SharedFlags).FFlagLuaAppOneByTwoHoverIdleAutoplay

local FFlagLuaAppSuppressVideoDetectorDuringScroll = require(parent.SharedFlags).FFlagLuaAppSuppressVideoDetectorDuringScroll

local function GameVideoPlaybackDetector(props)
	local dispatch = useDispatch()
	local roactService = useRoactService(RoactNetworking)

	local result = useSelector(function(p)
		return FetchGamePlayabilityAndProductInfo.GetFetchingStatus(p, props.universeId)
	end)

	local isVideoEligible = useIsVideoEligible(
		props.universeId,
		if FFlagLuaAppUsePrevalidatedVideoGamePlayability then props.hasPrevalidatedVideoGamePlayability else nil
	)

	local state, setState = React.useState(false)
	local ref
	if FFlagLuaAppSuppressVideoDetectorDuringScroll then
		ref = React.useRef(false)
	end

	local canDevicePlayVideoPreview = useCanDevicePlayVideoPreview(
		TileVideoBlockingConfig,
		props.universeId,
		props.pageContext
	)

	local isVideoEligible2 = isVideoEligible and state

	local onVideoIneligible = React.useCallback(
		function(p)
			if FFlagLuaAppSuppressVideoDetectorDuringScroll and isVideoEligible and ref.current then
				return
			end
			if props.videoAnalytics and result == retrievalStatus.Done then
				props.videoAnalytics.reportVideoEnd(
					props.itemIndex,
					VideoEndReason.PlayabilityCheckFailed,
					p,
					-1
				)
			end
		end,
		{
			props.videoAnalytics,
			result,
			if FFlagLuaAppSuppressVideoDetectorDuringScroll then isVideoEligible else nil,
		}
	)

	local onPlaybackCandidate = React.useCallback(
		function()
			if
				(result == retrievalStatus.NotStarted or result == retrievalStatus.Failed)
				and (
					not FFlagLuaAppUsePrevalidatedVideoGamePlayability
					or not props.hasPrevalidatedVideoGamePlayability
				)
			then
				dispatch(FetchGamePlayabilityAndProductInfo.Fetch(roactService, props.universeId))
			end

			local current = canDevicePlayVideoPreview()
			if FFlagLuaAppSuppressVideoDetectorDuringScroll then
				ref.current = current
			end
			setState(current)
		end,
		{
			props.universeId,
			result,
			dispatch,
			roactService,
			canDevicePlayVideoPreview,
			if FFlagLuaAppUsePrevalidatedVideoGamePlayability then props.hasPrevalidatedVideoGamePlayability else nil,
		}
	)

	local playbackDetectionMethod
	if FFlagLuaAppGameTileSelectionVideoPlayback or FFlagLuaAppOneByTwoHoverIdleAutoplay then
		local preferredInput = usePreferredInput()

		playbackDetectionMethod = getPlaybackDetectionMethod(preferredInput, props.isHoverSupported)
	end

	return React.createElement(VideoPlaybackDetector, {
		videoKey = props.videoKey,
		itemIndex = props.itemIndex,
		itemFrameRef = props.tileRef,
		playbackDetectionMethod = if FFlagLuaAppGameTileSelectionVideoPlayback or FFlagLuaAppOneByTwoHoverIdleAutoplay
			then playbackDetectionMethod
			else nil,

		isHoverSupported = if FFlagLuaAppGameTileSelectionVideoPlayback then nil else props.isHoverSupported,
		isHovered = props.isHovered,
		isSelected = if FFlagLuaAppGameTileSelectionVideoPlayback then props.isSelected else nil,
		hasVideoPlaybackUserIntent = if FFlagLuaAppOneByTwoHoverIdleAutoplay and playbackDetectionMethod == VideoPlaybackDetectionMethod.Hover
			then props.isHovered
			else nil,

		autoplay = if FFlagLuaAppGameTileSelectionVideoPlayback then nil
			elseif FFlagLuaAppEdpMediaGalleryVideoPreview then props.autoplay
			else nil,
		videoPlaybackCoordinator =
			if props.videoPlaybackContext then props.videoPlaybackContext.videoPlaybackCoordinator else nil,

		onPlaybackChange = props.onPlaybackChange,
		videoAnalytics = props.videoAnalytics,
		videoDwellTimeInSec = props.videoDwellTimeInSec,
		videoVisiblePercent = props.videoVisiblePercent,
		isVideoEligible = isVideoEligible2,
		onVideoIneligible = onVideoIneligible,
		onPlaybackCandidate = onPlaybackCandidate,
		viewportVideoAutoplayController =
			if props.videoPlaybackContext then props.videoPlaybackContext.viewportVideoAutoplayController else nil,
	})
end

return GameVideoPlaybackDetector