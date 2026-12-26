local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Signals = require(parent.Signals)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)
local classifyTTSError = require(MomentsCreation.Audio.classifyTTSError)
local normalizeWaveform = require(MomentsCreation.Audio.normalizeWaveform)

local GetFIntMomentsTTSWaveformSamplesPerSecond = require(MomentsCreation.Flags.GetFIntMomentsTTSWaveformSamplesPerSecond)
local GetFIntMomentsTTSWaveformMinSamples = require(MomentsCreation.Flags.GetFIntMomentsTTSWaveformMinSamples)
local GetFIntMomentsTTSWaveformMaxSamples = require(MomentsCreation.Flags.GetFIntMomentsTTSWaveformMaxSamples)
local MomentsCommon = require(parent.MomentsCommon)
local audioDuckingFastInts = MomentsCommon.Media.audioDuckingFastInts

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local createSignal = Signals.createSignal

local function defaultCreateTtsInstance(parent): Instance?
	if not game:GetEngineFeature("TextToSpeechPlatformPreview") then
		return nil
	end

	if parent == nil then
		local localPlayer = Players.LocalPlayer
		if localPlayer == nil then
			return nil
		end
		parent = localPlayer:FindFirstChildOfClass("PlayerGui")
		if parent == nil then
			return nil
		end
	end

	local ttsSharedGraph = Instance.new("Folder")
	ttsSharedGraph.Name = "TTSSharedGraph"

	local audioTextToSpeech = Instance.new("AudioTextToSpeech")
	audioTextToSpeech.Volume = audioDuckingFastInts.getTtsVolume()
	audioTextToSpeech.Parent = ttsSharedGraph

	local audioDeviceOutput = Instance.new("AudioDeviceOutput")
	audioDeviceOutput.Parent = ttsSharedGraph

	local wire = Instance.new("Wire")
	wire.SourceInstance = audioTextToSpeech
	wire.TargetInstance = audioDeviceOutput
	wire.Parent = ttsSharedGraph

	ttsSharedGraph.Parent = parent

	return audioTextToSpeech
end

local function createTTSAudioManager(callback, parent)
	local fn = callback or function()
		return defaultCreateTtsInstance(parent)
	end

	local signal, fn2 = createSignal("idle")
	local signal2, fn3 = createSignal(nil)
	local signal3, fn4 = createSignal(0)
	local signal4, fn5 = createSignal(0)
	local signal5, fn6 = createSignal(false)
	local signal6, fn7 = createSignal("")
	local signal7, fn8 = createSignal(0)
	local signal8, fn9 = createSignal({})

	local v
	local parent2
	local count = 0
	local renderSteppedConnection
	local endedConnection
	local flag = false

	local function stopTimeTracking() -- 6 equivalent calls inferred from this helper
		if renderSteppedConnection then
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end
	end

	local function startTimeTracking() -- 1 equivalent call inferred from this helper
		stopTimeTracking() -- inferred equivalent call
		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			if v then
				fn5(v.TimePosition)
			end
		end)
	end

	local function ensureGraph() -- 1 equivalent call inferred from this helper
		if v ~= nil then
			return v
		end

		local result = fn()
		if result == nil then
			return nil
		end

		v = result

		parent2 = result.Parent

		endedConnection = result.Ended:Connect(function()
			if flag then
				return
			end
			fn2("ready")
			fn5(0)
			stopTimeTracking() -- inferred equivalent call
		end)

		return result
	end

	local function failGeneration(message)
		fn7("")
		fn8(0)
		fn6(false)
		fn4(0)
		fn9({})
		fn3(message)
		fn2("error")
	end

	local function generate(text: string, voiceId: number)
		if flag then
			return
		end

		if text == signal6(false) and voiceId == signal7(false) and signal(false) ~= "error" then
			return
		end
		local graph = ensureGraph() -- inferred equivalent call
		if not graph then
			fn3("failure")
			fn2("error")
			return
		end

		count += 1
		local thisCount = count

		graph:Pause()
		stopTimeTracking() -- inferred equivalent call
		fn3(nil)
		fn2("loading")
		fn5(0)
		fn9({})

		fn7("")
		fn8(0)

		task.spawn(function()
			if flag then
				return
			end

			graph.Text = text
			graph.VoiceId = tostring(voiceId)

			local success, result = pcall(function()
				return graph:LoadPlatformAsync()
			end)

			if flag or count ~= thisCount then
				return
			end

			if not success then
				failGeneration(classifyTTSError(result))
				return
			end

			if result == Enum.AssetFetchStatus.Success then
				local clamped = math.clamp(
					math.round(graph.TimeLength * GetFIntMomentsTTSWaveformSamplesPerSecond()),
					GetFIntMomentsTTSWaveformMinSamples(),
					GetFIntMomentsTTSWaveformMaxSamples()
				)

				local success2, result2 = pcall(function()
					return graph:GetWaveformAsync(NumberRange.new(0, graph.TimeLength), clamped)
				end)
				if flag or count ~= thisCount then
					return
				end

				fn7(text)
				fn8(voiceId)
				fn4(graph.TimeLength)
				fn6(true)
				fn5(0)
				if success2 and type(result2) == "table" then
					fn9(normalizeWaveform(result2))
				end
				fn2("ready")
			else
				failGeneration("failure")
			end
		end)
	end

	local function play()
		if flag then
			return
		end
		local v2 = v
		if v2 and v2.IsLoaded then
			v2:Play()
			fn2("playing")
			startTimeTracking() -- inferred equivalent call
		end
	end

	local function pause()
		if flag then
			return
		end
		local v2 = v
		if v2 then
			v2:Pause()
			stopTimeTracking() -- inferred equivalent call
			if signal(false) == "playing" then
				fn2("ready")
			end
		end
	end

	local function seek(value: number)
		if flag then
			return
		end
		local v2 = v
		if v2 then
			local timePosition = math.clamp(value, 0, signal3(false))
			v2.TimePosition = timePosition
			fn5(timePosition)
		end
	end

	local function setVolume(volume: number)
		if flag then
			return
		end
		local v2 = v
		if v2 then
			v2.Volume = volume
		end
	end

	local function reset()
		if flag then
			return
		end

		count += 1
		if v then
			v:Pause()
		end
		stopTimeTracking() -- inferred equivalent call
		fn3(nil)
		fn2("idle")
		fn5(0)
		fn4(0)
		fn6(false)
		fn7("")
		fn8(0)
		fn9({})
	end

	local function destroy()
		if flag then
			return
		end
		flag = true
		stopTimeTracking() -- inferred equivalent call

		if endedConnection then
			endedConnection:Disconnect()
			endedConnection = nil
		end

		if parent2 then
			parent2:Destroy()
			parent2 = nil
		end

		v = nil
	end

	return {
		getState = signal,
		getErrorReason = signal2,
		getTimeLength = signal3,
		getTimePosition = signal4,
		getIsLoaded = signal5,
		getLoadedText = signal6,
		getLoadedVoiceId = signal7,
		getWaveform = signal8,
		generate = generate,
		play = play,
		pause = pause,
		seek = seek,
		setVolume = setVolume,
		reset = reset,
		destroy = destroy,
	}
end

return createTTSAudioManager