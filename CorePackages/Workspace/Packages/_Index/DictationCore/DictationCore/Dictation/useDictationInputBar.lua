local DictationCore = script:FindFirstAncestor("DictationCore")
local parent = DictationCore.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local FFlagMessageComposerDictationNotices = require(parent.SharedFlags).FFlagMessageComposerDictationNotices

local useDictation = require(script.Parent.useDictation)
local DictationMode = require(script.Parent.DictationMode)
local DictationInputMode = require(script.Parent.DictationInputMode)
local requestMicPermission = require(script.Parent.requestMicPermission)
local joinPhrase = require(DictationCore.Utils.joinPhrase)
local useTranscribedSamples = require(DictationCore.UI.useTranscribedSamples)

local useDictation2 = useDictation.useDictation
local DictationState = useDictation.DictationState

local function useDictationInputBar(data)
	local getText = data.getText
	local setText = data.setText
	local onSubmit = data.onSubmit

	local transcribedSamples = useTranscribedSamples()

	local ref = React.useRef(nil)

	local onWaveformSample = React.useCallback(function(current: number, _: number)
		ref.current = current
	end, {})

	local onSpeechStarted = React.useCallback(function(p)
		if p ~= DictationMode.Continuous then
			return
		end
		if ref.current ~= nil then
			transcribedSamples.begin(ref.current)
		end
	end, { transcribedSamples })

	local onActivityChanged = React.useCallback(function(flag: boolean)
		if not flag then
			ref.current = nil
			transcribedSamples.reset()
		end
	end, { transcribedSamples })

	local onTranscription = React.useCallback(function(p: string, p2)
		if p2 == DictationMode.Continuous and ref.current ~= nil then
			transcribedSamples.commit(ref.current)
		end
		local text = getText()
		if text == nil then
			return
		end
		local text2 = joinPhrase(text, p)
		setText(text2)
		if p2 == DictationMode.Continuous then
			onSubmit(text2)
		end
	end, { getText, setText, onSubmit, transcribedSamples })

	local dictation = useDictation2({
		onTranscription = onTranscription,
		onSpeechStarted = onSpeechStarted,
		onActivityChanged = onActivityChanged,
		onError = data.onError,
		onPermissionResolved = if FFlagMessageComposerDictationNotices then data.onPermissionResolved else nil,
		logger = data.logger,
		containerName = data.containerName,
	})

	local signalState = SignalsReact.useSignalState(dictation.getDictationState)
	local isRecording = signalState == DictationState.Recording or signalState == DictationState.Listening

	local hasText = data.hasText
	local isIdle = dictation.bindings.isIdle
	local isMicVisible = React.useMemo(function()
		return React.joinBindings({
			hasText = hasText,
			isIdle = isIdle,
		}):map(function(value)
			return not value.hasText or not value.isIdle
		end)
	end, { hasText, isIdle })
	local isSubmitVisible = React.useMemo(function()
		return isMicVisible:map(function(flag: boolean)
			return not flag
		end)
	end, { isMicVisible })

	return {
		dictation = dictation,
		inputMode = data.inputMode or DictationInputMode.Standard,
		isAudioActive = isRecording,
		isMicVisible = isMicVisible,
		isSubmitVisible = isSubmitVisible,
		onWaveformSample = onWaveformSample,
		transcribedSamplesBinding = transcribedSamples.binding,
	}
end

return useDictationInputBar