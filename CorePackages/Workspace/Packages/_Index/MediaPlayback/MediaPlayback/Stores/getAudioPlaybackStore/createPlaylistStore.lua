local MediaPlayback = script:FindFirstAncestor("MediaPlayback")

local Signals = require(MediaPlayback.Parent.Signals)

local types = require(MediaPlayback.Stores.getAudioPlaybackStore.types)

local createSignal = Signals.createSignal

local function createPlaylistStore()
	local signal, fn = createSignal({})
	local signal2, fn2 = createSignal({})

	local function getRelativeIndex(p, p2: number) -- 2 equivalent calls inferred from this helper
		local entry = signal2(false)[tostring(p)]
		if entry then
			local result = signal(false)
			return result[entry + p2]
		end
		return nil
	end

	local function set(items)
		fn(items)

		local dict = {}
		for k, item in items do
			dict[tostring(item)] = k
		end
		fn2(dict)
	end

	local function getNext(state)
		return getRelativeIndex(state, 1) -- inferred equivalent call
	end

	local function getPrev(p)
		return getRelativeIndex(p, -1) -- inferred equivalent call
	end

	return {
		get = signal,
		set = set,
		getNext = getNext,
		getPrev = getPrev,
	}
end

return createPlaylistStore