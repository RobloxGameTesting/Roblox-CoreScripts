local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local MediaPlayback = require(parent.MediaPlayback)
local Navigation = require(parent.Navigation)
local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)
local SignalsReact = require(parent.SignalsReact)
local LibraryAudioPlayerView = require(script.Parent.LibraryAudioPlayerView)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local FFlagBuildExperienceLibraryAudioScrub = require(BuildExperience.Flags.FFlagBuildExperienceLibraryAudioScrub)
local useLibraryAudioScrub = require(script.Parent.useLibraryAudioScrub)

local function useLibraryAudioPlayerViewModel(data)
	local isActive = data.isActive ~= false
	local audioStore = MediaPlayback.useAudioStore(data.soundId, false)
	local navigation = Navigation.useNavigation()
	local state, setState = React.useState(navigation == nil or navigation.isFocused())
	React.useEffect(function()
		setState(navigation == nil or navigation.isFocused())
		if navigation == nil then
			return nil
		end
		local listener = navigation.addListener(RoactNavigation.Events.WillFocus, function()
			setState(true)
		end)
		local listener2 = navigation.addListener(RoactNavigation.Events.WillBlur, function()
			setState(false)
		end)
		return function()
			listener.remove()
			listener2.remove()
		end
	end, { navigation or false })
	local isPlaying = SignalsReact.useSignalState(audioStore.getIsPlaying)
	local signalState = SignalsReact.useSignalState(audioStore.getIsLoaded)
	local duration = SignalsReact.useSignalState(audioStore.getDuration)
	local elapsed = SignalsReact.useSignalBinding(audioStore.getElapsed)
	local state2, setState2 = React.useState(false)

	React.useEffect(function()
		setState2(false)
		if signalState then
			return nil
		end
		local thread = task.delay(15, function()
			setState2(true)
			sendBuildExperienceEvent("LIBRARY_FETCH_FAILED", { universeId = game.GameId, placeId = game.PlaceId }, {
				surface = "Detail",
				kind = "Sound",
				reason = "audio_load_timeout",
			})
		end)
		return function()
			task.cancel(thread)
		end
	end, { audioStore, signalState })

	local onTogglePlayback = React.useCallback(function()
		if not signalState or not state or not isActive then
			return
		end
		if isPlaying then
			audioStore.pause()
		else
			MediaPlayback.getAudioPlaybackStore(false).pauseAll()
			audioStore.play()
		end
		sendBuildExperienceEvent("LIBRARY_ASSET_CLICK", { universeId = game.GameId, placeId = game.PlaceId }, {
			surface = "Detail",
			kind = "Sound",
			action = isPlaying and "pause" or "play",
		})
	end, { audioStore, signalState, isPlaying, state, isActive })

	local ref = React.useRef(false)
	local callback = React.useCallback(function()
		ref.current = signalState and isActive and state and isPlaying
		audioStore.pause()
	end, { audioStore, signalState, isActive, state, isPlaying })
	local callback2 = React.useCallback(function(value: number)
		if signalState and isActive and state then
			audioStore.seek(math.clamp(value, 0, 1) * duration)
		end
	end, { audioStore, duration, signalState, isActive, state })
	local callback3 = React.useCallback(function()
		if ref.current and isActive and state then
			audioStore.play()
		end
		ref.current = false
	end, { audioStore, isActive, state })

	local libraryAudioScrub
	if FFlagBuildExperienceLibraryAudioScrub then
		libraryAudioScrub = useLibraryAudioScrub({
			audioStore = audioStore,
			elapsed = elapsed,
			duration = duration,
			canSeek = signalState and isActive and state,
		})
	end

	React.useEffect(function()
		if not state then
			audioStore.stop()
		elseif not isActive then
			audioStore.pause()
		end
	end, { audioStore, state, isActive })

	React.useEffect(function()
		return function()
			audioStore.stop()
		end
	end, { audioStore })

	return {
		isCompact = data.isCompact,
		title = data.title,
		artist = data.soundLabel or "",
		isPlaying = isPlaying,
		elapsed = if libraryAudioScrub ~= nil then libraryAudioScrub.elapsed else elapsed,
		progress = if libraryAudioScrub ~= nil then libraryAudioScrub.progress else nil,
		duration = duration,
		onTogglePlayback = onTogglePlayback,
		onSeek = if libraryAudioScrub ~= nil then libraryAudioScrub.onScrub else callback2,
		onSeekStarted = if libraryAudioScrub ~= nil then libraryAudioScrub.onScrubStarted else callback,
		onSeekEnded = if libraryAudioScrub ~= nil then libraryAudioScrub.onScrubEnded else callback3,
		scrubWithPointer = if libraryAudioScrub ~= nil then true else nil,
		unavailableText = data.unavailableText,
		status = signalState and "Ready" or state2 and "Failed" or "Loading",
	}
end

return useLibraryAudioPlayerViewModel