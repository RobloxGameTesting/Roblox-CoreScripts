local MediaPlayback = script:FindFirstAncestor("MediaPlayback")

local Signals = require(MediaPlayback.Parent.Signals)
local SignalsExperimental = require(MediaPlayback.Parent.SignalsExperimental)

local enableAudioPlaybackInApp = require(MediaPlayback.Common.enableAudioPlaybackInApp)
local createAudioSystem = require(MediaPlayback.Stores.getAudioPlaybackStore.createAudioSystem)
local createVolumeStore = require(MediaPlayback.Stores.getAudioPlaybackStore.createVolumeStore)
local types = require(MediaPlayback.Stores.getAudioPlaybackStore.types)

local createSignal = Signals.createSignal
local createEffect = Signals.createEffect
local onDisposed = SignalsExperimental.onDisposed

local functions = {
	spawn = function(callback): thread
		return task.spawn(callback)
	end,
	wait = function(duration): number
		return task.wait(duration)
	end,
}

local function createAudioStore(assetId, usePreview: boolean?, p)
	local v = p or functions
	local signal, fn = createSignal(0)
	local signal2, fn2 = createSignal(0)
	local signal3, fn3 = createSignal(false)
	local signal4, fn4 = createSignal(false)
	local signal5, fn5 = createSignal(false)
	local signal6, fn6 = createSignal(false)

	local effects = {}

	local volumeStore = createVolumeStore()

	enableAudioPlaybackInApp()

	local audioSystem = createAudioSystem(assetId, usePreview)
	local audioPlayer = audioSystem.audioPlayer

	local function play()
		fn3(true)
		fn4(false)
		audioPlayer.PlaybackSpeed = 1
	end

	local function pause() -- 1 equivalent call inferred from this helper
		fn3(false)
		audioPlayer.PlaybackSpeed = 0
	end

	local function stop() -- 1 equivalent call inferred from this helper
		pause() -- inferred equivalent call
		audioPlayer.TimePosition = 0
		fn2(0)
	end

	local function seek(value: number)
		local timePosition = math.clamp(value, 0, audioPlayer.TimeLength)
		audioPlayer.TimePosition = timePosition
		fn2(timePosition)
	end

	audioPlayer:GetPropertyChangedSignal("TimeLength"):Connect(function()
		fn(audioPlayer.TimeLength)
	end)
	fn(audioPlayer.TimeLength)

	audioPlayer:GetPropertyChangedSignal("IsReady"):Connect(function()
		fn6(audioPlayer.IsReady)
	end)
	fn6(audioPlayer.IsReady)

	table.insert(
		effects,
		createEffect(function(p)
			if signal3(p) then
				if not audioPlayer.IsPlaying then
					audioPlayer:Play()
				end

				local running = true

				v.spawn(function()
					while running do
						if not audioPlayer.IsPlaying then
							fn4(true)
							stop() -- inferred equivalent call
							break
						end

						fn2(audioPlayer.TimePosition)
						v.wait(0.0625)
					end
				end)

				onDisposed(p, function()
					running = false
				end)
			end
		end)
	)

	table.insert(
		effects,
		createEffect(function(p)
			audioPlayer.Volume = volumeStore.getVolume(p)
		end)
	)

	local function destroy()
		audioSystem.destroy()
		for _, effect in effects do
			effect()
		end
		fn5(true)
	end

	return {
		assetId = assetId,
		usePreview = usePreview,
		getDuration = signal,
		getElapsed = signal2,
		getIsPlaying = signal3,
		getIsElapsed = signal4,
		getIsDestroyed = signal5,
		getIsLoaded = signal6,
		destroy = destroy,
		play = play,
		pause = pause,
		stop = stop,
		seek = seek,
		getIsMuted = volumeStore.getIsMuted,
		getVolume = volumeStore.getVolume,
		mute = volumeStore.mute,
		setVolume = volumeStore.setVolume,
		unmute = volumeStore.unmute,
	}
end

return createAudioStore