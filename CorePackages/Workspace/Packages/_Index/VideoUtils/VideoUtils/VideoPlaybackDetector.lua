local ExperienceService = game:GetService("ExperienceService")
local AppLifecycleObserverService = game:GetService("AppLifecycleObserverService")
local VideoUtils = script:FindFirstAncestor("VideoUtils")

local parent = VideoUtils.Parent
local AppCommonLib = require(parent.AppCommonLib)
local React = require(parent.React)

local Responsive = require(parent.Responsive)
local useLastInput = Responsive.useLastInput

local FFlagLuaAppOneByTwoHoverIdleAutoplay = require(parent.SharedFlags).FFlagLuaAppOneByTwoHoverIdleAutoplay

local VideoAnalyticsTypes = require(VideoUtils.Analytics.VideoAnalyticsTypes)
local VideoEndReason = require(VideoUtils.Analytics.Enums).VideoEndReason
local VideoPlaybackCoordinator = require(VideoUtils.VideoPlaybackCoordinator)
local VideoHoverPlaybackDetector = require(VideoUtils.VideoHoverPlaybackDetector)
local VideoPlaybackDetectionMethod = require(VideoUtils.VideoPlaybackDetectionMethod)
local VideoSelectionPlaybackDetector = require(VideoUtils.VideoSelectionPlaybackDetector)
local VideoViewportPlaybackDetector = require(VideoUtils.VideoViewportPlaybackDetector)
local ViewportVideoAutoplayController = require(VideoUtils.ViewportVideoAutoplayController)

local FFlagLuaAppEdpMediaGalleryVideoPreview = require(parent.SharedFlags).FFlagLuaAppEdpMediaGalleryVideoPreview

local FFlagLuaAppGameTileSelectionVideoPlayback = require(parent.SharedFlags).FFlagLuaAppGameTileSelectionVideoPlayback

local FFlagLuaAppSuppressVideoDetectorDuringScroll = require(parent.SharedFlags).FFlagLuaAppSuppressVideoDetectorDuringScroll

local FFlagLuaAppSduiSuppressVideoDetectorDuringScroll = require(parent.SharedFlags).FFlagLuaAppSduiSuppressVideoDetectorDuringScroll

