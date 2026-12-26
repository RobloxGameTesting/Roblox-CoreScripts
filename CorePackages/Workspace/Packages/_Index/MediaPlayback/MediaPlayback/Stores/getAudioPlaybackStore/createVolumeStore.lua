local MediaPlayback = script:FindFirstAncestor("MediaPlayback")

local Signals = require(MediaPlayback.Parent.Signals)

local createSignal = Signals.createSignal
local createComputed = Signals.createComputed

local function createVolumeStore()
	local signal, fn = createSignal(1)
	local signal2, fn2 = createSignal(signal(false))

	local computed = createComputed(function(p)
		return signal(p) <= 0
	end)

	local function setClampedVolume(value: number)
		fn(math.clamp(value, 0, 1))
	end

	local function mute()
		if not computed(false) then
			fn2(signal(false))
			fn(0)
		end
	end

	local function unmute()
		if computed(false) then
			fn(signal2(false))
		end
	end

	return {
		getVolume = signal,
		setVolume = setClampedVolume,
		getIsMuted = computed,
		mute = mute,
		unmute = unmute,
	}
end

return createVolumeStore