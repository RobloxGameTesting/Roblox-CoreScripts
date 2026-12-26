local MediaPlayback = script:FindFirstAncestor("MediaPlayback")

local React = require(MediaPlayback.Parent.React)

local types = require(MediaPlayback.Stores.getAudioPlaybackStore.types)
local getAudioPlaybackStore = require(MediaPlayback.Stores.getAudioPlaybackStore)

local useEffect = React.useEffect
local useMemo = React.useMemo

local function useAudioStore(value, flag: boolean?)
	local v = value or "-1"

	local audioStore = useMemo(function()
		local audioPlaybackStore = getAudioPlaybackStore(false)
		return audioPlaybackStore.getOrCreateAudioStore(v, flag)
	end, { v, flag })

	useEffect(function()
		return function()
			local audioPlaybackStore = getAudioPlaybackStore(false)
			audioPlaybackStore.destroyAudioStore(v, flag)
		end
	end, { v, flag })

	return audioStore
end

return useAudioStore