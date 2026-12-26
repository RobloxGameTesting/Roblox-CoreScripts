local RunService = game:GetService("RunService")

local VideoUtils = script:FindFirstAncestor("VideoUtils")
local parent = VideoUtils.Parent

local LoggingProtocol = require(parent.LoggingProtocol)
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local AppCommonLib = require(parent.AppCommonLib)
local LoadableVideoFrame = require(script.Parent.LoadableVideoFrame)
local RoundIconButton = require(script.Parent.RoundIconButton)
local VideoActions = require(script.Parent.Analytics.Enums).VideoActions
local VideoAnalyticsTypes = require(script.Parent.Analytics.VideoAnalyticsTypes)
local VideoLogger = require(script.Parent.Analytics.VideoLogger)
local VideoPlayerBottomOverlay = require(script.Parent.VideoPlayerBottomOverlay)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local reportWarning = require(parent.DiscoveryAnalytics).Points.reportWarning
local getVideoEdits = require(script.Parent.getVideoEdits)

local FFlagLuaAppEdpMediaGalleryAutoAdvance = require(parent.SharedFlags).FFlagLuaAppEdpMediaGalleryAutoAdvance
local FFlagLuaAppEdpMediaGalleryFullScreen = require(parent.SharedFlags).FFlagLuaAppEdpMediaGalleryFullScreen
local FFlagLuaAppVideoTileDisableActivation = require(parent.SharedFlags).FFlagLuaAppVideoTileDisableActivation
local FFlagLuaAppVideoTileHideCenterPlayButton = require(parent.SharedFlags).FFlagLuaAppVideoTileHideCenterPlayButton
local FFlagLuaAppEdpConsoleMediaGalleryVideo = require(parent.SharedFlags).FFlagLuaAppEdpConsoleMediaGalleryVideo
local FFlagLuaAppMediaGalleryGamepadSupport = require(parent.SharedFlags).FFlagLuaAppMediaGalleryGamepadSupport
local FFlagLuaAppEnableNxMRoduxApportioning = require(parent.SharedFlags).FFlagLuaAppEnableNxMRoduxApportioning
local FFlagLuaAppHomeMomentVideoFallback = require(parent.SharedFlags).FFlagLuaAppHomeMomentVideoFallback
local FFlagLuaAppVideoLoadFailureFallback = require(parent.SharedFlags).FFlagLuaAppVideoLoadFailureFallback
local FFlagLuaAppVideoPlayerTrimAndMusic = require(parent.SharedFlags).FFlagLuaAppVideoPlayerTrimAndMusic
local FFlagPromptsVideoSheetSupport = require(parent.SharedFlags).FFlagPromptsVideoSheetSupport

local defineFastInt = game:DefineFastInt("VideoPlayerPlaybackEndThresholdInMs", 100)

local v = defineFastInt / 1000

