local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local findAnalyticsFieldInAncestors = SduiCoreSystem.findAnalyticsFieldInAncestors
local VideoUtils = require(parent.VideoUtils)

local FFlagLuaAppHomeMomentVideoFallback = require(parent.SharedFlags).FFlagLuaAppHomeMomentVideoFallback
local FFlagLuaAppVideoPlayerTrimAndMusic = require(parent.SharedFlags).FFlagLuaAppVideoPlayerTrimAndMusic
local FFlagPromptsVideoSheetSupport = require(parent.SharedFlags).FFlagPromptsVideoSheetSupport

local v = { PlayWhenReady = "PlayWhenReady" }

local function resolvePlaybackState(value: string?, flag: boolean?): (boolean?, boolean) -- 6 equivalent calls inferred from this helper
	if flag ~= nil then
		return flag, true
	end

	if (value or "PlayWhenReady") ~= "PlayWhenReady" then
		return false, false
	end

	return true, true
end

local function asString(analyticsFieldInAncestors): string -- 2 equivalent calls inferred from this helper
	return analyticsFieldInAncestors == nil and "" or tostring(analyticsFieldInAncestors)
end

local function normalizeAssetId(videoAssetId: string?): string? -- 2 equivalent calls inferred from this helper
	if videoAssetId == nil or videoAssetId == "" then
		return nil
	end
	if string.find(videoAssetId, "://", 1, true) then
		return videoAssetId
	end
	return `rbxassetid://{videoAssetId}`
end

local function SduiVideoPlayer(props)
	local assetId = normalizeAssetId(props.videoAssetId) -- inferred equivalent call

	local loop = props.loop ~= nil and props.loop
	local muted = props.muted == nil or props.muted
	local v2 = props.disableControls == nil or props.disableControls
	local scaleType = props.scaleType or Enum.ScaleType.Crop
	local v3, v4
	local playbackBehavior = props.playbackBehavior
	local isPlaybackEnabledByClient = props.isPlaybackEnabledByClient
	if isPlaybackEnabledByClient ~= nil then
		v3 = isPlaybackEnabledByClient
		v4 = resolvePlaybackState(nil, true) -- inferred equivalent call
	elseif (playbackBehavior or v.PlayWhenReady) ~= v.PlayWhenReady then
		v3 = resolvePlaybackState(nil, false) -- inferred equivalent call
		v4 = resolvePlaybackState(nil, false) -- inferred equivalent call
	else
		v3, v4 = resolvePlaybackState(nil, true) -- inferred equivalent call
	end

	local props2 = if FFlagPromptsVideoSheetSupport then props else nil
	local shouldStartPlayback
	if FFlagPromptsVideoSheetSupport and props2 ~= nil and props2.exclusivePlaybackEnabled ~= nil then
		shouldStartPlayback = props2.exclusivePlaybackEnabled
	else
		shouldStartPlayback = v3
	end

	local source = asString(findAnalyticsFieldInAncestors("source", props.analyticsContext)) -- inferred equivalent call
	local sourceId = asString(findAnalyticsFieldInAncestors("sourceId", props.analyticsContext)) -- inferred equivalent call
	local videoPlaybackContext = props.sduiContext.videoPlaybackContext

	local videoAnalyticsContext = React.useMemo(function()
		return {
			videoAnalyticsData = {
				source = source,
				sourceId = sourceId,
			},
			getPlaybackSessionId = function()
				if videoPlaybackContext then
					return videoPlaybackContext.videoPlaybackCoordinator.currentPlaybackSessionId
				end
				return nil
			end,
		}
	end, { source, sourceId, videoPlaybackContext })

	local defaultLoadingImageComponent
	if props.loadingImage == nil or props.loadingImage == "" then
		defaultLoadingImageComponent = props.defaultLoadingImageComponent
	end

	React.useEffect(
		function()
			if not assetId then
				props.sduiContext.dependencies.logger.reportError(
					SduiCoreSystem.SduiErrors.SduiErrorType.InvalidProps,
					{
						componentType = SduiCoreSystem.SduiComponentType.VideoPlayer,
						propName = "videoAssetId",
						value = props.videoAssetId or "",
						message = "Missing videoAssetId for video player",
					},
					props.sduiContext.appPage
				)
			end

			if not v4 then
				props.sduiContext.dependencies.logger.reportError(
					SduiCoreSystem.SduiErrors.SduiErrorType.InvalidProps,
					{
						componentType = SduiCoreSystem.SduiComponentType.VideoPlayer,
						propName = "playbackBehavior",
						value = props.playbackBehavior,
						message = "Unsupported playbackBehavior for video player",
					},
					props.sduiContext.appPage
				)
			end

			if source == "" or sourceId == "" then
				props.sduiContext.dependencies.logger.reportError(
					SduiCoreSystem.SduiErrors.SduiErrorType.InvalidProps,
					{
						componentType = SduiCoreSystem.SduiComponentType.VideoPlayer,
						propName = "analyticsData",
						value = "",
						message = "Missing source or sourceId for video player analytics",
					},
					props.sduiContext.appPage
				)
			end
		end,
		{
			v4,
			props.playbackBehavior,
			props.sduiContext,
			props.videoAssetId,
			source,
			sourceId,
			assetId,
		}
	)

	if not assetId then
		return nil
	end

	return React.createElement(VideoUtils.VideoPlayer, {
		video = assetId,
		accessContext = if FFlagLuaAppHomeMomentVideoFallback then props.accessContext else nil,
		trimStartTime = if FFlagLuaAppVideoPlayerTrimAndMusic then props.trimStartTime else nil,
		trimEndTime = if FFlagLuaAppVideoPlayerTrimAndMusic then props.trimEndTime else nil,
		musicAssetId = if FFlagLuaAppVideoPlayerTrimAndMusic then props.musicAssetId else nil,
		musicStartTime = if FFlagLuaAppVideoPlayerTrimAndMusic then props.musicStartTime else nil,
		thumbnail = props.loadingImage,
		thumbnailComponentOverride = defaultLoadingImageComponent,
		shouldStartPlayback = shouldStartPlayback,
		muted = muted,
		looped = loop,
		disableActivation = v2,
		hideCenterPlayButton = v2,
		Size = UDim2.fromScale(1, 1),
		ScaleType = scaleType,
		cornerRadius = props.cornerRadius,
		onVideoLoaded = props.onVideoLoaded,
		onVideoLooped = props.onVideoLooped,
		onExclusiveVideoEnded =
			if FFlagPromptsVideoSheetSupport and props2 ~= nil then props2.onExclusiveVideoEnded else nil,

		onVideoLoadFailed =
			if FFlagPromptsVideoSheetSupport and props2 ~= nil then props2.onExclusiveVideoLoadFailed else nil,

		videoAnalyticsContext = videoAnalyticsContext,
	})
