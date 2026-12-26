local MomentsCommon = script:FindFirstAncestor("MomentsCommon")

local audioDuckingFastInts = require(MomentsCommon.Media.audioDuckingFastInts)

local function createAudioGraph(parent, targetInstance, options)
	local options2 = options or {}

	local masterVolume = if options2.masterVolume ~= nil then options2.masterVolume else 0.2
	local enableDucking = options2.enableDucking == true

	local masterFader = Instance.new("AudioFader")
	masterFader.Name = "MasterFader"
	masterFader.Volume = masterVolume
	masterFader.Parent = parent

	local wire = Instance.new("Wire")
	wire.SourceInstance = masterFader
	wire.TargetInstance = targetInstance
	wire.Parent = masterFader

	local targetInstance2
	if enableDucking then
		local compressorParams = audioDuckingFastInts.getCompressorParams()
		local duckCompressor = Instance.new("AudioCompressor")
		duckCompressor.Name = "DuckCompressor"
		duckCompressor.Threshold = compressorParams.threshold
		duckCompressor.Ratio = compressorParams.ratio
		duckCompressor.Attack = compressorParams.attack
		duckCompressor.Release = compressorParams.release
		duckCompressor.MakeupGain = compressorParams.makeupGain
		duckCompressor.Parent = parent
		targetInstance2 = duckCompressor

		local wire2 = Instance.new("Wire")
		wire2.SourceInstance = duckCompressor
		wire2.TargetInstance = masterFader
		wire2.Parent = duckCompressor
	end

	local valuesByKey = {}
	local masterMuted = false

	local flag = false

	local function applyStem(data) -- 2 equivalent calls inferred from this helper
		data.fader.Volume = if data.muted then 0 else data.targetVolume
	end

	local function removeStem(key: string) -- 1 equivalent call inferred from this helper
		local value = valuesByKey[key]
		if not value then
			return
		end
		valuesByKey[key] = nil

		value.fader:Destroy()
	end

	local function addStem(key: string, sourceInstance, value: number?, value2: string?)
		assert(not flag, "createAudioGraph: addStem after dispose")
		assert(not valuesByKey[key], `createAudioGraph: stem "{key}" already added`)

		local v = value2 or "input"

		local v2 = value or 1

		local audioFader = Instance.new("AudioFader")
		audioFader.Name = `Stem_{key}`
		audioFader.Volume = v2
		audioFader.Parent = parent

		local wire = Instance.new("Wire")
		wire.SourceInstance = sourceInstance
		wire.TargetInstance = audioFader
		wire.Parent = audioFader

		if enableDucking and v == "sidechain" then
			local wire2 = Instance.new("Wire")
			wire2.SourceInstance = audioFader
			wire2.TargetInstance = masterFader
			wire2.Parent = audioFader

			local wire3 = Instance.new("Wire")
			wire3.SourceInstance = sourceInstance
			wire3.TargetInstance = targetInstance2
			wire3.TargetName = "Sidechain"
			wire3.Parent = audioFader
		elseif enableDucking then
			local wire2 = Instance.new("Wire")
			wire2.SourceInstance = audioFader
			wire2.TargetInstance = targetInstance2
			wire2.Parent = audioFader
		else
			local wire2 = Instance.new("Wire")
			wire2.SourceInstance = audioFader
			wire2.TargetInstance = masterFader
			wire2.Parent = audioFader
		end

		valuesByKey[key] = {
			fader = audioFader,
			targetVolume = v2,
			muted = false,
		}

		return function()
			removeStem(key) -- inferred equivalent call
		end
	end

	local function setVolume(key: string, targetVolume: number)
		assert(not flag, "createAudioGraph: setVolume after dispose")
		local value = valuesByKey[key]
		assert(value, `createAudioGraph: no stem "{key}"`)
		value.targetVolume = targetVolume
		applyStem(value) -- inferred equivalent call
	end

	local function setMuted(key: string, muted: boolean)
		assert(not flag, "createAudioGraph: setMuted after dispose")
		local value = valuesByKey[key]
		assert(value, `createAudioGraph: no stem "{key}"`)
		value.muted = muted
		applyStem(value) -- inferred equivalent call
	end

	local function setMasterMuted(masterMuted2: boolean)
		assert(not flag, "createAudioGraph: setMasterMuted after dispose")
		masterMuted = masterMuted2
		masterFader.Volume = if masterMuted2 then 0 else masterVolume
	end

	local function getMasterMuted()
		return masterMuted
	end

	local function getOutput()
		return targetInstance
	end

	local function dispose()
		if flag then
			return
		end
		flag = true
		for _, value in valuesByKey do
			value.fader:Destroy()
		end
		table.clear(valuesByKey)

		if targetInstance2 ~= nil then
			targetInstance2:Destroy()
		end

		masterFader:Destroy()
	end

	return {
		addStem = addStem,
		setVolume = setVolume,
		setMuted = setMuted,
		setMasterMuted = setMasterMuted,
		getMasterMuted = getMasterMuted,
		getOutput = getOutput,
		dispose = dispose,
	}
end

return createAudioGraph