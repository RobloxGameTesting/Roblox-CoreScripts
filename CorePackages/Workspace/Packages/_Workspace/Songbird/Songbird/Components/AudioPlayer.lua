local Songbird = script:FindFirstAncestor("Songbird")

local Cryo = require(Songbird.Parent.Cryo)
local Foundation = require(Songbird.Parent.Foundation)
local MediaPlayback = require(Songbird.Parent.MediaPlayback)
local React = require(Songbird.Parent.React)
local ReactUtils = require(Songbird.Parent.ReactUtils)
local SignalsReact = require(Songbird.Parent.SignalsReact)

local Localization = require(Songbird.Parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local RoundIconButton = require(Songbird.Components.RoundIconButton)
local AudioPlaybackTimeline = require(Songbird.Components.AudioPlaybackTimeline)
local types = require(Songbird.types)
local AnalyticActions = require(Songbird.Analytics.AnalyticActions)
local sendAudioPlayerAnalytics = require(Songbird.Analytics.sendAudioPlayerAnalytics)
local useStopSongOnPageNavigation = require(Songbird.Hooks.useStopSongOnPageNavigation)

local GetFFlagAudioPlayerCanSkipTracks = require(Songbird.Parent.SharedFlags).GetFFlagAudioPlayerCanSkipTracks
local getFFlagAudioPreviewLua = MediaPlayback.getFFlagAudioPreviewLua

local getAudioPlaybackStore = MediaPlayback.getAudioPlaybackStore
local useAudioStore = MediaPlayback.useAudioStore
local useCallback = React.useCallback
local useRef = React.useRef
local useEffect = React.useEffect
local createNextOrder = ReactUtils.createNextOrder
local usePrevious = ReactUtils.usePrevious
local useSignalState = SignalsReact.useSignalState
local useSignalBinding = SignalsReact.useSignalBinding

local v = { isNavigationFocus = true }

local vector2 = Vector2.new(320, 320)

local function AudioPlayer(player)
	local joined = Cryo.Dictionary.join(v, player)

	local nextOrder = createNextOrder()

	local localization = useLocalization({ songPreview = "Feature.SongDetails.Label.SongPreview" })

	local audioStore = useAudioStore(
		joined.audio.assetId,
		if getFFlagAudioPreviewLua() then joined.audio.isPrivate else nil
	)
	local current = useSignalState(audioStore.getIsPlaying)
	local signalState = useSignalState(audioStore.getIsElapsed)
	local duration = useSignalState(audioStore.getDuration)
	local elapsed = useSignalBinding(audioStore.getElapsed)

	local signalState2 = if GetFFlagAudioPlayerCanSkipTracks() then useSignalState(getAudioPlaybackStore) else nil

	local signalState3
	if GetFFlagAudioPlayerCanSkipTracks() then
		signalState3 = useSignalState(signalState2.hasNextSong)
	end

	local signalState4
	if GetFFlagAudioPlayerCanSkipTracks() then
		signalState4 = useSignalState(signalState2.hasPrevSong)
	end

	local v2 = signalState3 or signalState4

	local callback = useCallback(
		function(action)
			local songId = joined.audio.assetId:gsub("rbxassetid://", "")
			local thumbnailId
			if joined.audio.thumbnailAssetId then
				thumbnailId = joined.audio.thumbnailAssetId:gsub("rbxassetid://", "")
			end

			sendAudioPlayerAnalytics({
				action = action,
				songId = songId,
				thumbnailId = thumbnailId or "-1",

				source = joined.analyticsSource,
				listenDurationSeconds = elapsed:getValue(),
			})
		end,
		{
			joined.audio.assetId,
			joined.audio.thumbnail,
			joined.analyticsSource,
			elapsed,
		}
	)

	local callback2 = useCallback(function()
		callback(AnalyticActions.AudioElapsed)
		callback(AnalyticActions.AudioStopped)
	end, { callback })

	local ref = useRef(false)

	local onDragTimelineStart = useCallback(function()
		ref.current = current
		audioStore.pause()
	end, { audioStore.pause, current })

	local onDragTimeline = useCallback(function(x: number)
		audioStore.seek(duration * x)
	end, { audioStore.seek, duration })

	local onDragTimelineEnd = useCallback(function()
		if ref.current then
			audioStore.play()
		end
	end, { audioStore.play })

	local onActivated = useCallback(
		function()
			if current then
				callback(AnalyticActions.AudioPause)
				callback(AnalyticActions.AudioStopped)
				audioStore.pause()
			else
				callback(AnalyticActions.AudioPlay)
				if GetFFlagAudioPlayerCanSkipTracks() then
					signalState2.pauseAll()
				else
					getAudioPlaybackStore(false).pauseAll()
				end
				audioStore.play()
			end
		end,
		{
			audioStore.play,
			audioStore.pause,
			current,
			if GetFFlagAudioPlayerCanSkipTracks() then signalState2 else nil,
		}
	)

	local callback3 = useCallback(function()
		callback(AnalyticActions.AudioStopped)
	end, { callback })
	useStopSongOnPageNavigation(joined.isNavigationFocus, callback3)

	local previous = usePrevious(signalState)
	useEffect(function()
		if signalState and not previous then
			callback2()
		end
	end, { signalState })

	return React.createElement(Foundation.View, {
		tag = "auto-xy col align-x-center gap-large",
		LayoutOrder = joined.LayoutOrder,
	}, {
		AudioDetails = React.createElement(
			Foundation.View,
			{ tag = "size-full-0 auto-y col align-x-center gap-xlarge" },
			{
				AlbumArt = React.createElement(Foundation.Image, {
					tag = "size-full shrink bg-surface-100 radius-medium",
					sizeConstraint = { MaxSize = vector2 },
					aspectRatio = 1,
					Image = joined.audio.thumbnail,
					LayoutOrder = nextOrder(),
				}),

				Info = React.createElement(Foundation.View, {
					tag = "size-full-0 auto-y grow col align-x-center gap-medium",
					LayoutOrder = nextOrder(),
				}, {
					Title = React.createElement(Foundation.Text, {
						tag = "auto-xy text-heading-small content-emphasis text-truncate-end",
						Text = joined.audio.title,
						LayoutOrder = nextOrder(),
					}),

					Artist = if not getFFlagAudioPreviewLua()
						then React.createElement(Foundation.Text, {
							tag = "auto-xy text-body-large content-default text-truncate-end",
							Text = joined.audio.artist,
							LayoutOrder = nextOrder(),
						})
						else nil,

					ArtistRow = if getFFlagAudioPreviewLua()
						then React.createElement(Foundation.View, {
							tag = "row align-x-center align-y-center gap-xsmall auto-xy",
							LayoutOrder = nextOrder(),
						}, {
							Artist = React.createElement(Foundation.Text, {
								tag = "auto-xy text-body-large text-truncate-end content-default",
								Text = joined.audio.artist,
								LayoutOrder = 1,
							}),

							SongPreviewSeparator = if joined.audio.isPrivate
								then React.createElement(Foundation.Text, {
									tag = "auto-xy text-body-large content-default",
									Text = "·",
									LayoutOrder = 2,
								})
								else nil,

							SongPreviewLabel = if joined.audio.isPrivate
								then React.createElement(Foundation.Text, {
									tag = "auto-xy text-body-large content-default",
									Text = localization.songPreview,
									LayoutOrder = 3,
								})
								else nil,
						})
						else nil,
				}),
			}
		),

		PlaybackProgress = React.createElement(AudioPlaybackTimeline, {
			LayoutOrder = nextOrder(),
			duration = duration,
			elapsed = elapsed,
			onDragTimeline = onDragTimeline,
			onDragTimelineStart = onDragTimelineStart,
			onDragTimelineEnd = onDragTimelineEnd,
		}),

		PlaybackControls = React.createElement(Foundation.View, {
			tag = "auto-xy row gap-medium align-y-center",
			LayoutOrder = nextOrder(),
		}, {
			PrevButton = if GetFFlagAudioPlayerCanSkipTracks() and v2
				then React.createElement(Foundation.IconButton, {
					icon = Foundation.Enums.IconName.SkipStartLarge,
					isDisabled = not signalState4,
					onActivated = signalState2.playPrevSong,
					LayoutOrder = nextOrder(),
				})
				else nil,

			PlaybackToggleButton = if GetFFlagAudioPlayerCanSkipTracks()
				then React.createElement(Foundation.IconButton, {
					icon = if current then Foundation.Enums.IconName.PauseLarge else Foundation.Enums.IconName.PlayLarge,
					isCircular = true,
					variant = Foundation.Enums.ButtonVariant.Emphasis,
					onActivated = onActivated,
					LayoutOrder = nextOrder(),
				})
				else React.createElement(RoundIconButton, {
					icon = current and "icons/controls/media-pause-medium" or "icons/controls/media-play-medium",

					onActivated = onActivated,
					LayoutOrder = nextOrder(),
				}),

			NextButton = if GetFFlagAudioPlayerCanSkipTracks() and v2
				then React.createElement(Foundation.IconButton, {
					icon = Foundation.Enums.IconName.SkipEndLarge,
					isDisabled = not signalState3,
					onActivated = signalState2.playNextSong,
					LayoutOrder = nextOrder(),
				})
				else nil,
		}),
	})
end

return AudioPlayer