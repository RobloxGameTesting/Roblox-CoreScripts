local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local ExpChatShared = require(parent.ExpChatShared)
local result = ExpChatShared.Logger:new("ExpChat/Dictation")

local SharedFlags = require(parent.SharedFlags)
local FFlagExpChatDictationStateStore = SharedFlags.FFlagExpChatDictationStateStore
local FIntDictationTranscriptionTimeoutMs = SharedFlags.FIntDictationTranscriptionTimeoutMs
local FFlagDictationTranscriptionFinished = SharedFlags.FFlagDictationTranscriptionFinished
local GetDictationStateStore = require(ExpChat.Stores.GetDictationStateStore)

local DictationMode = require(script.Parent.DictationMode)
local DictationState = require(script.Parent.DictationState)
local DictationAnalytics = require(script.Parent.DictationAnalytics)
local FFlagExpChatDictationExplicitFinish = require(ExpChat.Flags.FFlagExpChatDictationExplicitFinish)
local useDictationAudioPipeline = require(script.Parent.useDictationAudioPipeline)
local requestMicPermission = require(script.Parent.requestMicPermission)
local requestMicPermission2 = requestMicPermission.requestMicPermission
local PermissionStatus = requestMicPermission.PermissionStatus

local createSignal = Signals.createSignal
local useSignalBinding = SignalsReact.useSignalBinding

local function publishDictationState(dictationState) -- 2 equivalent calls inferred from this helper
	GetDictationStateStore(false).setDictationState(dictationState)
end

local dictationErrorReason = {
	PermissionDenied = "permission_denied",
	TranscriptionFailed = "transcription_failed",
	LanguageUnsupported = "language_unsupported",
	Other = "other",
}

local duration = FIntDictationTranscriptionTimeoutMs / 1000
local options = {
	duration = 10,
	easingStyle = Enum.EasingStyle.Linear,
}

local function formatTime(seconds: number): string
	return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end

local function safeCancelThread(ref) -- 7 equivalent calls inferred from this helper
	if ref.current then
		pcall(task.cancel, ref.current)
		ref.current = nil
	end
end

local function startCountdownTimer(ref, setState) -- 1 equivalent call inferred from this helper
	safeCancelThread(ref) -- inferred equivalent call
	ref.current = task.spawn(function()
		for i = 1, 10 do
			task.wait(1)
			setState(10 - i)
		end
	end)
end