local function VideoPlayer(props)
	local v2
	local v3
	if FFlagLuaAppVideoPlayerTrimAndMusic then
		v2, v3 = React.useMemo(function()
			return getVideoEdits.getVideoEdits({
				trimStartTime = props.trimStartTime,
				trimEndTime = props.trimEndTime,
				musicAssetId = props.musicAssetId,
				musicStartTime = props.musicStartTime,
			})
		end, { props.trimStartTime, props.trimEndTime, props.musicAssetId, props.musicStartTime })
	end
	local showMuteButton = props.showMuteButton
		or FFlagLuaAppEdpMediaGalleryFullScreen and (props.showPlayButton or props.showProgressBar)

	local videoLoaded, setVideoLoaded = React.useState(false)

	local muted, setMuted = React.useState(props.muted)

	local onVideoLoaded = React.useCallback(function(a: number, b: number)
		setVideoLoaded(true)

		if props.onVideoLoaded then
			props.onVideoLoaded(a, b)
		end
	end, { props.onVideoLoaded })

	local current
	if FFlagLuaAppVideoLoadFailureFallback then
		current = React.useCallback(function(reason: string)
			local videoAssetId = string.match(props.video, "^rbxassetid://(%d+)") or "unknown"
			local videoAnalyticsData
			if props.videoAnalyticsContext then
				videoAnalyticsData = props.videoAnalyticsContext.videoAnalyticsData
			end

			local message = `Video asset {videoAssetId} failed to load: {reason}`
			DiscoveryEventErrorLogger.reportError("VideoLoadFailure", message, {
				message = message,
				videoAssetId = videoAssetId,
				reason = reason,
				hasAccessContext = tostring(props.accessContext ~= nil and props.accessContext ~= ""),
				source = if videoAnalyticsData then videoAnalyticsData.source else nil,
				sourceId = if videoAnalyticsData then videoAnalyticsData.sourceId else nil,
			})

			if props.onVideoLoadFailed then
				props.onVideoLoadFailed(reason)
			end
		end, { props.video, props.accessContext, props.videoAnalyticsContext, props.onVideoLoadFailed })
	end

	if FFlagLuaAppVideoPlayerTrimAndMusic then
		local ref = React.useRef(current)
		ref.current = current
		React.useEffect(function()
			if not v3 and props.shouldStartPlayback and ref.current then
				ref.current("InvalidEdits")
			end
		end, { v3, props.shouldStartPlayback, props.video })
	end

	React.useEffect(function()
		if props.onMutedChanged then
			props.onMutedChanged(muted)
		end
	end, { props.onMutedChanged, muted })

	local onMuteButtonActivated = React.useCallback(function()
		setMuted(function(p): boolean
			if props.onMuteButtonActivated then
				props.onMuteButtonActivated(p)
			end

			return not p
		end)
	end, { props.onMuteButtonActivated })
	local muteButtonConfig = React.useMemo(function()
		if props.showMuteButton then
			return {
				muted = muted,
				onMuteButtonActivated = onMuteButtonActivated,
			}
		end
		return nil
	end, { props.showMuteButton, muted, onMuteButtonActivated })

	local ref

	if
		FFlagLuaAppEdpMediaGalleryAutoAdvance
		or FFlagLuaAppEdpMediaGalleryFullScreen
		or FFlagLuaAppEdpConsoleMediaGalleryVideo
		or FFlagLuaAppEnableNxMRoduxApportioning
	then
		ref = React.useRef(nil)
	end

	local state, setState
	if FFlagLuaAppEdpMediaGalleryFullScreen then
		state, setState = React.useBinding(0)
	end

	if FFlagLuaAppEdpMediaGalleryAutoAdvance or FFlagLuaAppEdpMediaGalleryFullScreen then
		React.useEffect(
			function()
				local current = ref.current

				if
					props.shouldStartPlayback
					and (
						FFlagLuaAppEdpMediaGalleryAutoAdvance and props.onVideoProgressChanged
						or FFlagLuaAppEdpMediaGalleryFullScreen and props.showProgressBar
					)
					and current
				then
					local renderSteppedConnection = RunService.RenderStepped:Connect(function()
						local clamped
						if FFlagLuaAppVideoPlayerTrimAndMusic and v2 and v2.trim then
							local playbackRange, v = getVideoEdits.getPlaybackRange(current.TimeLength, v2.trim)
							if playbackRange < v then
								clamped = math.clamp((current.TimePosition - playbackRange) / (v - playbackRange), 0, 1)
							else
								clamped = 0
							end
						end
						if FFlagLuaAppEdpMediaGalleryAutoAdvance and props.onVideoProgressChanged then
							props.onVideoProgressChanged(
								if FFlagLuaAppVideoPlayerTrimAndMusic and clamped ~= nil then clamped elseif current.TimeLength > 0 then current.TimePosition / current.TimeLength else 0
							)
						end

						if FFlagLuaAppEdpMediaGalleryFullScreen and props.showProgressBar then
							setState(
								if FFlagLuaAppVideoPlayerTrimAndMusic and clamped ~= nil then clamped elseif current.TimeLength > 0 then current.TimePosition / current.TimeLength else 0
							)
						end
					end)

					return function()
						renderSteppedConnection:Disconnect()

						if FFlagLuaAppEdpMediaGalleryAutoAdvance and props.onVideoProgressChanged then
							props.onVideoProgressChanged(0)
						end

						if FFlagLuaAppEdpMediaGalleryFullScreen and props.showProgressBar then
							setState(0)
						end
					end
				end

				return nil
			end,
			{
				props.shouldStartPlayback,
				if FFlagLuaAppEdpMediaGalleryAutoAdvance then props.onVideoProgressChanged else nil,
				if FFlagLuaAppEdpMediaGalleryFullScreen then props.showProgressBar else nil,
				if FFlagLuaAppVideoPlayerTrimAndMusic then v2 else nil,
			}
		)
	end

	if FFlagLuaAppEnableNxMRoduxApportioning then
		React.useEffect(function()
			local onAspectRatioChanged = props.onAspectRatioChanged
			local current = ref and ref.current
			if not onAspectRatioChanged or not current then
				return
			end

			local lastValue
			local function report() -- 1 equivalent call inferred from this helper
				local resolution = current.Resolution
				if resolution.X > 0 and resolution.Y > 0 then
					local ratio = resolution.X / resolution.Y
					if ratio ~= lastValue then
						lastValue = ratio
						onAspectRatioChanged(ratio)
					end
				end
			end

			local resolutionChangedConnection = current:GetPropertyChangedSignal("Resolution"):Connect(report)
			report() -- inferred equivalent call

			return function()
				resolutionChangedConnection:Disconnect()
			end
		end, { props.onAspectRatioChanged })
	end

	local state2
	local callback
	local callback2
	local result
	local result2
	local isDirectional

	if FFlagLuaAppEdpMediaGalleryFullScreen or FFlagLuaAppEdpConsoleMediaGalleryVideo then
		local setState2
		state2, setState2 = React.useState(false)

		local callback3 = React.useCallback(
			function(p)
				local current = ref.current

				if not current then
					reportWarning(
						LoggingProtocol.default,
						"EventLogging",
						"reportVideoAction requires a valid videoFrame"
					)
					return
				end

				local source
				local sourceId
				local playbackSessionId
				if props.videoAnalyticsContext then
					source = props.videoAnalyticsContext.videoAnalyticsData.source
					sourceId = props.videoAnalyticsContext.videoAnalyticsData.sourceId
					playbackSessionId = props.videoAnalyticsContext.getPlaybackSessionId()

					if not source or not sourceId or not playbackSessionId then
						local text = not source and "source " or ""
						local text2 = not sourceId and "sourceId " or ""
						local text3 = not playbackSessionId and "playbackSessionId" or ""
						reportWarning(
							LoggingProtocol.default,
							"EventLogging",
							`reportVideoAction requires a valid {text}{text2}{text3}`
						)
					end
				end

				local difference
				if FFlagLuaAppVideoPlayerTrimAndMusic and v2 then
					local playbackRange, v = getVideoEdits.getPlaybackRange(current.TimeLength, v2.trim)
					difference = v - playbackRange
				end

				VideoLogger.reportVideoAction(p, nil, {
					videoAssetId = props.video,
					source = source or "",
					sourceId = sourceId or "",
					playbackSessionId = playbackSessionId or "",
					videoAssetDuration = if FFlagLuaAppVideoPlayerTrimAndMusic and difference ~= nil
						then difference
						else current.TimeLength,
					isVisible = true,

					isAudible = if FFlagLuaAppVideoPlayerTrimAndMusic then not muted else current.Volume ~= 0,
					volumeLevel = if FFlagLuaAppVideoPlayerTrimAndMusic then (if muted then 0 else 1)
						elseif current.Volume == 0 then 0
						else 1,
				})
			end,
			{
				props.video,
				props.videoAnalyticsContext,
				if FFlagLuaAppVideoPlayerTrimAndMusic then v2 else nil,
				if FFlagLuaAppVideoPlayerTrimAndMusic then muted else nil,
			}
		)

		callback = React.useCallback(function()
			local current = ref.current

			if not current then
				return
			end

			if state2 then
				current:Pause()
			else
				if math.abs(current.TimePosition - current.TimeLength) <= v then
					current.TimePosition = 0
				end

				current:Play()
			end
		end, { state2 })

		isDirectional = Responsive.usePreferredInput() == Responsive.Input.Directional
		React.useEffect(
			function()
				local connections = {}
				if props.toggleVideoPlaybackSignal then
					table.insert(connections, props.toggleVideoPlaybackSignal:connect(callback))
				end
				if props.toggleMuteSignal then
					table.insert(connections, props.toggleMuteSignal:connect(onMuteButtonActivated))
				end
				return function()
					for _, connection in connections do
						if connection then
							connection:disconnect()
						end
					end
				end
			end,
			{ props.toggleVideoPlaybackSignal, props.toggleMuteSignal, callback, onMuteButtonActivated }
		)

		callback2 = React.useCallback(function()
			if props.onVideoPlayerActivated then
				props.onVideoPlayerActivated()
			else
				callback()
			end
		end, { props.onVideoPlayerActivated, callback })

		result = React.useMemo(function()
			if props.showPlayButton then
				return {
					isVideoPlaying = state2,
					onPlayButtonActivated = callback,
				}
			end
			return nil
		end, { props.showPlayButton, state2, callback })

		result2 = React.useMemo(function()
			if props.showProgressBar then
				return { progressBinding = state }
			end
			return nil
		end, { props.showProgressBar, state })

		React.useEffect(function()
			local current = ref.current

			if not props.shouldStartPlayback or not current then
				return nil
			end

			local playedConnection = current.Played:Connect(function()
				setState2(true)
				callback3(VideoActions.play)
			end)

			local pausedConnection = current.Paused:Connect(function()
				setState2(false)
				callback3(VideoActions.pause)
			end)

			local endedConnection = current.Ended:Connect(function()
				setState2(false)
			end)

			return function()
				playedConnection:Disconnect()
				pausedConnection:Disconnect()
				endedConnection:Disconnect()
			end
		end, { props.shouldStartPlayback, callback3 })

		React.useEffect(function()
			if not props.shouldStartPlayback then
				setVideoLoaded(false)
				setState2(false)
			end

			return nil
		end, { props.shouldStartPlayback })

		if FFlagLuaAppMediaGalleryGamepadSupport then
			React.useEffect(function()
				if props.onPlayingChanged then
					props.onPlayingChanged(state2)
				end
			end, { props.onPlayingChanged, state2 })

			React.useEffect(function()
				if props.onVideoLoadedChanged then
					props.onVideoLoadedChanged(videoLoaded)
				end
			end, { props.onVideoLoadedChanged, videoLoaded })
		end
	end

	return React.createElement(
		FFlagLuaAppVideoTileDisableActivation and props.disableActivation and "Frame"
			or FFlagLuaAppEdpMediaGalleryFullScreen and "TextButton"
			or "Frame",
		{
			Size = props.Size,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = props.ZIndex,
			Text = if FFlagLuaAppVideoTileDisableActivation and props.disableActivation
				then nil
				else FFlagLuaAppEdpMediaGalleryFullScreen and "" or nil,

			[React.Event.Activated] = if FFlagLuaAppVideoTileDisableActivation and props.disableActivation then nil
				elseif FFlagLuaAppEdpMediaGalleryFullScreen then callback2
				else nil,

			Selectable = false,
		},
		{
			Corner = if props.cornerRadius
				then React.createElement("UICorner", {
					CornerRadius = UDim.new(0, props.cornerRadius),
				})
				else nil,

			Video = React.createElement(LoadableVideoFrame, {
				video = props.video,
				accessContext = if FFlagLuaAppHomeMomentVideoFallback then props.accessContext else nil,
				edits = if FFlagLuaAppVideoPlayerTrimAndMusic then v2 else nil,
				thumbnail = props.thumbnail,
				thumbnailComponentOverride = props.thumbnailComponentOverride,
				shouldStartPlayback = props.shouldStartPlayback and (not FFlagLuaAppVideoPlayerTrimAndMusic or v3),

				muted = muted,
				looped = props.looped,
				ScaleType = props.ScaleType,
				cornerRadius = props.cornerRadius,
				onVideoLoaded = onVideoLoaded,
				onVideoLooped = props.onVideoLooped,
				onVideoEnded = if FFlagLuaAppEdpMediaGalleryAutoAdvance then props.onVideoEnded else nil,
				onExclusiveVideoEnded = if FFlagPromptsVideoSheetSupport then props.onExclusiveVideoEnded else nil,
				onVideoLoadFailed = if FFlagLuaAppVideoLoadFailureFallback then current else nil,
				ref = if FFlagLuaAppEdpMediaGalleryAutoAdvance or FFlagLuaAppEdpMediaGalleryFullScreen or FFlagLuaAppEdpConsoleMediaGalleryVideo or FFlagLuaAppEnableNxMRoduxApportioning
					then ref
					else nil,
			}),

			PlayButton = if (FFlagLuaAppVideoTileHideCenterPlayButton or FFlagLuaAppEnableNxMRoduxApportioning) and props.hideCenterPlayButton
				then nil
				elseif (FFlagLuaAppEdpMediaGalleryFullScreen or FFlagLuaAppMediaGalleryGamepadSupport) and videoLoaded and not (state2 or FFlagLuaAppMediaGalleryGamepadSupport and callback == nil)
				then React.createElement(RoundIconButton, {
					icon = "play-large",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					ZIndex = 2,
					Selectable = if isDirectional then false else nil,
					onActivated = callback,
				})
				else nil,

			BottomOverlay = if showMuteButton
				then React.createElement(VideoPlayerBottomOverlay, {
					cornerRadius = props.cornerRadius,
					ZIndex = 10,
					videoLoaded = videoLoaded,
					muteButtonConfig = muteButtonConfig,
					playButtonConfig = if FFlagLuaAppEdpMediaGalleryFullScreen then result else nil,
					progressBarConfig = if FFlagLuaAppEdpMediaGalleryFullScreen then result2 else nil,
				})
				else nil,
		}
	)
end

return VideoPlayer