local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Signals = require(parent.Signals)

local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)

local createSignal = Signals.createSignal

local function createCapturePreviewController(p, callback, callback2)
	local signal, setPosition = createSignal(0)
	local signal2, setDuration = createSignal(0)
	local signal3, setTimeLength = createSignal(0)
	local signal4, setIsPlaying = createSignal(true)
	local signal5, fn = createSignal(false)
	local signal6, setReadiness = createSignal("Loading")

	local signal7, setMediaController = createSignal(nil)

	local v

	local function bindEngine(p)
		v = p
		if p ~= nil then
			if signal4(false) then
				p.play()
			else
				p.pause()
			end
		end
	end

	local function getRegion(p) -- 3 equivalent calls inferred from this helper
		return if callback ~= nil then callback(p) else nil
	end

	local function getMusic(p)
		return if callback2 ~= nil then callback2(p) else nil
	end

	local function getDuration(seconds)
		local result = signal7(seconds)
		if result ~= nil then
			return result.getState(seconds).duration
		end
		local region = getRegion(seconds) -- inferred equivalent call
		if region ~= nil then
			return math.max(0, region.endTime - region.startTime)
		end
		return signal2(seconds)
	end

	local function getTimeLength(p)
		local result = signal7(p)
		if result ~= nil then
			return result.getState(p).timeLength
		end
		return signal3(p)
	end

	local function getPosition(p)
		local result = signal7(p)
		if result ~= nil then
			return result.getPosition(p)
		end
		local region = getRegion(p) -- inferred equivalent call
		if region ~= nil then
			local max = math.max(0, region.endTime - region.startTime)
			return math.clamp(signal(p) - region.startTime, 0, max)
		end
		return signal(p)
	end

	local function getIsPlaying(p)
		local result = signal7(p)
		if result ~= nil then
			return result.getState(p).isPlaying
		end
		return signal4(p)
	end

	local function getIsMuted(p) -- 1 equivalent call inferred from this helper
		local result = signal7(p)
		if result ~= nil then
			return result.getState(p).isMuted
		end
		return signal5(p)
	end

	local function getReadiness(p)
		local result = signal7(p)
		if result ~= nil then
			return result.getState(p).readiness
		end
		return signal6(p)
	end

	local function play()
		local result = signal7(false)
		if result ~= nil then
			if not result.getState(false).isPlaying then
				result.play()
			end
			return
		end
		if signal4(false) then
			return
		end
		setIsPlaying(true)
		if v ~= nil then
			v.play()
		end
	end

	local function pause() -- 1 equivalent call inferred from this helper
		local result = signal7(false)
		if result ~= nil then
			result.pause()
			return
		end
		if not signal4(false) then
			return
		end
		setIsPlaying(false)
		if v ~= nil then
			v.pause()
		end
	end

	local function toggle()
		local result = signal7(false)
		if result ~= nil then
			result.toggle()
			return
		end
		if signal4(false) then
			pause() -- inferred equivalent call
		else
			play()
		end
	end

	local function setMuted(muted: boolean) -- 1 equivalent call inferred from this helper
		local result = signal7(false)
		if result ~= nil then
			result.audio.setMasterMuted(muted)
			return
		end
		fn(muted)
		if v ~= nil and v.setMuted ~= nil then
			v.setMuted(muted)
		end
	end

	local function toggleMute()
		setMuted(not getIsMuted(false)) -- inferred equivalent call
	end

	local function seek(p: number)
		local result = signal7(false)
		if result ~= nil then
			result.seek(p)
			return
		end
		local region = getRegion(false) -- inferred equivalent call
		local sum = p + (if region ~= nil then region.startTime else 0)
		setPosition(sum)
		if v ~= nil then
			v.seek(sum)
		end
	end

	local function setRegion(region)
		local result = signal7(false)
		if result ~= nil then
			result.setRegion(region)
		end
	end

	return {
		getCapture = p.getSelectedCapture,
		getReadiness = getReadiness,
		playback = {
			getPosition = getPosition,
			getDuration = getDuration,
			getTimeLength = getTimeLength,
			getRegion = getRegion,
			getMusic = getMusic,
			getIsPlaying = getIsPlaying,
			getIsMuted = getIsMuted,
			play = play,
			pause = pause,
			toggle = toggle,
			seek = seek,
			setMuted = setMuted,
			toggleMute = toggleMute,
		},

		setMediaController = setMediaController,
		setRegion = setRegion,
		bindEngine = bindEngine,
		setPosition = setPosition,
		setDuration = setDuration,
		setTimeLength = setTimeLength,
		setIsPlaying = setIsPlaying,
		setReadiness = setReadiness,
	}
end

return createCapturePreviewController