local function VideoPlaybackDetector(props)
	local videoPlaybackCoordinator = props.videoPlaybackCoordinator or VideoPlaybackCoordinator.default

	local state, setState = React.useState(false)

	local lastInput
	if FFlagLuaAppEdpMediaGalleryVideoPreview or FFlagLuaAppGameTileSelectionVideoPlayback then
		lastInput = nil
	else
		lastInput = useLastInput()
	end

	local requestVideoPlayback = React.useCallback(
		function(flag: boolean)
			if props.onPlaybackCandidate then
				props.onPlaybackCandidate()
			end

			if props.isVideoEligible then
				videoPlaybackCoordinator:requestPlayback(
					props.videoKey,
					flag,
					props.videoDwellTimeInSec,
					props.itemIndex,
					props.videoAnalytics
				)
			elseif props.onVideoIneligible then
				props.onVideoIneligible(videoPlaybackCoordinator.currentPlaybackSessionId)
			end
		end,
		{
			props.videoKey,
			props.itemIndex,
			props.videoAnalytics,
			props.isVideoEligible,
			props.onVideoIneligible,
			props.onPlaybackCandidate,
			props.videoDwellTimeInSec,
			videoPlaybackCoordinator,
		}
	)

	local cancelVideoPlayback = React.useCallback(
		function(p: string)
			videoPlaybackCoordinator:cancelPlayback(props.videoKey, p, props.itemIndex, props.videoAnalytics)
		end,
		{
			props.videoKey,
			props.itemIndex,
			props.videoAnalytics,
			videoPlaybackCoordinator,
		}
	)

	local suppressDetectorsDuringScroll = if FFlagLuaAppSuppressVideoDetectorDuringScroll or FFlagLuaAppSduiSuppressVideoDetectorDuringScroll
		then props.viewportVideoAutoplayController ~= nil and props.viewportVideoAutoplayController.suppressDetectorsDuringScroll
		else nil

	React.useEffect(
		function()
			local function checkAndUpdateState(videoKey: string?) -- 2 equivalent calls inferred from this helper
				local flag = videoKey == props.videoKey

				if flag ~= state then
					props.onPlaybackChange(flag)
					setState(flag)
				end
			end

			if
				(FFlagLuaAppSuppressVideoDetectorDuringScroll or FFlagLuaAppSduiSuppressVideoDetectorDuringScroll)
				and suppressDetectorsDuringScroll
				and videoPlaybackCoordinator.playingVideoKey ~= props.videoKey
			then
				props.onPlaybackChange(false)
			end

			checkAndUpdateState(videoPlaybackCoordinator.playingVideoKey) -- inferred equivalent call

			local changedConnection = videoPlaybackCoordinator.changed:connect(function(videoKey)
				checkAndUpdateState(videoKey) -- inferred equivalent call
			end)

			return function()
				if changedConnection ~= nil then
					changedConnection:disconnect()
					changedConnection = nil
				end
			end
		end,
		{
			props.videoKey,
			props.onPlaybackChange,
			videoPlaybackCoordinator,
			state,
			if FFlagLuaAppSuppressVideoDetectorDuringScroll or FFlagLuaAppSduiSuppressVideoDetectorDuringScroll then suppressDetectorsDuringScroll else nil,
		}
	)

	React.useEffect(
		function()
			local viewportVideoAutoplayController = props.viewportVideoAutoplayController
			local current = props.itemFrameRef.current

			local onHideConnection = AppLifecycleObserverService.OnHide:Connect(
				function()
					if viewportVideoAutoplayController then
						viewportVideoAutoplayController:reset(VideoEndReason.AppBackgrounded)
					else
						cancelVideoPlayback(VideoEndReason.AppBackgrounded)
					end
				end
			)

			local connection = ExperienceService:RegisterForExperienceJoin(
				function()
					if viewportVideoAutoplayController then
						viewportVideoAutoplayController:reset(VideoEndReason.ExperienceLaunched)
					else
						cancelVideoPlayback(VideoEndReason.ExperienceLaunched)
					end
				end
			)

			return function()
				if viewportVideoAutoplayController and current then
					local isScrolling = (
						FFlagLuaAppSuppressVideoDetectorDuringScroll
						or FFlagLuaAppSduiSuppressVideoDetectorDuringScroll
					)
						and viewportVideoAutoplayController.suppressDetectorsDuringScroll
						and viewportVideoAutoplayController.isScrolling
					if not isScrolling then
						viewportVideoAutoplayController:resetIfActiveInstance(current, VideoEndReason.Unmounted)
					end
				else
					cancelVideoPlayback(VideoEndReason.Unmounted)
				end

				if connection then
					connection:Disconnect()
					connection = nil
				end

				if onHideConnection then
					onHideConnection:Disconnect()
					onHideConnection = nil
				end
			end
		end,
		{
			cancelVideoPlayback,
			props.viewportVideoAutoplayController,
			props.itemFrameRef,
		}
	)

	if FFlagLuaAppOneByTwoHoverIdleAutoplay then
		if props.playbackDetectionMethod == VideoPlaybackDetectionMethod.Hover then
			if
				props.viewportVideoAutoplayController ~= nil
				and props.viewportVideoAutoplayController:isUserIntentWithSelectiveAutoplay()
			then
				return React.createElement(VideoViewportPlaybackDetector, {
					videoKey = props.videoKey,
					videoPlaybackCoordinator = videoPlaybackCoordinator,
					requestVideoPlayback = requestVideoPlayback,
					cancelVideoPlayback = cancelVideoPlayback,
					itemFrameRef = props.itemFrameRef,
					isItemOccluded = props.isItemOccluded,
					videoVisiblePercent = props.videoVisiblePercent,
					viewportVideoAutoplayController = props.viewportVideoAutoplayController,
					hasVideoPlaybackUserIntent = props.hasVideoPlaybackUserIntent,
				})
			end

			return React.createElement(VideoHoverPlaybackDetector, {
				videoPlaybackCoordinator = videoPlaybackCoordinator,
				requestVideoPlayback = requestVideoPlayback,
				cancelVideoPlayback = cancelVideoPlayback,
				isHovered = props.isHovered,
			})
		elseif props.playbackDetectionMethod == VideoPlaybackDetectionMethod.Viewport then
			return React.createElement(VideoViewportPlaybackDetector, {
				videoKey = props.videoKey,
				videoPlaybackCoordinator = videoPlaybackCoordinator,
				requestVideoPlayback = requestVideoPlayback,
				cancelVideoPlayback = cancelVideoPlayback,
				itemFrameRef = props.itemFrameRef,
				isItemOccluded = props.isItemOccluded,
				videoVisiblePercent = props.videoVisiblePercent,
				viewportVideoAutoplayController = props.viewportVideoAutoplayController,
			})
		elseif props.playbackDetectionMethod == VideoPlaybackDetectionMethod.Selection then
			return React.createElement(VideoSelectionPlaybackDetector, {
				requestVideoPlayback = requestVideoPlayback,
				cancelVideoPlayback = cancelVideoPlayback,
				isSelected = props.isSelected,
			})
		end
		if FFlagLuaAppEdpMediaGalleryVideoPreview and props.autoplay or lastInput == Responsive.Input.Touch then
			return React.createElement(VideoViewportPlaybackDetector, {
				videoPlaybackCoordinator = videoPlaybackCoordinator,
				requestVideoPlayback = requestVideoPlayback,
				cancelVideoPlayback = cancelVideoPlayback,
				itemFrameRef = props.itemFrameRef,
				isItemOccluded = props.isItemOccluded,
				videoVisiblePercent = props.videoVisiblePercent,
				viewportVideoAutoplayController = props.viewportVideoAutoplayController,
			})
		end

		return nil
	end

	if FFlagLuaAppGameTileSelectionVideoPlayback then
		if props.playbackDetectionMethod == VideoPlaybackDetectionMethod.Hover then
			return React.createElement(VideoHoverPlaybackDetector, {
				videoPlaybackCoordinator = videoPlaybackCoordinator,
				requestVideoPlayback = requestVideoPlayback,
				cancelVideoPlayback = cancelVideoPlayback,
				isHovered = props.isHovered,
			})
		elseif props.playbackDetectionMethod == VideoPlaybackDetectionMethod.Viewport then
			return React.createElement(VideoViewportPlaybackDetector, {
				videoPlaybackCoordinator = videoPlaybackCoordinator,
				requestVideoPlayback = requestVideoPlayback,
				cancelVideoPlayback = cancelVideoPlayback,
				itemFrameRef = props.itemFrameRef,
				isItemOccluded = props.isItemOccluded,
				videoVisiblePercent = props.videoVisiblePercent,
				viewportVideoAutoplayController = props.viewportVideoAutoplayController,
			})
		elseif props.playbackDetectionMethod == VideoPlaybackDetectionMethod.Selection then
			return React.createElement(VideoSelectionPlaybackDetector, {
				requestVideoPlayback = requestVideoPlayback,
				cancelVideoPlayback = cancelVideoPlayback,
				isSelected = props.isSelected,
			})
		end
	else
		if props.isHoverSupported then
			return React.createElement(VideoHoverPlaybackDetector, {
				videoPlaybackCoordinator = videoPlaybackCoordinator,
				requestVideoPlayback = requestVideoPlayback,
				cancelVideoPlayback = cancelVideoPlayback,
				isHovered = props.isHovered,
			})
		end
		if FFlagLuaAppEdpMediaGalleryVideoPreview and props.autoplay or lastInput == Responsive.Input.Touch then
			return React.createElement(VideoViewportPlaybackDetector, {
				videoPlaybackCoordinator = videoPlaybackCoordinator,
				requestVideoPlayback = requestVideoPlayback,
				cancelVideoPlayback = cancelVideoPlayback,
				itemFrameRef = props.itemFrameRef,
				isItemOccluded = props.isItemOccluded,
				videoVisiblePercent = props.videoVisiblePercent,
				viewportVideoAutoplayController = props.viewportVideoAutoplayController,
			})
		end
	end

	return nil
end

return VideoPlaybackDetector