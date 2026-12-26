local MediaPlayback = script:FindFirstAncestor("MediaPlayback")

local Cryo = require(MediaPlayback.Parent.Cryo)
local Signals = require(MediaPlayback.Parent.Signals)
local SignalsExperimental = require(MediaPlayback.Parent.SignalsExperimental)

local createConsumerCounterStore = require(MediaPlayback.Stores.getAudioPlaybackStore.createConsumerCounterStore)
local createAudioStore = require(MediaPlayback.Stores.getAudioPlaybackStore.createAudioStore)
local createPlaylistStore = require(MediaPlayback.Stores.getAudioPlaybackStore.createPlaylistStore)
local createVolumeStore = require(MediaPlayback.Stores.getAudioPlaybackStore.createVolumeStore)
local types = require(MediaPlayback.Stores.getAudioPlaybackStore.types)
local getFFlagAudioPreviewLua = require(MediaPlayback.Flags.getFFlagAudioPreviewLua)

local createSignal = Signals.createSignal
local createComputed = Signals.createComputed

local function createEffect(p, fn) -- 5 equivalent calls inferred from this helper
	SignalsExperimental.onDisposed(p, Signals.createEffect(fn))
end

local function audioStoreKey(p, flag: boolean?): string -- 2 equivalent calls inferred from this helper
	if getFFlagAudioPreviewLua() and flag then
		return tostring(p) .. ":preview"
	end
	return tostring(p)
end

local function createAudioPlaybackStore(p)
	local signal, fn = createSignal({})

	local consumerCounterStore = createConsumerCounterStore()
	local volumeStore = createVolumeStore()
	local playlistStore = createPlaylistStore()

	local function getOrCreateAudioStore(name, flag: boolean?)
		local result = audioStoreKey(name, flag) -- inferred equivalent call
		local audioStore = signal(false)[result]

		if not audioStore then
			audioStore = createAudioStore(name, flag)

			fn(function(p)
				return Cryo.Dictionary.join(p, { [result] = audioStore })
			end)
		end

		consumerCounterStore.subscribe(result)

		return audioStore
	end

	local signal2, fn2 = createSignal({})

	local v
	local computed = createComputed(function(p)
		local result = signal2(p)
		local entry = result[#result]

		if entry then
			v = entry
		end

		return v
	end)

	local function getNextSong() -- 1 equivalent call inferred from this helper
		local result = computed(false)
		if result then
			local nextNode = playlistStore.getNext(result.assetId)

			if nextNode then
				return getOrCreateAudioStore(nextNode)
			end
		end
		return nil
	end

	local computed2 = createComputed(function(p): boolean
		local result = computed(p)
		if result then
			return playlistStore.getNext(result.assetId) ~= nil
		end
		return false
	end)

	local computed3 = createComputed(function(p): boolean
		local result = computed(p)
		if result then
			return playlistStore.getPrev(result.assetId) ~= nil
		end
		return false
	end)

	local function stopAll()
		for _, v in signal(false) do
			v.stop()
		end
	end

	local function pauseAll()
		for _, v in signal(false) do
			v.pause()
		end
	end

	local function playNextSong()
		local result = computed(false)
		if result then
			local nextNode = playlistStore.getNext(result.assetId)

			if nextNode then
				local audioStore = getOrCreateAudioStore(nextNode)

				result.stop()
				audioStore.play()
			end
		end
	end

	local function playPrevSong()
		local result = computed(false)
		if result then
			local prev = playlistStore.getPrev(result.assetId)

			if prev then
				local audioStore = getOrCreateAudioStore(prev)

				result.stop()
				audioStore.play()
			end
		end
	end

	local function destroyByKey(key: string)
		local entry = signal(false)[key]

		if entry then
			local result = consumerCounterStore.unsubscribe(key)

			if result > 0 then
				return
			end

			entry.destroy()

			fn(function(p)
				return Cryo.Dictionary.join(p, { [key] = Cryo.None })
			end)
		end
	end

	local function destroyAudioStore(name, flag: boolean?)
		destroyByKey(audioStoreKey(name, flag)) -- inferred equivalent call
	end

	local function destroy()
		for _, v in signal(false) do
			v.destroy()
		end
		fn({})
		fn2({})
	end

	createEffect(p, function(p) -- inferred equivalent call
		for k, consumerCount in consumerCounterStore.getConsumerCounts(p) do
			if consumerCount <= 0 then
				destroyByKey(k)
			end
		end
	end)

	createEffect(p, function(p) -- inferred equivalent call
		for k, v in signal(p) do
			if v.getIsDestroyed(p) then
				destroyByKey(k)
			end
		end
	end)

	createEffect(p, function(p) -- inferred equivalent call
		for _, v in signal(p) do
			local isPlaying = v.getIsPlaying(p)

			local result = Cryo.List.find(signal2(p), v)
			local flag = result ~= nil

			if flag and not isPlaying then
				fn2(function(p)
					return Cryo.List.removeIndex(p, result)
				end)
			elseif isPlaying and not flag then
				fn2(function(p)
					return Cryo.List.join(p, { v })
				end)
			end
		end
	end)

	createEffect(p, function(p) -- inferred equivalent call
		local volume = volumeStore.getVolume(p)
		for _, v in signal(p) do
			v.setVolume(volume)
		end
	end)

	createEffect(p, function(p) -- inferred equivalent call
		local result = computed(p)
		if result and result.getIsElapsed(p) and computed2(p) then
			local nextSong = getNextSong() -- inferred equivalent call
			if nextSong then
				nextSong.play()
			end
		end
	end)

	return {
		getAudioStores = signal,
		stopAll = stopAll,
		pauseAll = pauseAll,
		getLastPlayedAudioStore = computed,
		getOrCreateAudioStore = getOrCreateAudioStore,
		getPlayingAudioStores = signal2,
		destroyAudioStore = destroyAudioStore,
		destroy = destroy,
		getGlobalVolume = volumeStore.getVolume,
		setGlobalVolume = volumeStore.setVolume,
		mute = volumeStore.mute,
		unmute = volumeStore.unmute,
		getIsMuted = volumeStore.getIsMuted,

		hasNextSong = computed2,
		hasPrevSong = computed3,
		playNextSong = playNextSong,
		playPrevSong = playPrevSong,
		setPlaylist = playlistStore.set,
	}
end

return createAudioPlaybackStore