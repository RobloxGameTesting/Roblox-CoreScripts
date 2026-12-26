local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local MediaPlayback = require(parent.MediaPlayback)
local Navigation = require(parent.Navigation)
local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)
local Signals = require(parent.Signals)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)

local function useLibraryTilePlayback(data)
	local navigation = Navigation.useNavigation()
	local state, setState = React.useState(nil)
	local state2, setState2 = React.useState(false)
	local state3, setState3 = React.useState(nil)

	local ref = React.useRef(nil)
	local state4 = if state3 ~= nil and state3.soundId == state and state3.store == ref.current then state3 else nil

	React.useEffect(function()
		if state == nil then
			return nil
		end
		local soundId = state
		local audioPlaybackStore = MediaPlayback.getAudioPlaybackStore(false)
		local audioStore = audioPlaybackStore.getOrCreateAudioStore(soundId, false)
		ref.current = audioStore
		local effect = Signals.createEffect(function(p)
			setState3({
				soundId = soundId,
				store = audioStore,
				isLoaded = audioStore.getIsLoaded(p),
				isPlaying = audioStore.getIsPlaying(p),
			})
		end)
		local thread = task.delay(15, function()
			if not audioStore.getIsLoaded(false) then
				setState2(false)
				setState(nil)
			end
		end)
		return function()
			ref.current = nil
			task.cancel(thread)
			effect()
			audioStore.stop()
			audioPlaybackStore.destroyAudioStore(soundId, false)
		end
	end, { state })

	React.useEffect(function()
		if state2 and state4 ~= nil and state4.isLoaded then
			setState2(false)
			MediaPlayback.getAudioPlaybackStore(false).pauseAll()
			state4.store.play()
		end
	end, { state2, state4 })

	local v = state == nil or data.isOpen and table.find(data.visibleSoundIds, state) ~= nil
	React.useEffect(function()
		if not v then
			setState2(false)
			setState(nil)
		end
	end, { v })

	React.useEffect(function()
		if navigation == nil then
			return nil
		end
		local listener = navigation.addListener(RoactNavigation.Events.WillBlur, function()
			setState2(false)
			setState(nil)
		end)
		return function()
			listener.remove()
		end
	end, { navigation or false })

	local isPlaying = state4 ~= nil and state4.isPlaying
	local surface = data.surface
	local onTogglePlayback = React.useCallback(function(p: string)
		local v = p == state and (isPlaying or state2)

		if v then
			setState2(false)
			if state4 ~= nil then
				state4.store.pause()
			end
		else
			setState(p)
			setState2(true)
		end
		sendBuildExperienceEvent("LIBRARY_ASSET_CLICK", { universeId = game.GameId, placeId = game.PlaceId }, {
			surface = surface,
			kind = "Sound",
			action = v and "tile_pause" or "tile_play",
		})
	end, { state, state4, isPlaying, state2, surface })

	return {
		playingSoundId = if isPlaying or state2 then state else nil,
		onTogglePlayback = onTogglePlayback,
	}
end

return useLibraryTilePlayback