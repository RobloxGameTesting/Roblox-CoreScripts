local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local VideoUtils = require(parent.VideoUtils)

local FFlagLuaAppOneByTwoHoverIdleAutoplay = require(parent.SharedFlags).FFlagLuaAppOneByTwoHoverIdleAutoplay

local FFlagLuaAppSduiSuppressVideoDetectorDuringScroll = require(parent.SharedFlags).FFlagLuaAppSduiSuppressVideoDetectorDuringScroll
local FFlagLuaAppSduiFullBleedHero = require(parent.SharedFlags).FFlagLuaAppSduiFullBleedHero

local useTokens = Foundation.Hooks.useTokens

local getSduiComponentWrapper = SduiCoreSystem.getSduiComponentWrapper
local getPlaybackDetectionMethod = VideoUtils.getPlaybackDetectionMethod
local VideoPlaybackDetectionMethod = VideoUtils.VideoPlaybackDetectionMethod
local useTagAsViewportAutoplayCandidate = VideoUtils.useTagAsViewportAutoplayCandidate

local signal = Signals.createSignal(false)

local function SduiVideoThumbnail(props)
	local tokens = useTokens()
	local cornerRadius = props.cornerRadius or tokens.Radius.Medium

	local ref = React.useRef(nil)
	local playbackCandidateRef = props.playbackCandidateRef or ref
	if not FFlagLuaAppOneByTwoHoverIdleAutoplay then
		useTagAsViewportAutoplayCandidate(
			playbackCandidateRef,
			if props.videoPlayer then props.videoPlaybackContext else nil,
			props.videoPlayer ~= nil,
			nil
		)
	end

	local uidRefString = SduiCoreSystem.useUidRefString()
	local videoKey = `SduiVideoThumbnail_{uidRefString.current}`
	if FFlagLuaAppOneByTwoHoverIdleAutoplay then
		local ref2 = React.useRef(videoKey)
		videoKey = ref2.current
	end

	if FFlagLuaAppOneByTwoHoverIdleAutoplay then
		local videoPlaybackContext = if props.videoPlayer then props.videoPlaybackContext else nil
		local hasVideoPlayer = props.videoPlayer ~= nil

		local v

		if props.videoPlayer then
			v = {
				videoKey = videoKey,
				isUserIntentModeAutoplayCandidate =
					if FFlagLuaAppSduiFullBleedHero then props.isUserIntentModeAutoplayCandidate == true else false,
			}
		else
			v = nil
		end

		useTagAsViewportAutoplayCandidate(
			playbackCandidateRef,
			videoPlaybackContext,
			hasVideoPlayer,
			nil,
			nil,
			nil,
			nil,
			v
		)
	end

	local preferredInput = Responsive.usePreferredInput()
	local isPointer = preferredInput == Responsive.Input.Pointer

	local playbackDetectionMethod = getPlaybackDetectionMethod(preferredInput, isPointer)

	local isPlaybackEnabledByClient, setIsPlaybackEnabledByClient = React.useState(false)
	local onPlaybackChange = React.useCallback(function(flag: boolean)
		setIsPlaybackEnabledByClient(flag)
	end, {})

	local videoPlaybackCoordinator =
		if props.videoPlaybackContext then props.videoPlaybackContext.videoPlaybackCoordinator else nil

	local onVideoLoaded = React.useCallback(function(a: number, b: number)
		if videoPlaybackCoordinator and props.videoAnalytics then
			props.videoAnalytics.reportVideoLoad(
				nil,
				videoPlaybackCoordinator.currentPlaybackSessionId,
				a,
				b
			)
		end
	end, { props.videoAnalytics, videoPlaybackCoordinator })

	local onVideoLooped = React.useCallback(function()
		if videoPlaybackCoordinator and props.videoAnalytics and props.videoAnalytics.reportVideoLoop then
			props.videoAnalytics.reportVideoLoop(nil, videoPlaybackCoordinator.currentPlaybackSessionId)
		end
	end, { props.videoAnalytics, videoPlaybackCoordinator })

	local viewportVideoAutoplayController
	if props.videoPlaybackContext then
		viewportVideoAutoplayController = props.videoPlaybackContext.viewportVideoAutoplayController
	end

	local signalState = false
	if FFlagLuaAppSduiSuppressVideoDetectorDuringScroll then
		local getDetectorsUnmounted
		if viewportVideoAutoplayController then
			getDetectorsUnmounted = viewportVideoAutoplayController.getDetectorsUnmounted
		end

		signalState = SignalsReact.useSignalState(getDetectorsUnmounted or signal)
	end

	local mediaContent
	if props.videoPlayer then
		mediaContent = React.createElement(getSduiComponentWrapper(props.videoPlayer), {
			componentConfig = props.videoPlayer,
			sduiContext = props.sduiContext,
			extraLocalProps = {
				defaultLoadingImageComponent = props.imageComponent,
				isPlaybackEnabledByClient = isPlaybackEnabledByClient,
				cornerRadius = cornerRadius,
				onVideoLoaded = onVideoLoaded,
				onVideoLooped = onVideoLooped,
			},
			debugName = "SduiVideoThumbnail.VideoPlayer",
		})
	else
		mediaContent = props.imageComponent
	end

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ref = if props.playbackCandidateRef then nil else ref,
		Size = UDim2.fromScale(1, 1),
	}, {
		MediaContent = mediaContent,
		PlaybackDetector = if props.videoPlayer and (not FFlagLuaAppSduiSuppressVideoDetectorDuringScroll or not signalState)
			then React.createElement(VideoUtils.VideoPlaybackDetector, {
				videoKey = videoKey,
				itemFrameRef = playbackCandidateRef,
				playbackDetectionMethod = playbackDetectionMethod,
				isHoverSupported = isPointer,
				isHovered = props.isHovered,
				isSelected = props.isSelected,
				hasVideoPlaybackUserIntent = if FFlagLuaAppOneByTwoHoverIdleAutoplay and playbackDetectionMethod == VideoPlaybackDetectionMethod.Hover
					then props.isHovered
					else nil,

				autoplay = preferredInput == Responsive.Input.Touch,
				videoPlaybackCoordinator =
					if props.videoPlaybackContext then props.videoPlaybackContext.videoPlaybackCoordinator else nil,

				onPlaybackChange = onPlaybackChange,
				videoAnalytics = props.videoAnalytics,
				videoDwellTimeInSec = props.videoDwellTimeInSec,
				videoVisiblePercent = props.videoVisiblePercent,
				isVideoEligible = props.isVideoEligible,
				onVideoIneligible = props.onVideoIneligible,
				onPlaybackCandidate = props.onPlaybackCandidate,
				viewportVideoAutoplayController = viewportVideoAutoplayController,
			})
			else nil,
	})
end

return SduiVideoThumbnail