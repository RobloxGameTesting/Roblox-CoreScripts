local MediaGallery = script:FindFirstAncestor("MediaGallery")
local parent = MediaGallery.Parent

local React = require(parent.React)
local AppCommonLib = require(parent.AppCommonLib)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local VideoUtils = require(parent.VideoUtils)
local VideoPlaybackDetectionMethod = VideoUtils.VideoPlaybackDetectionMethod
local VideoPlaybackCoordinator = VideoUtils.VideoPlaybackCoordinator
local VideoPlaybackDetector = VideoUtils.VideoPlaybackDetector
local VideoPlayer = VideoUtils.VideoPlayer

local FFlagLuaAppMediaGalleryGamepadSupport = require(parent.SharedFlags).FFlagLuaAppMediaGalleryGamepadSupport

local FFlagLuaAppGameTileSelectionVideoPlayback = require(parent.SharedFlags).FFlagLuaAppGameTileSelectionVideoPlayback
local FFlagMediaGalleryVideoVisiblePercent = require(parent.SharedFlags).FFlagMediaGalleryVideoVisiblePercent
local FFlagLuaAppEdpMomentVideo = require(parent.SharedFlags).FFlagLuaAppEdpMomentVideo
local FFlagLuaAppVideoPlayerTrimAndMusic = require(parent.SharedFlags).FFlagLuaAppVideoPlayerTrimAndMusic

local getImageUri = require(MediaGallery.getImageUri)
local MediaGalleryConstants = require(MediaGallery.MediaGalleryConstants)

local FFlagLuaAppVideoLoadFailureFallback = require(parent.SharedFlags).FFlagLuaAppVideoLoadFailureFallback
local FFlagFixNonVisibleEdpVideoPlayback = require(parent.SharedFlags).FFlagFixNonVisibleEdpVideoPlayback

