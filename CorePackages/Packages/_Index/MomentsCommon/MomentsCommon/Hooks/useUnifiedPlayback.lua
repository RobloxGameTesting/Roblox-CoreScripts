local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)

local useAudioPlayback = require(MomentsCommon.Hooks.useAudioPlayback)
local useCallback = React.useCallback
local useEffect = React.useEffect
local useImageDisplay = require(MomentsCommon.Hooks.useImageDisplay)
local useMemo = React.useMemo
local useRef = React.useRef
local useToggleState = require(MomentsCommon.Hooks.useToggleState)
local useVideoPlayback = require(MomentsCommon.Hooks.useVideoPlayback)

local Signal = require(MomentsCommon.Utils.Signal)

local Constants = require(MomentsCommon.Constants)
local Types = require(MomentsCommon.Types)

local v = {
	autoplay = false,
	edits = { music = nil, trim = nil },
	looping = false,
	content = nil,
	captureType = nil,
}

local function useUnifiedPlayback(flag: boolean, p)
	local union = Cryo.Dictionary.union(v, p)
	local toggleState = useToggleState(false)
	local toggleState2 = useToggleState(false)
	local ref = useRef(Signal.new())

	local assetId = useMemo(function()
		if union.edits.music then
			return union.edits.music.assetId
		end

		return nil
	end, { union.edits })

	local numberRange = useMemo(function(): NumberRange
		if union.captureType == Enum.CaptureType.Screenshot then
			return NumberRange.new(0, Constants.ScreenshotMusicDuration)
		end

		if union.edits.trim then
			return NumberRange.new(union.edits.trim.startTime, union.edits.trim.endTime)
		end

		return NumberRange.new(0, math.huge)
	end, { union.edits, union.captureType })

	local numberRange2 = useMemo(function(): NumberRange
		if union.edits.music then
			return NumberRange.new(
				union.edits.music.startTime,
				union.edits.music.startTime + (numberRange.Max - numberRange.Min)
			)
		end

		return NumberRange.new(0, math.huge)
	end, { union.edits, numberRange })

	local audioPlayback = useAudioPlayback(flag, assetId, {
		playbackRegion = numberRange2,
		looping = p.looping,
	})

	local videoPlayback = useVideoPlayback(
		flag,
		if union.captureType ~= Enum.CaptureType.Screenshot then union.content else nil,
		{
			playbackRegion = numberRange,
			looping = p.looping,
		}
	)

	local imageDisplay = useImageDisplay(
		flag,
		if union.captureType == Enum.CaptureType.Screenshot then union.content else nil
	)

	local seek = useCallback(function(p: number)
		if not videoPlayback.ref.current or not videoPlayback.ref.current.IsLoaded then
			return
		end

		videoPlayback.timeline.seek(p)
		audioPlayback.timeline.seek(p)
	end, { videoPlayback.timeline.seek, audioPlayback.timeline.seek })

	useEffect(function()
		if
			not (
				videoPlayback.ref.current and videoPlayback.ref.current.IsLoaded
				or imageDisplay.ref.current and imageDisplay.isLoadedRef.current
			)
		then
			return
		end

		if flag then
			toggleState.enable()
		else
			toggleState.disable()
		end
	end, { flag })

	useEffect(function()
		if
			not (
				videoPlayback.ref.current and videoPlayback.ref.current.IsLoaded
				or imageDisplay.ref.current and imageDisplay.isLoadedRef.current
			)
		then
			return
		end

		if toggleState.enabled then
			videoPlayback.playback.play()
			audioPlayback.playback.play()
		else
			videoPlayback.playback.pause()
			audioPlayback.playback.pause()
		end
	end, { toggleState.enabled })

	useEffect(function()
		if toggleState2.enabled then
			audioPlayback.volume.mute()
		else
			audioPlayback.volume.unmute()
		end

		if assetId or toggleState2.enabled then
			videoPlayback.volume.mute()
		else
			videoPlayback.volume.unmute()
		end
	end, { toggleState2.enabled, assetId })

	local callback = useCallback(function(p)
		if flag and union.autoplay then
			toggleState.enable()
		end
		ref.current:fire(p)
	end, { flag, union.autoplay })

	local callback2 = useCallback(function()
		callback(Enum.AssetType.Image)
	end, { callback })

	local callback3 = useCallback(function()
		callback(Enum.AssetType.Video)
	end, { callback })

	local callback4 = useCallback(function()
		audioPlayback.timeline.seek(0)
	end, { audioPlayback.timeline.seek })

	useEffect(function()
		local connections = {}

		if videoPlayback.onVideoDidLoopSignalRef.current then
			table.insert(connections, videoPlayback.onVideoDidLoopSignalRef.current:connect(callback4))
		end

		if videoPlayback.onVideoLoadedSignalRef.current then
			table.insert(connections, videoPlayback.onVideoLoadedSignalRef.current:connect(callback3))
		end

		if imageDisplay.onImageLoadedSignalRef.current then
			table.insert(connections, imageDisplay.onImageLoadedSignalRef.current:connect(callback2))
		end

		return function()
			for _, connection in connections do
				connection.disconnect()
			end
		end
	end, { callback3, callback4, callback2 })

	return {
		timeline = if union.captureType == Enum.CaptureType.Video
			then {
				duration = videoPlayback.timeline.duration,
				elapsed = videoPlayback.timeline.elapsed,
				seek = seek,
				timeLength = videoPlayback.timeline.timeLength,
				timePosition = videoPlayback.timeline.timePosition,
			}
			else {
				duration = Constants.ScreenshotMusicDuration,
				elapsed = audioPlayback.timeline.elapsed,
				seek = seek,
				timeLength = Constants.ScreenshotMusicDuration,
				timePosition = audioPlayback.timeline.timePosition,
			},
		playback = {
			isPlaying = toggleState.enabled,
			pause = toggleState.disable,
			play = toggleState.enable,
			toggle = toggleState.toggle,
		},
		volume = {
			isMuted = toggleState2.enabled,
			mute = toggleState2.enable,
			unmute = toggleState2.disable,
			toggle = toggleState2.toggle,
		},
		audio = {
			timeLength = audioPlayback.timeline.timeLength,
			timePosition = audioPlayback.timeline.timePosition,
		},
		onContentLoadedSignalRef = ref,
		imageRef = imageDisplay.updateRef,
		videoRef = videoPlayback.updateRef,
		audioRef = audioPlayback.ref,
	}
end

return useUnifiedPlayback