local function useDictation(current)
	local result2 = React.useMemo(function()
		local signal, set = createSignal(DictationState.Idle)
		return { get = signal, set = set }
	end, {})
	local get = result2.get
	local set = result2.set

	local dictationAudioPipeline = useDictationAudioPipeline()

	local state, setState = React.useBinding(0)
	local countdownProgress, fn = ReactOtter.useAnimatedBinding(0)

	local isRecording = useSignalBinding(function(p)
		return get(p) == DictationState.Recording
	end)
	local isTranscribing = useSignalBinding(function(p)
		return get(p) == DictationState.Transcribing
	end)
	local isBusy = useSignalBinding(function(p): boolean
		local result = get(p)
		return result == DictationState.Recording or result == DictationState.Transcribing
	end)
	local isIdle = useSignalBinding(function(p)
		return get(p) == DictationState.Idle
	end)
	local isNotRecording = useSignalBinding(function(p)
		return get(p) ~= DictationState.Recording
	end)
	local isListening = useSignalBinding(function(p)
		return get(p) == DictationState.Listening
	end)
	local isAudioActive = useSignalBinding(function(p): boolean
		local result = get(p)
		return result == DictationState.Recording or result == DictationState.Listening
	end)

	local ref = React.useRef(current)
	ref.current = current

	local ref2 = React.useRef(false)

	local ref3 = React.useRef(false)

	local ref4 = if FFlagDictationTranscriptionFinished then React.useRef(nil) else nil

	local ref5 = React.useRef(nil)
	local ref6 = React.useRef(nil)

	local ref7 = React.useRef(0)

	local ref8 = React.useRef(nil)

	local function transitionTo(dictationState)
		local result = get(false)
		set(dictationState)

		local isRecording = dictationState == DictationState.Recording
			or dictationState == DictationState.Transcribing
			or dictationState == DictationState.Listening
		if isRecording ~= ref2.current then
			ref2.current = isRecording
			local current = ref.current
			if current ~= nil and current.onActivityChanged ~= nil then
				current.onActivityChanged(isRecording)
			end
		end

		if dictationState ~= result then
			if FFlagExpChatDictationStateStore then
				publishDictationState(dictationState) -- inferred equivalent call
			end
			local current = ref.current
			if current ~= nil and current.onStateChanged ~= nil then
				current.onStateChanged(dictationState)
			end
		end
	end

	local function fullCleanup(flag: boolean?) -- 6 equivalent calls inferred from this helper
		dictationAudioPipeline.stop(flag)
		safeCancelThread(ref6) -- inferred equivalent call
		safeCancelThread(ref5) -- inferred equivalent call
		fn(ReactOtter.instant(0))
	end

	local function handleError(p, p2: string, p3: string?)
		result:warning("Dictation: {} ({})", p2, p)
		local mode = ref8.current and ref8.current.mode or nil
		fullCleanup(nil) -- inferred equivalent call
		transitionTo(DictationState.Idle)
		local current = ref.current
		if current ~= nil and current.onError ~= nil then
			if FFlagDictationTranscriptionFinished and p3 ~= nil then
				current.onError(mode, p, p3)
			else
				current.onError(mode, p)
			end
		end
		ref8.current = nil
	end

	React.useEffect(function()
		return function()
			ref7.current += 1
			safeCancelThread(ref6) -- inferred equivalent call
			safeCancelThread(ref5) -- inferred equivalent call
			if get(false) ~= DictationState.Idle then
				if FFlagExpChatDictationStateStore then
					publishDictationState(DictationState.Idle) -- inferred equivalent call
				end
				local current = ref.current
				if current ~= nil and current.onStateChanged ~= nil then
					current.onStateChanged(DictationState.Idle)
				end
			end
		end
	end, { get })

	local function emitRecordingStop(p, p2: number?) -- 8 equivalent calls inferred from this helper
		local current = ref8.current
		local refCurrent = ref.current
		if refCurrent == nil or refCurrent.onRecordingStop == nil or current == nil or current.startedAt == nil then
			return
		end
		refCurrent.onRecordingStop(current.mode, p, os.clock() - current.startedAt, p2)
	end

	local ref9 = React.useRef(nil)
	local callback = React.useCallback(function(p)
		local v = p or DictationAnalytics.TriggerTypes.UserManual
		local result3 = get(false)

		if FFlagExpChatDictationExplicitFinish and v == DictationAnalytics.TriggerTypes.SafetyIntervention then
			ref7.current += 1
			dictationAudioPipeline.discardPending()
			if result3 == DictationState.Recording or result3 == DictationState.Transcribing then
				return
			end
			fullCleanup(true) -- inferred equivalent call
			transitionTo(DictationState.Idle)
			emitRecordingStop(v) -- inferred equivalent call
			ref8.current = nil
			return
		end

		local isUserManual = FFlagExpChatDictationExplicitFinish
			and result3 == DictationState.Listening
			and v == DictationAnalytics.TriggerTypes.UserManual
		if result3 == DictationState.Listening and not isUserManual then
			result:debug("Dictation: exited continuous mode")
			fullCleanup(true) -- inferred equivalent call
			transitionTo(DictationState.Idle)
			emitRecordingStop(v) -- inferred equivalent call
			ref8.current = nil
			return
		end
		if result3 ~= DictationState.Recording and not isUserManual then
			return
		end

		safeCancelThread(ref6) -- inferred equivalent call
		safeCancelThread(ref5) -- inferred equivalent call

		if not ref3.current then
			result:debug("Dictation: no voice activity, returning to idle")
			fullCleanup(nil) -- inferred equivalent call
			transitionTo(DictationState.Idle)
			emitRecordingStop(v) -- inferred equivalent call
			ref8.current = nil
			return
		end

		if dictationAudioPipeline.audioDeviceInputRef.current then
			dictationAudioPipeline.audioDeviceInputRef.current.Muted = true
		end
		if FFlagExpChatDictationExplicitFinish and not dictationAudioPipeline.finishInput() then
			result:warning("Dictation: explicit finish unavailable, waiting for muted input to end speech")
		end

		if isUserManual then
			dictationAudioPipeline.drain(duration)
			transitionTo(DictationState.Idle)
			emitRecordingStop(v) -- inferred equivalent call
			ref8.current = nil
			return
		end

		local current = if FFlagDictationTranscriptionFinished then ref4.current else nil
		if current ~= nil then
			emitRecordingStop(v) -- inferred equivalent call
			handleError(
				dictationErrorReason.TranscriptionFailed,
				"transcription finished without text: " .. current,
				current
			)
			return
		end

		transitionTo(DictationState.Transcribing)
		result:debug("Dictation: stopped recording, waiting for transcription")
		emitRecordingStop(v) -- inferred equivalent call

		ref6.current = task.delay(duration, function()
			handleError(dictationErrorReason.TranscriptionFailed, "transcription timed out")
		end)
	end, { dictationAudioPipeline, get })
	ref9.current = callback

	local startDictation = React.useCallback(function(mode)
		if get(false) ~= DictationState.Idle then
			return
		end
		ref8.current = { mode = mode }

		ref7.current += 1
		local current = ref7.current

		local function doStartStandard()
			ref3.current = false
			local current = if FFlagDictationTranscriptionFinished then ref8.current else nil
			if FFlagDictationTranscriptionFinished then
				ref4.current = nil
			end

			local success, result3 = pcall(function()
				dictationAudioPipeline.start({
					onTranscription = function(p: string)
						result:debug("Dictation: received transcription: {}", p)
						if get(false) == DictationState.Recording then
							emitRecordingStop(DictationAnalytics.TriggerTypes.AutoPause, #p) -- inferred equivalent call
						end
						fullCleanup(nil) -- inferred equivalent call
						transitionTo(DictationState.Idle)
						local current = ref.current
						if current ~= nil and current.onTranscription ~= nil then
							current.onTranscription(p, DictationMode.Standard)
						end
						ref8.current = nil
					end,

					onSpeechStarted = function()
						ref3.current = true
						if FFlagDictationTranscriptionFinished then
							ref4.current = nil
						end
					end,

					onTranscriptionFinished = if FFlagDictationTranscriptionFinished
						then function(kind: string, p: number)
							if ref8.current ~= current or kind == "text" then
								return
							end
							local result = get(false)
							if result == DictationState.Recording then
								ref4.current = if p == 0 then kind else nil
							elseif result == DictationState.Transcribing and p == 0 then
								handleError(
									dictationErrorReason.TranscriptionFailed,
									"transcription finished without text: " .. kind,
									kind
								)
							end
						end
						else nil,

					onError = function(message: string)
						handleError(dictationErrorReason.TranscriptionFailed, message)
					end,
				})
			end)

			if success then
				transitionTo(DictationState.Recording)
				if ref8.current then
					ref8.current.startedAt = os.clock()
				end
				local refCurrent = ref.current
				if refCurrent and refCurrent.onRecordingStart then
					refCurrent.onRecordingStart(DictationMode.Standard, DictationAnalytics.TriggerTypes.UserManual)
				end
				setState(10)

				fn(ReactOtter.instant(1))
				task.defer(function()
					fn(ReactOtter.ease(0, options))
				end)
				result:debug("Dictation: started recording")

				startCountdownTimer(ref5, setState) -- inferred equivalent call

				ref6.current = task.delay(10, function()
					result:debug("Dictation: max recording time reached, stopping")
					if ref9.current then
						ref9.current(DictationAnalytics.TriggerTypes.TimeUp)
					end
				end)
			else
				handleError(dictationErrorReason.Other, "failed to start recording: " .. tostring(result3))
			end
		end

		local function doStartContinuous()
			local current = ref8.current
			if FFlagExpChatDictationExplicitFinish then
				ref3.current = false
			end
			local success, result3 = pcall(function()
				dictationAudioPipeline.start({
					onTranscription = function(p: string)
						result:debug("Dictation: continuous utterance: {}", p)
						local current = ref.current
						if current ~= nil and current.onTranscription ~= nil then
							current.onTranscription(p, DictationMode.Continuous)
						end
					end,
					onSpeechStarted = function()
						if FFlagExpChatDictationExplicitFinish and ref8.current ~= current then
							return
						end
						if FFlagExpChatDictationExplicitFinish then
							ref3.current = true
						end
						local refCurrent = ref.current
						if refCurrent ~= nil and refCurrent.onSpeechStarted ~= nil then
							refCurrent.onSpeechStarted(DictationMode.Continuous)
						end
					end,
					onError = function(message: string)
						if FFlagExpChatDictationExplicitFinish and ref8.current ~= current then
							return
						end

						handleError(dictationErrorReason.TranscriptionFailed, message)
					end,
				}, { continuous = true })
			end)

			if success then
				transitionTo(DictationState.Listening)
				if ref8.current then
					ref8.current.startedAt = os.clock()
				end
				local refCurrent = ref.current
				if refCurrent and refCurrent.onRecordingStart then
					refCurrent.onRecordingStart(DictationMode.Continuous, DictationAnalytics.TriggerTypes.UserManual)
				end
				result:debug("Dictation: entered continuous mode")
			else
				handleError(dictationErrorReason.Other, "failed to enter continuous mode: " .. tostring(result3))
			end
		end

		local function isStalePermissionRequest(): boolean -- 2 equivalent calls inferred from this helper
			return ref7.current ~= current
		end

		requestMicPermission2()
			:andThen(function(p)
				if isStalePermissionRequest() then -- inferred equivalent call
					return
				end
				local current = ref.current
				if current ~= nil and current.onPermissionResolved ~= nil then
					current.onPermissionResolved(p.status, mode)
				end
				if p.status == PermissionStatus.Denied then
					handleError(
						dictationErrorReason.PermissionDenied,
						if p.error then "microphone permission denied: " .. p.error else "microphone permission denied"
					)

					return
				end
				if mode == DictationMode.Continuous then
					doStartContinuous()
				else
					doStartStandard()
				end
			end)
			:catch(function(err)
				if isStalePermissionRequest() then -- inferred equivalent call
					return
				end

				handleError(dictationErrorReason.PermissionDenied, "mic permission request failed: " .. tostring(err))
			end)
	end, { dictationAudioPipeline, get })

	local cancel = React.useCallback(function()
		result:debug("Dictation: cancelled")

		ref7.current += 1
		fullCleanup(true) -- inferred equivalent call
		transitionTo(DictationState.Idle)
		emitRecordingStop(DictationAnalytics.TriggerTypes.UserManual) -- inferred equivalent call
		ref8.current = nil
	end, {})

	local countdownText = state:map(function(value: number)
		return formatTime(value)
	end)

	local bindings = React.useMemo(
		function()
			return {
				isRecording = isRecording,
				isNotRecording = isNotRecording,
				isTranscribing = isTranscribing,
				isBusy = isBusy,
				isIdle = isIdle,
				isListening = isListening,
				isAudioActive = isAudioActive,
				countdownText = countdownText,
				countdownProgress = countdownProgress,
			}
		end,
		{
			countdownText,
			countdownProgress,
			isAudioActive,
			isBusy,
			isIdle,
			isListening,
			isNotRecording,
			isRecording,
			isTranscribing,
		}
	)

	return {
		getDictationState = get,
		startDictation = startDictation,
		stopDictation = callback,
		cancel = cancel,
		audioDeviceInput = dictationAudioPipeline.audioDeviceInput,
		bindings = bindings,
	}
end

return {
	useDictation = useDictation,
	DictationState = DictationState,
	DictationErrorReason = dictationErrorReason,
	formatTime = formatTime,
	MAX_RECORDING_SECONDS = 10,
}