local function MediaGalleryVideoItem(props)
	local tokens = useTokens()

	local video = `rbxassetid://{props.videoId}`
	local imageUri = getImageUri(props.thumbnail or "")
	local videoPlaybackCoordinator = props.videoPlaybackCoordinator or VideoPlaybackCoordinator.default
	local videoAnalytics = props.videoAnalytics
	local flag = props.currentIndex == nil or props.itemIndex == props.currentIndex
	local setIsVideoActive = props.setIsVideoActive
	local cornerRadius = props.cornerRadius or tokens.Radius.Medium
	local isFullscreen = props.isFullscreen

	local videoDwellTimeInSec = (
		props.videoDwellTimeHundredthsSec
		or MediaGalleryConstants.VIDEO_DWELL_TIME_HUNDREDTHS_SEC
	)
		/ 100

	local percent = props.videoVisiblePercent
	if not percent then
		if FFlagMediaGalleryVideoVisiblePercent then
			percent = MediaGalleryConstants.VIDEO_PLAYBACK_VISIBLE_PERCENT
		else
			percent = MediaGalleryConstants.VIDEO_VISIBLE_PERCENT
		end
	end
	local videoKey = `media_gallery_item_{props.itemIndex or "0"}_video_{props.videoId or "0"}{isFullscreen and "_fullscreen" or ""}`

	local toggleVideoPlaybackSignal = if flag then props.toggleVideoPlaybackSignal else nil
	local toggleMuteSignal = if flag then props.toggleMuteSignal else nil
	local onVideoEnded = if flag then props.onVideoEnded else nil
	local onVideoProgressChanged = if flag then props.onVideoProgressChanged else nil
	local onMutedChanged = if flag then props.onMutedChanged else nil

	local onPlayingChanged = if FFlagLuaAppMediaGalleryGamepadSupport and flag then props.onPlayingChanged else nil

	local onVideoReadyChanged
	if FFlagLuaAppMediaGalleryGamepadSupport and flag then
		onVideoReadyChanged = props.onVideoReadyChanged
	end

	local state, onPlaybackChange = React.useState(false)
	local ref = React.useRef(nil)

	React.useEffect(function()
		if flag and setIsVideoActive then
			setIsVideoActive(true)
			return function()
				setIsVideoActive(false)
			end
		end
		return nil
	end, { flag, setIsVideoActive })

	local onVideoLoaded = React.useCallback(
		function(a: number, b: number)
			if videoAnalytics then
				videoAnalytics.reportVideoLoad(
					props.itemIndex,
					videoPlaybackCoordinator.currentPlaybackSessionId,
					a,
					b
				)
			end

			if props.onMediaResolved then
				props.onMediaResolved(true)
			end
		end,
		{
			props.itemIndex,
			props.onMediaResolved,
			videoAnalytics,
			videoPlaybackCoordinator.currentPlaybackSessionId,
		}
	)

	local onMuteButtonActivated = React.useCallback(function(flag: boolean)
		if videoAnalytics and videoAnalytics.reportVideoMute then
			videoAnalytics.reportVideoMute(props.itemIndex, videoPlaybackCoordinator.currentPlaybackSessionId, flag)
		end
	end, { props.itemIndex, videoAnalytics, videoPlaybackCoordinator.currentPlaybackSessionId })

	return React.createElement("Frame", {
		Size = props.Size,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = props.ZIndex,
		ref = ref,
	}, {
		VideoPlayer = React.createElement(VideoPlayer, {
			video = video,
			accessContext = if FFlagLuaAppEdpMomentVideo then props.videoAccessContext else nil,
			trimStartTime = if FFlagLuaAppVideoPlayerTrimAndMusic then props.trimStartTime else nil,
			trimEndTime = if FFlagLuaAppVideoPlayerTrimAndMusic then props.trimEndTime else nil,
			musicAssetId = if FFlagLuaAppVideoPlayerTrimAndMusic then props.musicAssetId else nil,
			musicStartTime = if FFlagLuaAppVideoPlayerTrimAndMusic then props.musicStartTime else nil,
			thumbnail = imageUri,
			shouldStartPlayback = if FFlagFixNonVisibleEdpVideoPlayback
				then state and flag and not props.isMediaGalleryOccluded
				else state,

			muted = props.muted == nil or props.muted,
			looped = props.looped ~= nil and props.looped,
			Size = UDim2.fromScale(1, 1),
			cornerRadius = cornerRadius,
			showMuteButton = true,
			onMuteButtonActivated = onMuteButtonActivated,
			showPlayButton = if props.showPlayButton ~= nil then props.showPlayButton else isFullscreen,
			showProgressBar = if props.showProgressBar ~= nil then props.showProgressBar else isFullscreen,
			videoAnalyticsContext = props.videoAnalyticsContext,
			onVideoLoaded = onVideoLoaded,
			onVideoProgressChanged = onVideoProgressChanged,
			onVideoEnded = onVideoEnded,
			onVideoLoadFailed = if FFlagLuaAppVideoLoadFailureFallback and flag and not props.isMediaGalleryOccluded
				then props.onVideoLoadFailed
				else nil,

			toggleVideoPlaybackSignal = toggleVideoPlaybackSignal,
			toggleMuteSignal = toggleMuteSignal,
			onMutedChanged = onMutedChanged,
			onPlayingChanged = onPlayingChanged,
			onVideoLoadedChanged = onVideoReadyChanged,
		}),
		VideoPlaybackDetector = React.createElement(VideoPlaybackDetector, {
			videoKey = videoKey,
			itemIndex = props.itemIndex,
			itemFrameRef = ref,
			isItemOccluded = props.isMediaGalleryOccluded,
			playbackDetectionMethod = if FFlagLuaAppGameTileSelectionVideoPlayback and (props.autoplay == nil or props.autoplay)
				then VideoPlaybackDetectionMethod.Viewport
				else nil,

			autoplay =
				if FFlagLuaAppGameTileSelectionVideoPlayback then nil else props.autoplay == nil or props.autoplay,
			videoPlaybackCoordinator = videoPlaybackCoordinator,
			onPlaybackChange = onPlaybackChange,
			videoDwellTimeInSec = videoDwellTimeInSec,
			videoVisiblePercent = percent,
			isVideoEligible = true,
			videoAnalytics = videoAnalytics,
		}),

		ItemOverlay = if props.overlay
			then React.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = 5,
			}, { Overlay = props.overlay })
			else nil,

		Attribution = if FFlagLuaAppEdpMomentVideo and props.attributionComponent
			then React.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = 6,
			}, { AttributionContent = props.attributionComponent })
			else nil,
	})
end

return React.memo(MediaGalleryVideoItem)