local DictationCore = script:FindFirstAncestor("DictationCore")
local parent = DictationCore.Parent

local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local SharedFlags = require(parent.SharedFlags)
local FIntDictationTranscriptionTimeoutMs = SharedFlags.FIntDictationTranscriptionTimeoutMs
local FFlagDictationTranscriptionFinished = SharedFlags.FFlagDictationTranscriptionFinished

local DictationMode = require(script.Parent.DictationMode)
local DictationTriggerTypes = require(script.Parent.DictationTriggerTypes)
local FFlagDictationSharedMic = require(DictationCore.Flags.FFlagDictationSharedMic)
local FFlagDictationSendUsageType = require(DictationCore.Flags.FFlagDictationSendUsageType)
local FFlagDictationExplicitFinish = require(DictationCore.Flags.FFlagDictationExplicitFinish)
local FFlagDictationMaxRecordingSeconds = require(DictationCore.Flags.FFlagDictationMaxRecordingSeconds)
local GetMicStore = require(DictationCore.Stores.GetMicStore)
local useDictationAudioPipeline = require(script.Parent.useDictationAudioPipeline)
local requestMicPermission = require(script.Parent.requestMicPermission)
local requestMicPermission2 = requestMicPermission.requestMicPermission
local PermissionStatus = requestMicPermission.PermissionStatus

local createSignal = Signals.createSignal
local useSignalBinding = SignalsReact.useSignalBinding

local DictationState = require(script.Parent.DictationState)

local DictationErrorReason = require(script.Parent.DictationErrorReason)

local functions = {
	debug = function() end,
	warning = function() end,
}

local duration = FIntDictationTranscriptionTimeoutMs / 1000
local v = {
	duration = 10,
	easingStyle = Enum.EasingStyle.Linear,
}

local function getMaxRecordingSeconds(current): number -- 1 equivalent call inferred from this helper
	if current ~= nil and current.maxRecordingSeconds ~= nil then
		local maxRecordingSeconds = math.floor(current.maxRecordingSeconds)
		if maxRecordingSeconds > 0 then
			return maxRecordingSeconds
		end
	end
	return 10
end

local function formatTime(seconds: number): string
	return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end

local function getSessionUsageType(current) -- 2 equivalent calls inferred from this helper
	if FFlagDictationSendUsageType and current ~= nil then
		return current.usageType
	end
	return nil
end

local function safeCancelThread(ref) -- 7 equivalent calls inferred from this helper
	if ref.current then
		pcall(task.cancel, ref.current)
		ref.current = nil
	end
end

local function startCountdownTimer(ref, setCountdownSeconds, maxRecordingSeconds: number?) -- 1 equivalent call inferred from this helper
	safeCancelThread(ref) -- inferred equivalent call

	local maxRecordingSeconds2 =
		if FFlagDictationMaxRecordingSeconds and maxRecordingSeconds ~= nil then maxRecordingSeconds else 10

	ref.current = task.spawn(function()
		for i = 1, maxRecordingSeconds2 do
			task.wait(1)
			setCountdownSeconds(maxRecordingSeconds2 - i)
		end
	end)
end

