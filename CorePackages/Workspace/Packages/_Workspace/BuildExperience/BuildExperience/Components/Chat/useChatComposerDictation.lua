local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Constants = require(parent.DictationCore.Constants)
local Signals = require(parent.Signals)
local joinPhrase = require(parent.DictationCore.joinPhrase)
local useDictation = require(parent.DictationCore.useDictation)

local FFlagBuildExperienceComposerDictationSentenceJoin = require(BuildExperience.Flags.FFlagBuildExperienceComposerDictationSentenceJoin)

local FFlagBuildExperienceComposerDictationLongRecording = require(BuildExperience.Flags.FFlagBuildExperienceComposerDictationLongRecording)
local ensureDictationAudio = require(BuildExperience.utils.ensureDictationAudio)
local joinDictatedPhrase = require(BuildExperience.utils.joinDictatedPhrase)
local createComposerDictationTelemetry = require(script.Parent.createComposerDictationTelemetry)

local DictationState = Constants.DictationState

local function useChatComposerDictation(data)
	local getText = data.getText
	local onTextChanged = data.onTextChanged

	local onTranscript = data.onTranscript
	local onEmptyTranscript = data.onEmptyTranscript
	local telemetry = data.telemetry
	local onTranscription = React.useCallback(function(text: string)
		if string.find(text, "%S") == nil then
			if telemetry ~= nil then
				telemetry.logTranscription("empty", 0)
			end
			if onEmptyTranscript ~= nil then
				onEmptyTranscript()
			end
			return
		end

		if onTranscript ~= nil and onTranscript(text) then
			if telemetry ~= nil then
				telemetry.logTranscription("chip_picked", #text)
			end
			return
		end
		local text2 = getText()

		local phrase
		if FFlagBuildExperienceComposerDictationSentenceJoin then
			phrase = joinDictatedPhrase(text2, text)
		else
			phrase = joinPhrase(text2, text)
		end
		onTextChanged(phrase)
		if telemetry ~= nil then
			local len = if string.find(text2, "%S") ~= nil then #text2 else 0

			local len2 = #text
			if FFlagBuildExperienceComposerDictationSentenceJoin then
				local text3 = string.sub(phrase, #text2 + 1)
				len2 = #(string.match(text3, "^%s*(.*)$") or text3)
				if len2 == 0 then
					len2 = #text
				end
			end
			telemetry.markDictatedText(phrase, len2, len)
			telemetry.logTranscription("inserted", #text)
		end
	end, { getText, onTextChanged, onTranscript, onEmptyTranscript, telemetry })

	local state, setState = React.useState(false)
	local ref = React.useRef(false)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(0)
	local function setIsStarting(current: boolean) -- 6 equivalent calls inferred from this helper
		ref3.current += 1
		ref.current = current
		setState(current)
		if current then
			local refCurrent = ref3.current
			task.delay(60, function()
				if ref3.current == refCurrent and ref2.current ~= nil then
					ref2.current()
				end
			end)
		end
	end

	local ref4 = React.useRef(nil)
	local ref5 = React.useRef(false)
	local ref6 = React.useRef(telemetry)
	ref6.current = telemetry
	React.useEffect(function()
		return function()
			ref3.current += 1
			local current = ref4.current
			local refCurrent = ref6.current
			if current ~= nil and not ref5.current and refCurrent ~= nil then
				ref5.current = true
				refCurrent.logRecordingStop("cancelled", os.clock() - current)
			end
		end
	end, {})

	local ref7 = React.useRef(false)

	local ref8 = React.useRef(nil)
	local onNoSpeech = data.onNoSpeech

	local minRecordingSeconds
	if FFlagBuildExperienceComposerDictationLongRecording then
		minRecordingSeconds = data.minRecordingSeconds or 0.8
	else
		minRecordingSeconds = 0
	end

	local function reportNoSpeech(flag: boolean?) -- 2 equivalent calls inferred from this helper
		if telemetry ~= nil then
			telemetry.logTranscription("no_speech", 0)
		end
		if onNoSpeech ~= nil and not flag then
			onNoSpeech()
		end
	end

	local current = useDictation({
		usageType = "build_input_stt",

		maxRecordingSeconds = if FFlagBuildExperienceComposerDictationLongRecording then 30 else nil,

		disableVoiceDetection = if FFlagBuildExperienceComposerDictationLongRecording then true else nil,

		minRecordingSeconds = if FFlagBuildExperienceComposerDictationLongRecording then minRecordingSeconds else nil,
		onTranscription = onTranscription,
		onActivityChanged = function()
			setIsStarting(false) -- inferred equivalent call
		end,
		onError = function(_, p)
			setIsStarting(false) -- inferred equivalent call
			if telemetry ~= nil then
				telemetry.logError(p)
			end
			if data.onError ~= nil then
				data.onError(p)
			end
		end,
		onPermissionResolved = function(p)
			setIsStarting(false) -- inferred equivalent call
			if telemetry ~= nil then
				telemetry.logPermission(p)
			end
			if data.onPermissionResolved ~= nil then
				data.onPermissionResolved(p)
			end
		end,
		onRecordingStart = function()
			ref5.current = false
			ref4.current = os.clock()
			if telemetry ~= nil then
				telemetry.logRecordingStart()
			end
			if data.onRecordingStart ~= nil then
				data.onRecordingStart()
			end
		end,
		onRecordingStop = function(_, p, p2, _, p3)
			setIsStarting(false) -- inferred equivalent call
			ref4.current = nil
			if ref5.current then
				return
			end
			ref5.current = true
			if telemetry ~= nil then
				telemetry.logRecordingStop(ref7.current and "cancelled" or p, p2)
			end
			local current = ref8.current
			if not ref7.current and current ~= nil and current(false) == DictationState.Idle then
				reportNoSpeech(p3 == true) -- inferred equivalent call
			end
		end,

		onNoSpeech = if FFlagBuildExperienceComposerDictationLongRecording
			then function()
				reportNoSpeech(false) -- inferred equivalent call
			end
			else nil,
		containerName = "BuildComposerDictation",
	})

	ref8.current = current.getDictationState
	local startDictation = current.startDictation
	local cancel = current.cancel

	local ref9 = React.useRef(current)
	ref9.current = current
	local clone = React.useMemo(
		function()
			local clone = table.clone(ref9.current)
			function clone.startDictation(p)
				if ref.current then
					return
				end
				local current = ref9.current

				if
					current.getDictationState(false) == DictationState.Idle
					and not current.getIsMicInUseElsewhere(false)
				then
					ensureDictationAudio()
					setIsStarting(true) -- inferred equivalent call
				end
				startDictation(p)
			end
			function clone.cancel()
				ref7.current = true
				cancel()
				ref7.current = false
				setIsStarting(false) -- inferred equivalent call
			end
			return clone
		end,
		{
			current.getDictationState,
			current.getIsMicInUseElsewhere,
			current.stopDictation,
			current.bindings.countdownProgress,
			current.audioDeviceInput,
			startDictation,
			cancel,
		}
	)

	local getDictationState = clone.getDictationState
	local cloneCancel = clone.cancel
	ref2.current = cloneCancel
	React.useEffect(function()
		if data.isDisabled and (state or getDictationState(false) ~= DictationState.Idle) then
			cloneCancel()
		end
	end, { data.isDisabled, state, getDictationState, cloneCancel })

	return clone, state
end

return useChatComposerDictation