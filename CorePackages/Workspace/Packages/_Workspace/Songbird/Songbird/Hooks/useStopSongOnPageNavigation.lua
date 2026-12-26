local Songbird = script:FindFirstAncestor("Songbird")

local SignalsReact = require(Songbird.Parent.SignalsReact)
local MediaPlayback = require(Songbird.Parent.MediaPlayback)
local React = require(Songbird.Parent.React)

local getAudioPlaybackStore = MediaPlayback.getAudioPlaybackStore
local useEffect = React.useEffect
local useCallback = React.useCallback

local function useStopSongOnPageNavigation(flag: boolean, callback)
	local signalState = SignalsReact.useSignalState(getAudioPlaybackStore)

	local callback2 = useCallback(function()
		for _, playingAudioStore in signalState.getPlayingAudioStores(false) do
			playingAudioStore.stop()
		end
		if callback then
			callback()
		end
	end, { signalState, callback })

	useEffect(function()
		if not flag then
			callback2()
		end
	end, { flag, callback2 })

	useEffect(function()
		return callback2
	end, { callback2 })
end

return useStopSongOnPageNavigation