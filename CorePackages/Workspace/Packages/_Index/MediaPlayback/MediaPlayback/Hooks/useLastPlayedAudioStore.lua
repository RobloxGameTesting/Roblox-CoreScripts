local MediaPlayback = script:FindFirstAncestor("MediaPlayback")

local SignalsReact = require(MediaPlayback.Parent.SignalsReact)

local types = require(MediaPlayback.Stores.getAudioPlaybackStore.types)
local getAudioPlaybackStore = require(MediaPlayback.Stores.getAudioPlaybackStore)
local useAudioStore = require(MediaPlayback.Hooks.useAudioStore)

local useSignalState = SignalsReact.useSignalState

local function useLastPlayedAudioStore()
	local signalState = useSignalState(getAudioPlaybackStore)
	local signalState2 = useSignalState(signalState.getLastPlayedAudioStore)

	return useAudioStore(
		if signalState2 then signalState2.assetId else nil,
		if signalState2 then signalState2.usePreview else nil
	)
end

return useLastPlayedAudioStore