end

local function StandaloneSduiVideoPlayer(props)
	local assetId = normalizeAssetId(props.videoAssetId) -- inferred equivalent call
	local v2 = props.disableControls == nil or props.disableControls
	local playbackBehavior = props.playbackBehavior
	local isPlaybackEnabledByClient = props.isPlaybackEnabledByClient
	local v3
	if isPlaybackEnabledByClient ~= nil then
		v3 = isPlaybackEnabledByClient
	elseif (playbackBehavior or v.PlayWhenReady) ~= v.PlayWhenReady then
		v3 = resolvePlaybackState(nil, false) -- inferred equivalent call
	else
		v3 = resolvePlaybackState(nil, true) -- inferred equivalent call
	end

	local flag = props.loadingImage ~= nil and props.loadingImage ~= "" or props.defaultLoadingImageComponent ~= nil
	local exclusivePlaybackEnabled, onExclusiveVideoLoadFailed = VideoUtils.useExclusiveVideoPlayback(
		v3 and assetId ~= nil,
		props.sduiContext.appPage,
		flag,
		assetId
	)

	local clone = table.clone(props)
	clone.exclusivePlaybackEnabled = exclusivePlaybackEnabled

	clone.onExclusiveVideoEnded = if v2 then onExclusiveVideoLoadFailed else nil
	clone.onExclusiveVideoLoadFailed = onExclusiveVideoLoadFailed

	return React.createElement(SduiVideoPlayer, clone)
end

local function SduiVideoPlayerWithExclusivePlayback(props)
	if props.isPlaybackEnabledByClient == nil then
		return React.createElement(StandaloneSduiVideoPlayer, props)
	end

	return React.createElement(SduiVideoPlayer, props)
end

if FFlagPromptsVideoSheetSupport then
	return SduiVideoPlayerWithExclusivePlayback
end
return SduiVideoPlayer