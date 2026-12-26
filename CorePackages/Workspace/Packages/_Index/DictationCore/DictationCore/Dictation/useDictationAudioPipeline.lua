local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")

local DictationCore = script:FindFirstAncestor("DictationCore")
local parent = DictationCore.Parent

local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local FFlagDictationAudioDeviceInputEnabled = SharedFlags.FFlagDictationAudioDeviceInputEnabled
local FFlagDictationTranscriptionFinished = SharedFlags.FFlagDictationTranscriptionFinished

local EngineFeatureAudioSpeechToTextTranscriptionFinished = FFlagDictationTranscriptionFinished
	and require(DictationCore.Flags.EngineFeatureAudioSpeechToTextTranscriptionFinished)
local FFlagDictationSendUsageType = require(DictationCore.Flags.FFlagDictationSendUsageType)
local disableDictationVoiceDetection = require(script.Parent.disableDictationVoiceDetection)
local finishDictationInput = require(script.Parent.finishDictationInput)
local prepareDictationInput = require(script.Parent.prepareDictationInput)
local FFlagDictationExplicitFinish = require(DictationCore.Flags.FFlagDictationExplicitFinish)
local FFlagDictationStreamingAudio = require(DictationCore.Flags.FFlagDictationStreamingAudio)
local FFlagDictationMaxRecordingSeconds = require(DictationCore.Flags.FFlagDictationMaxRecordingSeconds)
local setDictationUsageType = require(script.Parent.setDictationUsageType)

local function connectTranscriptionFinished(p, callback) -- 2 equivalent calls inferred from this helper
	if not EngineFeatureAudioSpeechToTextTranscriptionFinished then
		return nil
	end
	local success, result = pcall(function()
		return p.TranscriptionFinished:Connect(
			function(p: string, _: string, p2: number)
				callback(p, p2)
			end
		)
	end)
	return if success then result else nil
end

local function destroyIfExists(p) -- 4 equivalent calls inferred from this helper
	if p.current then
		p.current:Destroy()
		p.current = nil
	end
end

local function disconnectIfExists(connection) -- 5 equivalent calls inferred from this helper
	if connection.current then
		connection.current:Disconnect()
		connection.current = nil
	end
end

local function teardownInstances(data)
	disconnectIfExists(data.textConnection) -- inferred equivalent call
	disconnectIfExists(data.vadConnection) -- inferred equivalent call
	if FFlagDictationTranscriptionFinished then
		disconnectIfExists(data.statusConnection) -- inferred equivalent call
	end
	destroyIfExists(data.wire) -- inferred equivalent call
	destroyIfExists(data.audioSTT) -- inferred equivalent call
	destroyIfExists(data.audioDeviceInput) -- inferred equivalent call
	destroyIfExists(data.container) -- inferred equivalent call
end

local function teardownPending(current)
	for k, item in current do
		pcall(task.cancel, item)
		teardownInstances(k)
		current[k] = nil
	end
end