local function useDictation(current)
	local result = React.useMemo(function()
		local signal, set = createSignal(DictationState.Idle)
		return { get = signal, set = set }
	end, {})
	local get = result.get
	local set = result.set

	local micStore = GetMicStore(false)
	local holderId = React.useMemo(function()
		return micStore.createHolderId()
	end, { micStore })

	local getIsMicInUseElsewhere = React.useCallback(function(p): boolean
		local holderId2 = micStore.getHolderId(p)
		return holderId2 ~= nil and holderId2 ~= holderId
	end, { micStore, holderId })

	local dictationAudioPipeline = useDictationAudioPipeline()

	local countdownSeconds, setCountdownSeconds = React.useBinding(0)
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

	local function getLogger() -- 13 equivalent calls inferred from this helper
		local current = ref.current
		return current ~= nil and current.logger or functions
	end

	local ref2 = React.useRef(false)

	local ref3 = React.useRef(false)

	local ref4 = if FFlagDictationTranscriptionFinished then React.useRef(nil) else nil

	local ref5 = if FFlagDictationMaxRecordingSeconds then React.useRef(false) else nil

	local ref6 = if FFlagDictationMaxRecordingSeconds then React.useRef(nil) else nil

	local ref7 = React.useRef(nil)
	local ref8 = React.useRef(nil)

	local ref9 = React.useRef(0)

	local ref10 = React.useRef(nil)

	local function transitionTo(p)
		local result = get(false)
		set(p)

		if not FFlagDictationSharedMic and p ~= DictationState.Recording and p ~= DictationState.Listening then
			micStore.drop(holderId)
		end

		local isRecording = p == DictationState.Recording
			or p == DictationState.Transcribing
			or p == DictationState.Listening
		if isRecording ~= ref2.current then
			ref2.current = isRecording
			local current = ref.current
			if current ~= nil and current.onActivityChanged ~= nil then
				current.onActivityChanged(isRecording)
			end
		end

		if p ~= result then
			local current = ref.current
			if current ~= nil and current.onStateChanged ~= nil then
				current.onStateChanged(p)
			end
		end
	end

	local function fullCleanup(flag: boolean?) -- 8 equivalent calls inferred from this helper
		dictationAudioPipeline.stop(flag)
		safeCancelThread(ref8) -- inferred equivalent call
		safeCancelThread(ref7) -- inferred equivalent call
		fn(ReactOtter.instant(0))
	end

	local function handleError(p, p2: string, p3: string?)
		getLogger():warning("Dictation: {} ({})", p2, p) -- inferred equivalent call
		local mode = if ref10.current then ref10.current.mode else nil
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
		ref10.current = nil
	end

	React.useEffect(function()
		return function()
			ref9.current += 1
			safeCancelThread(ref8) -- inferred equivalent call
			safeCancelThread(ref7) -- inferred equivalent call
			if not FFlagDictationSharedMic then
				micStore.drop(holderId)
			end
			if get(false) ~= DictationState.Idle then
				local current = ref.current
				if current ~= nil and current.onStateChanged ~= nil then
					current.onStateChanged(DictationState.Idle)
				end
			end
		end
	end, { get, micStore, holderId })

	local function emitRecordingStop(p, p2: number?, flag: boolean?) -- 9 equivalent calls inferred from this helper
		local current = ref10.current
		local refCurrent = ref.current
		if refCurrent == nil or refCurrent.onRecordingStop == nil or current == nil or current.startedAt == nil then
			return
		end
		refCurrent.onRecordingStop(current.mode, p, os.clock() - current.startedAt, p2, flag)
	end

	local ref11 = React.useRef(nil)
	local callback = React.useCallback(function(p)
		local v = p or DictationTriggerTypes.UserManual
		local result = get(false)
		if FFlagDictationExplicitFinish and v == DictationTriggerTypes.SafetyIntervention then
			ref9.current += 1
			dictationAudioPipeline.discardPending()
			if result == DictationState.Recording or result == DictationState.Transcribing then
				return
			end
			fullCleanup(true) -- inferred equivalent call
			transitionTo(DictationState.Idle)
			emitRecordingStop(v) -- inferred equivalent call
			ref10.current = nil
			return
		end

		local isUserManual = FFlagDictationExplicitFinish
			and result == DictationState.Listening
			and v == DictationTriggerTypes.UserManual
		if result == DictationState.Listening and not isUserManual then
			getLogger():debug("Dictation: exited continuous mode") -- inferred equivalent call
			fullCleanup(true) -- inferred equivalent call
			transitionTo(DictationState.Idle)
			emitRecordingStop(v) -- inferred equivalent call
			ref10.current = nil
			return
		end
		if result ~= DictationState.Recording and not isUserManual then
			return
		end

		safeCancelThread(ref8) -- inferred equivalent call
		safeCancelThread(ref7) -- inferred equivalent call

		if not ref3.current then
			getLogger():debug("Dictation: no voice activity, returning to idle") -- inferred equivalent call
			fullCleanup(nil) -- inferred equivalent call
			transitionTo(DictationState.Idle)
			emitRecordingStop(v) -- inferred equivalent call
			ref10.current = nil
			return
		end

		if FFlagDictationMaxRecordingSeconds and ref5.current and not isUserManual then
			local current = ref10.current
			local minRecordingSeconds
			if ref.current ~= nil then
				minRecordingSeconds = ref.current.minRecordingSeconds
			end

			if
				minRecordingSeconds ~= nil
				and current ~= nil
				and current.startedAt ~= nil
				and os.clock() - current.startedAt < minRecordingSeconds
			then
				getLogger():debug("Dictation: recording too short, returning to idle") -- inferred equivalent call
				fullCleanup(true) -- inferred equivalent call
				transitionTo(DictationState.Idle)
				emitRecordingStop(v, nil, true) -- inferred equivalent call
				ref10.current = nil
				return
			end
		end

		if dictationAudioPipeline.audioDeviceInputRef.current then
			dictationAudioPipeline.audioDeviceInputRef.current.Muted = true
		end
		if FFlagDictationExplicitFinish and not dictationAudioPipeline.finishInput() then
			getLogger():warning("Dictation: explicit finish unavailable, waiting for muted input to end speech") -- inferred equivalent call
		end

		if isUserManual then
			dictationAudioPipeline.drain(duration)
			transitionTo(DictationState.Idle)
			emitRecordingStop(v) -- inferred equivalent call
			ref10.current = nil
			return
		end

		local current = FFlagDictationMaxRecordingSeconds and ref5.current

		local current2 = if FFlagDictationTranscriptionFinished and not current then ref4.current else nil

		if current2 ~= nil then
			emitRecordingStop(v) -- inferred equivalent call
			handleError(
				DictationErrorReason.TranscriptionFailed,
				"transcription finished without text: " .. current2,
				current2
			)
			return
		end

		transitionTo(DictationState.Transcribing)
		getLogger():debug("Dictation: stopped recording, waiting for transcription") -- inferred equivalent call
		emitRecordingStop(v) -- inferred equivalent call

		ref8.current = task.delay(duration, function()
			handleError(DictationErrorReason.TranscriptionFailed, "transcription timed out")
		end)
	end, { dictationAudioPipeline, get })
	ref11.current = callback

	local callback2 = React.useCallback(function()
		local result = get(false)
		if result == DictationState.Recording or result == DictationState.Listening then
			if ref11.current then
				ref11.current(DictationTriggerTypes.MicStolen)
			end
		else
			ref9.current += 1
			ref10.current = nil
		end
	end, { get })

	local startDictation = React.useCallback(function(mode)
		if get(false) ~= DictationState.Idle then
			return
		end

		if not FFlagDictationSharedMic and not micStore.hold(holderId, callback2) then
			return
		end
		ref10.current = { mode = mode }

		ref9.current += 1
		local current = ref9.current

		local function doStartStandard()
			ref3.current = false
			if FFlagDictationMaxRecordingSeconds then
				ref5.current = FFlagDictationExplicitFinish
					and ref.current ~= nil
					and ref.current.disableVoiceDetection == true
				ref6.current = nil
			end
			local current = if FFlagDictationTranscriptionFinished then ref10.current else nil
			if FFlagDictationTranscriptionFinished then
				ref4.current = nil
			end

			local success, result = pcall(function()
				dictationAudioPipeline.start({
					onTranscription = function(p: string)
						getLogger():debug("Dictation: received transcription: {}", p) -- inferred equivalent call
						if get(false) == DictationState.Recording then
							emitRecordingStop(DictationTriggerTypes.AutoPause, #p) -- inferred equivalent call
						end
						fullCleanup(nil) -- inferred equivalent call
						transitionTo(DictationState.Idle)
						local current = ref.current
						if current ~= nil and current.onTranscription ~= nil then
							current.onTranscription(p, DictationMode.Standard)
						end
						ref10.current = nil
					end,

					onSpeechStarted = function()
						ref3.current = true
						if FFlagDictationTranscriptionFinished then
							ref4.current = nil
						end
					end,

					onTranscriptionFinished = if FFlagDictationTranscriptionFinished
						then function(current2: string, p: number)
							if ref10.current ~= current or current2 == "text" then
								return
							end

							local refCurrent = FFlagDictationMaxRecordingSeconds and ref5.current
							if refCurrent and current2 ~= "empty" and ref6.current == nil then
								ref6.current = current2
							end
							local result = get(false)
							if result == DictationState.Recording then
								ref4.current = if p == 0 then current2 else nil
							elseif result == DictationState.Transcribing and p == 0 then
								if current2 == "empty" and refCurrent and ref6.current == nil then
									getLogger():debug("Dictation: nothing was said, returning to idle") -- inferred equivalent call
									fullCleanup(nil) -- inferred equivalent call
									transitionTo(DictationState.Idle)
									ref10.current = nil
									local current3 = ref.current
									if current3 ~= nil and current3.onNoSpeech ~= nil then
										current3.onNoSpeech()
									end
									return
								end
								local current3 = if refCurrent then ref6.current else nil
								handleError(
									DictationErrorReason.TranscriptionFailed,
									"transcription finished without text: " .. (current3 or current2),
									current3 or current2
								)
							end
						end
						else nil,

					onError = function(message: string)
						handleError(DictationErrorReason.TranscriptionFailed, message)
					end,
				}, {
					containerName = ref.current and ref.current.containerName,
					usageType = getSessionUsageType(ref.current), -- inferred equivalent call
					disableVoiceDetection = if FFlagDictationMaxRecordingSeconds
						then ref.current and ref.current.disableVoiceDetection
						else nil,
				})
			end)

			if success then
				transitionTo(DictationState.Recording)
				if ref10.current then
					ref10.current.startedAt = os.clock()
				end
				local refCurrent = ref.current
				if refCurrent and refCurrent.onRecordingStart then
					refCurrent.onRecordingStart(DictationMode.Standard, DictationTriggerTypes.UserManual)
				end

				local maxRecordingSeconds =
					if FFlagDictationMaxRecordingSeconds then getMaxRecordingSeconds(refCurrent) else 10 -- inferred equivalent call
				setCountdownSeconds(maxRecordingSeconds)

				fn(ReactOtter.instant(1))
				task.defer(function()
					fn(
						(ReactOtter.ease(
							0,
							if FFlagDictationMaxRecordingSeconds then {
								duration = maxRecordingSeconds,
								easingStyle = Enum.EasingStyle.Linear,
							} else v
						))
					)
				end)
				getLogger():debug("Dictation: started recording") -- inferred equivalent call

				startCountdownTimer( -- inferred equivalent call
					ref7,
					setCountdownSeconds,
					if FFlagDictationMaxRecordingSeconds then maxRecordingSeconds else nil
				)

				ref8.current = task.delay(maxRecordingSeconds, function()
					getLogger():debug("Dictation: max recording time reached, stopping") -- inferred equivalent call
					if ref11.current then
						ref11.current(DictationTriggerTypes.TimeUp)
					end
				end)
			else
				handleError(DictationErrorReason.Other, "failed to start recording: " .. tostring(result))
			end
		end

		local function doStartContinuous()
			local current = ref10.current
			if FFlagDictationExplicitFinish then
				ref3.current = false
			end
			local success, result = pcall(function()
				dictationAudioPipeline.start({
					onTranscription = function(p: string)
						getLogger():debug("Dictation: continuous utterance: {}", p) -- inferred equivalent call
						local current = ref.current
						if current ~= nil and current.onTranscription ~= nil then
							current.onTranscription(p, DictationMode.Continuous)
						end
					end,
					onSpeechStarted = function()
						if FFlagDictationExplicitFinish and ref10.current ~= current then
							return
						end
						if FFlagDictationExplicitFinish then
							ref3.current = true
						end
						local refCurrent = ref.current
						if refCurrent ~= nil and refCurrent.onSpeechStarted ~= nil then
							refCurrent.onSpeechStarted(DictationMode.Continuous)
						end
					end,
					onError = function(message: string)
						if FFlagDictationExplicitFinish and ref10.current ~= current then
							return
						end

						handleError(DictationErrorReason.TranscriptionFailed, message)
					end,
				}, {
					continuous = true,
					containerName = ref.current and ref.current.containerName,
					usageType = getSessionUsageType(ref.current), -- inferred equivalent call
				})
			end)

			if success then
				transitionTo(DictationState.Listening)
				if ref10.current then
					ref10.current.startedAt = os.clock()
				end
				local refCurrent = ref.current
				if refCurrent and refCurrent.onRecordingStart then
					refCurrent.onRecordingStart(DictationMode.Continuous, DictationTriggerTypes.UserManual)
				end
				getLogger():debug("Dictation: entered continuous mode") -- inferred equivalent call
			else
				handleError(DictationErrorReason.Other, "failed to enter continuous mode: " .. tostring(result))
			end
		end

		local function isStalePermissionRequest(): boolean -- 2 equivalent calls inferred from this helper
			return ref9.current ~= current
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
						DictationErrorReason.PermissionDenied,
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

				handleError(DictationErrorReason.PermissionDenied, "mic permission request failed: " .. tostring(err))
			end)
	end, { dictationAudioPipeline, get, micStore, holderId, callback2 })

	local cancel = React.useCallback(function()
		getLogger():debug("Dictation: cancelled") -- inferred equivalent call

		ref9.current += 1
		fullCleanup(true) -- inferred equivalent call
		transitionTo(DictationState.Idle)
		emitRecordingStop(DictationTriggerTypes.UserManual) -- inferred equivalent call
		ref10.current = nil
	end, {})

	local countdownText = countdownSeconds:map(function(value: number)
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
				countdownSeconds = countdownSeconds,
				countdownProgress = countdownProgress,
			}
		end,
		{
			countdownText,
			countdownSeconds,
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
		getIsMicInUseElsewhere = getIsMicInUseElsewhere,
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
	DictationErrorReason = DictationErrorReason,
	formatTime = formatTime,
	DEFAULT_MAX_RECORDING_SECONDS = 10,
}