local function useDictationAudioPipeline()
	local audioDeviceInput, setAudioDeviceInput = React.useState(nil)

	local ref = React.useRef({})
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(nil)
	local ref5 = React.useRef(nil)
	local ref6 = React.useRef(nil)
	local ref7 = React.useRef(nil)

	local ref8 = if FFlagDictationTranscriptionFinished then React.useRef(nil) else nil

	local data = React.useMemo(function()
		return {
			audioDeviceInput = ref2,
			audioSTT = ref3,
			wire = ref4,
			container = ref5,
			textConnection = ref6,
			vadConnection = ref7,
			statusConnection = ref8,
		}
	end, {})

	local stop = React.useCallback(function(flag: boolean?)
		teardownInstances(data)
		if flag then
			teardownPending(ref.current)
		end
		setAudioDeviceInput(nil)
	end, { data })

	local drain = React.useCallback(function(duration: number)
		local data2 = {
			audioDeviceInput = { current = data.audioDeviceInput.current },
			audioSTT = { current = data.audioSTT.current },
			wire = { current = data.wire.current },
			container = { current = data.container.current },
			textConnection = { current = data.textConnection.current },
			vadConnection = { current = data.vadConnection.current },
			statusConnection = if FFlagDictationTranscriptionFinished
				then { current = data.statusConnection.current }
				else data.statusConnection,
		}
		data.audioDeviceInput.current = nil
		data.audioSTT.current = nil
		data.wire.current = nil
		data.container.current = nil
		data.textConnection.current = nil
		data.vadConnection.current = nil
		if FFlagDictationTranscriptionFinished then
			data.statusConnection.current = nil
		end
		disconnectIfExists(data2.vadConnection) -- inferred equivalent call
		ref.current[data2] = task.delay(duration, function()
			ref.current[data2] = nil
			teardownInstances(data2)
		end)
		if FFlagDictationTranscriptionFinished then
			disconnectIfExists(data2.statusConnection) -- inferred equivalent call
			local current = data2.audioSTT.current
			if current then
				data2.statusConnection.current = connectTranscriptionFinished(current, function(_: string, p: number) -- inferred equivalent call
					local entry = ref.current[data2]
					if p == 0 and entry then
						pcall(task.cancel, entry)
						ref.current[data2] = nil
						teardownInstances(data2)
					end
				end)
			end
		end

		setAudioDeviceInput(nil)
	end, { data })

	local start = React.useCallback(
		function(data2, data3)
			local localPlayer = Players.LocalPlayer
			if not localPlayer then
				error("No local player")
			end

			teardownInstances(data)

			local continuous = data3 ~= nil and data3.continuous == true
			local containerName
			if data3 ~= nil and data3.containerName ~= nil then
				containerName = data3.containerName
			else
				containerName = "ExpChatDictation"
			end

			local folder = Instance.new("Folder")
			folder.Name = containerName
			folder.Parent = CoreGui
			data.container.current = folder

			local audioDeviceInput = Instance.new("AudioDeviceInput")
			if FFlagDictationAudioDeviceInputEnabled then
				pcall(function()
					audioDeviceInput.DictationEnabled = true
				end)
			end
			audioDeviceInput.Player = localPlayer
			audioDeviceInput.Muted = false
			if FFlagDictationStreamingAudio and continuous then
				audioDeviceInput.Streaming = true
			end
			audioDeviceInput.Parent = folder
			audioDeviceInput.Active = true
			data.audioDeviceInput.current = audioDeviceInput

			local audioSpeechToText = Instance.new("AudioSpeechToText")
			if FFlagDictationStreamingAudio and continuous then
				audioSpeechToText.Streaming = true
			end

			audioSpeechToText.DictationEnabled = true
			if FFlagDictationSendUsageType then
				setDictationUsageType(audioSpeechToText, continuous, if data3 ~= nil then data3.usageType else nil)
			end
			if
				FFlagDictationExplicitFinish
				and prepareDictationInput(audioSpeechToText)
				and FFlagDictationMaxRecordingSeconds
				and data3 ~= nil
				and data3.disableVoiceDetection == true
			then
				disableDictationVoiceDetection(audioSpeechToText)
			end

			audioSpeechToText.Enabled = true
			audioSpeechToText.Parent = folder
			data.audioSTT.current = audioSpeechToText

			local wire = Instance.new("Wire")
			wire.SourceInstance = audioDeviceInput
			wire.TargetInstance = audioSpeechToText
			wire.Parent = folder
			data.wire.current = wire

			data.textConnection.current = audioSpeechToText:GetPropertyChangedSignal("Text"):Connect(function()
				local text = audioSpeechToText.Text
				if text and text ~= "" then
					if continuous then
						audioSpeechToText.Text = ""
					end
					data2.onTranscription(text)
				end
			end)

			if FFlagDictationTranscriptionFinished and data2.onTranscriptionFinished then
				data.statusConnection.current = connectTranscriptionFinished( -- inferred equivalent call
					audioSpeechToText,
					data2.onTranscriptionFinished
				)
			end

			if data2.onSpeechStarted then
				local onSpeechStarted = data2.onSpeechStarted
				data.vadConnection.current = audioSpeechToText:GetPropertyChangedSignal("VoiceDetected")
					:Connect(function()
						if audioSpeechToText.VoiceDetected then
							onSpeechStarted()
						end
					end)
			end

			setAudioDeviceInput(audioDeviceInput)
			return audioDeviceInput
		end,
		{ data }
	)

	React.useEffect(function()
		return function()
			teardownInstances(data)
			teardownPending(ref.current)
		end
	end, { data })

	return React.useMemo(function()
		return {
			start = start,
			finishInput = function()
				return finishDictationInput(data.audioSTT.current)
			end,
			stop = stop,
			drain = drain,
			discardPending = function()
				teardownPending(ref.current)
			end,
			audioDeviceInput = audioDeviceInput,
			audioDeviceInputRef = ref2,
		}
	end, { start, stop, drain, audioDeviceInput, data })
end

return useDictationAudioPipeline