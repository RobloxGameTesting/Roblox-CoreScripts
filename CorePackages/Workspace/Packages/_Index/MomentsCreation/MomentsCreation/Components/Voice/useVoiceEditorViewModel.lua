local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local UserInputService = game:GetService("UserInputService")

local useCallback = React.useCallback
local useEffect = React.useEffect
local useLayoutEffect = React.useLayoutEffect
local useLocalization = Localization.Hooks.useLocalization
local useMemo = React.useMemo
local useState = React.useState
local useSignalState = SignalsReact.useSignalState
local useTokens = Foundation.Hooks.useTokens

local VoiceEditorView = require(script.Parent.VoiceEditorView)
local useVoiceSelector = require(script.Parent.useVoiceSelector)
local useComposerParentTextPadding = require(MomentsCreation.Hooks.useComposerParentTextPadding)
local useOnScreenKeyboardHeight = require(MomentsCreation.Hooks.useOnScreenKeyboardHeight)
local useTtsStartTimeDrag = require(MomentsCreation.Hooks.useTtsStartTimeDrag)
local clampTtsStartTime = require(MomentsCreation.Utils.clampTtsStartTime)
local computeVoiceButtonState = require(MomentsCreation.Utils.computeVoiceButtonState)
local fireAnalyticsEvent = require(MomentsCreation.Analytics.fireAnalyticsEvent)
local makeCreationEventFields = require(MomentsCreation.Analytics.makeCreationEventFields)
local measureTextLineCount = require(MomentsCreation.Utils.measureTextLineCount)
local voiceCatalog = require(MomentsCreation.Components.Voice.voiceCatalog)

local EventNames = MomentsCommon.Analytics.EventNames

local GetFIntMomentsTTSComposerMaxLines = require(MomentsCreation.Flags.GetFIntMomentsTTSComposerMaxLines)
local GetFIntMomentsTTSComposerMinLines = require(MomentsCreation.Flags.GetFIntMomentsTTSComposerMinLines)
local GetFIntMomentsTTSDefaultVoiceId = require(MomentsCreation.Flags.GetFIntMomentsTTSDefaultVoiceId)
local GetFIntMomentsTTSMaxCharacters = require(MomentsCreation.Flags.GetFIntMomentsTTSMaxCharacters)
local GetFFlagMomentsTTSStartTimePositioning = require(MomentsCreation.Flags.GetFFlagMomentsTTSStartTimePositioning)
local FFlagMomentsTTSStartTimeScrubberFollow = require(MomentsCreation.Flags.FFlagMomentsTTSStartTimeScrubberFollow)
local FFlagMomentsTTSComposerCaretAlignment = require(MomentsCreation.Flags.FFlagMomentsTTSComposerCaretAlignment)
local FFlagMomentsTTSVoiceSelector = require(MomentsCreation.Flags.FFlagMomentsTTSVoiceSelector)
local FFlagMomentsTTSComposerUncontrolledInput = require(MomentsCreation.Flags.FFlagMomentsTTSComposerUncontrolledInput)
local FFlagMomentsTTSTooManyDigitsError = require(MomentsCreation.Flags.FFlagMomentsTTSTooManyDigitsError)
local DialogType = require(MomentsCreation.Enums.DialogType)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)

local fIntMomentsTTSDefaultVoiceId = GetFIntMomentsTTSDefaultVoiceId()

local fIntMomentsTTSComposerMinLines = GetFIntMomentsTTSComposerMinLines()
local fIntMomentsTTSComposerMaxLines = GetFIntMomentsTTSComposerMaxLines()

local BuilderSans = Enum.Font.BuilderSans

local v = {
	["‘"] = "'",
	["’"] = "'",
	["“"] = '"',
	["”"] = '"',
	["–"] = "-",
	["—"] = "-",
}

local function trimWhitespace(text: string): string -- 1 equivalent call inferred from this helper
	return (text:gsub("^%s*(.-)%s*$", "%1"))
end

local function isPointWithin(current, x: number, y: number): boolean -- 3 equivalent calls inferred from this helper
	if current == nil then
		return false
	end
	local absolutePosition = current.AbsolutePosition
	local absoluteSize = current.AbsoluteSize
	return x >= absolutePosition.X
		and x <= absolutePosition.X + absoluteSize.X
		and y >= absolutePosition.Y
		and y <= absolutePosition.Y + absoluteSize.Y
end

local function useVoiceEditorViewModel(data)
	local controller = data.controller
	local fIntMomentsTTSMaxCharacters = GetFIntMomentsTTSMaxCharacters()
	local playback = controller.preview.playback

	local ttsAudio = controller.ttsAudio
	assert(ttsAudio ~= nil, "VoiceEditor requires controller.ttsAudio")

	local state = {
		createText = "Feature.Moments.Action.CreateVoiceover",
		saveText = "Feature.Moments.Action.SaveVoiceover",
		placeholderText = { "Feature.Moments.Label.VoicePlaceholder", maxCount = fIntMomentsTTSMaxCharacters },
		helperDefault = "Feature.Moments.Label.VoiceHelperDefault",
		overLimit = "Feature.Moments.Label.ExceedsCharacterLimit",
		generating = "Feature.Moments.Label.VoiceGenerating",
		moderationError = "Feature.Moments.Label.VoiceModerationError",
		limitError = "Feature.Moments.Label.VoiceLimitReachedBody",
		timeoutError = "Feature.Moments.Label.VoiceTimeoutBody",
		failureError = "Feature.Moments.Label.VoiceGenerationFailedBody",
	}

	if FFlagMomentsTTSTooManyDigitsError then
		state.tooManyDigitsError = "Feature.Moments.Label.VoiceTooManyNumbersError"
	end
	local localization = useLocalization(state)

	local errors = {
		moderated = localization.moderationError,
		quotaExceeded = localization.limitError,
		timeout = localization.timeoutError,
		tooManyDigits = localization.tooManyDigitsError,
		failure = localization.failureError,
	}
	local failureError = localization.failureError

	local current = useOnScreenKeyboardHeight() > 0

	local state2, setState = useState(UserInputService.PreferredInput == Enum.PreferredInput.Touch)
	useEffect(function()
		local preferredInputChangedConnection = UserInputService:GetPropertyChangedSignal("PreferredInput")
			:Connect(function()
				setState(UserInputService.PreferredInput == Enum.PreferredInput.Touch)
			end)
		return function()
			preferredInputChangedConnection:Disconnect()
		end
	end, {})

	local composerContainerRef = useComposerParentTextPadding(FFlagMomentsTTSComposerCaretAlignment and state2)

	local tokens = useTokens()

	local text, setText = useState("")

	local setSelectedVoiceId = controller.setSelectedVoiceId
	local selectedVoiceId = fIntMomentsTTSDefaultVoiceId
	if FFlagMomentsTTSVoiceSelector then
		selectedVoiceId = useSignalState(controller.getSelectedVoiceId) or fIntMomentsTTSDefaultVoiceId
	end
	local voiceId = selectedVoiceId
	local voice = voiceCatalog.getVoiceById(voiceId)

	local state3
	local setState2
	local ref
	if FFlagMomentsTTSComposerUncontrolledInput then
		state3, setState2 = React.useBinding("")

		ref = React.useRef("")
	end

	local state4, setState3 = useState(0)
	local ref2 = React.useRef(nil)

	local ref3 = React.useRef(false)

	local ref4 = React.useRef(nil)

	local state5, setState4 = useState(0)

	local ref5 = React.useRef(nil)
	local ref6 = React.useRef(nil)
	local ref7
	if FFlagMomentsTTSVoiceSelector then
		ref7 = React.useRef(nil)
	end

	local ref8 = React.useRef(false)
	local hasGenerated, setHasGenerated = useState(false)

	local hasCleared, setHasCleared = useState(false)

	local lastSavedText, setLastSavedText = useState("")
	local ref9 = React.useRef("")

	local startTime, setStartTime = useState(0)

	local lastSavedStartTime, setLastSavedStartTime = useState(0)

	local lastSavedVoiceId = fIntMomentsTTSDefaultVoiceId
	local setState5
	if FFlagMomentsTTSVoiceSelector then
		lastSavedVoiceId, setState5 = useState(fIntMomentsTTSDefaultVoiceId)
	end

	local startTime2 = if GetFFlagMomentsTTSStartTimePositioning then startTime else 0
	local ref10 = React.useRef(false)

	local ref11 = React.useRef(false)

	local ref12 = React.useRef(nil)

	local ref13 = React.useRef(0)

	local ttsState = useSignalState(ttsAudio.getState)
	local errorReason = useSignalState(ttsAudio.getErrorReason)
	local signalState = useSignalState(ttsAudio.getTimeLength)
	local waveformSamples = useSignalState(ttsAudio.getWaveform)

	local ref14 = React.useRef(false)
	local state6, setState6 = useState(controller.getActiveSession(false))
	useEffect(function()
		return Signals.createEffect(function(p)
			setState6(controller.getActiveSession(p))
		end)
	end, { controller })

	useEffect(function()
		if ref14.current then
			return
		end
		if state6 == nil then
			return
		end
		local draft = state6.getDraft(false)
		if draft ~= nil and draft.text ~= nil and #draft.text > 0 then
			ref14.current = true
			setText(draft.text)
			if FFlagMomentsTTSComposerUncontrolledInput and ref and setState2 then
				ref.current = draft.text
				setState2(draft.text)
			end
			ref9.current = draft.text
			setHasGenerated(true)
			setLastSavedText(draft.text)
			if FFlagMomentsTTSVoiceSelector and draft.voiceId ~= nil and setState5 ~= nil then
				setSelectedVoiceId(draft.voiceId)
				setState5(draft.voiceId)
			end

			if GetFFlagMomentsTTSStartTimePositioning then
				local startTime = draft.startTime or 0
				local duration = playback.getDuration(false)
				if duration > 0 then
					startTime = clampTtsStartTime(startTime, duration)
				end
				setStartTime(startTime)
				setLastSavedStartTime(draft.startTime or 0)
			end
			ref10.current = true
		else
			ref14.current = true
		end
	end, { state6, playback, setSelectedVoiceId })

	useEffect(function()
		if ttsState == "ready" and ref9.current ~= "" then
			setHasGenerated(true)
			if not ref10.current then
				ref10.current = true

				fireAnalyticsEvent(
					EventNames.EditingFlowVoiceGenerateSucceeded,
					makeCreationEventFields.makeVoiceEventFields({
						char_count = tostring(utf8.len(ref9.current) or #ref9.current),
						tts_duration = tostring(ttsAudio.getTimeLength(false)),
						voice_id = tostring(ttsAudio.getLoadedVoiceId(false)),
					})
				)
				if ref11.current then
					ref11.current = false

					ref13.current = playback.getPosition(false)
					playback.play()
				else
					ref13.current = startTime2
					playback.seek(startTime2)
					ttsAudio.seek(0)
					playback.play()
					ttsAudio.play()
				end
			end
		elseif ttsState == "error" then
			setHasGenerated(false)

			local errorReason = ttsAudio.getErrorReason(false)

			fireAnalyticsEvent(
				EventNames.EditingFlowVoiceGenerateFailed,
				makeCreationEventFields.makeVoiceEventFields({ failure_reason = tostring(errorReason or "failure") })
			)
			if errorReason ~= "moderated" and errorReason ~= "tooManyDigits" then
				controller.showModal({
					modalType = DialogType.VoiceoverError,
					modalProps = {
						message = errors[errorReason] or failureError,
						onTryAgain = function()
							controller.dismissModal()
							if ref12.current ~= nil then
								ref12.current()
							end
						end,
						onDismiss = controller.dismissModal,
					},
				})
			end
		end
	end, { ttsState })

	local state7, setState7 = useState(playback.getIsPlaying(false))
	useEffect(function()
		return Signals.createEffect(function(p)
			setState7(playback.getIsPlaying(p))
		end)
	end, { playback })

	useEffect(function()
		if signalState <= 0 then
			return
		end

		local isPlaying = playback.getIsPlaying(false)
		local sum = startTime2 + signalState
		local position = playback.getPosition(false)
		local flag = position >= startTime2 and position < sum

		if isPlaying and flag then
			if startTime2 > 0 then
				ttsAudio.seek(position - startTime2)
			end
			ttsAudio.play()
		elseif not isPlaying or GetFFlagMomentsTTSStartTimePositioning then
			ttsAudio.pause()
		end
	end, { state7, signalState, startTime2 })

	useEffect(function()
		if signalState <= 0 then
			return
		end

		local sum = startTime2 + signalState

		return Signals.createEffect(function(p)
			local position = playback.getPosition(p)
			local current = ref13.current
			ref13.current = position

			if not playback.getIsPlaying(false) then
				return
			end

			local flag = position >= startTime2 and position < sum
			if current - position > 0.5 then
				if flag then
					ttsAudio.seek(position - startTime2)
					ttsAudio.play()
				elseif GetFFlagMomentsTTSStartTimePositioning then
					ttsAudio.pause()
				end
			elseif GetFFlagMomentsTTSStartTimePositioning and current < startTime2 and flag then
				ttsAudio.seek(position - startTime2)
				ttsAudio.play()
			end
		end)
	end, { signalState, startTime2 })

	local onTimelineSeek = useCallback(function(x: number)
		if signalState <= 0 then
			return
		end
		local sum = startTime2 + signalState
		if x >= startTime2 and x < sum then
			ttsAudio.seek(x - startTime2)
		end
	end, { signalState, startTime2 })

	local onTextChanged = useCallback(function(text2: string)
		local text3 = text2:gsub("[\r\n]+", " ")

		for k, v2 in v do
			text3 = text3:gsub(k, v2)
		end

		text3 = text3:gsub("[^ -~]", "")

		if FFlagMomentsTTSComposerUncontrolledInput and ref and setState2 then
			setText(text3)
			ref.current = text3
			if text3 ~= text2 then
				setState2(text2)
				setState2(text3)
			end
		elseif text3 == text and text3 ~= text2 then
			ref4.current = text3
			setText(text2)
		else
			setText(text3)
		end

		if text3 ~= "" and not ref3.current then
			ref3.current = true
			fireAnalyticsEvent(EventNames.EditingFlowVoiceTextEntered, makeCreationEventFields.makeVoiceEventFields())
		end

		local activeSession = controller.getActiveSession(false)
		if activeSession == nil then
			return
		end

		if FFlagMomentsTTSVoiceSelector then
			local draft = activeSession.getDraft(false)
			if draft ~= nil and draft.text == text3 then
				return
			end
		end

		activeSession.update(if text3 ~= "" then {
			text = text3,
			voiceId = voiceId,
			startTime = startTime2,
		} else nil)
	end, { text, controller, startTime2, voiceId })

	useLayoutEffect(function()
		if ref4.current ~= nil then
			local current = ref4.current
			ref4.current = nil
			setText(current)
		end
	end)

	local onComposerResize = useCallback(function(guiObject)
		setState3(guiObject.AbsoluteSize.X)
	end, {})

	local fontSize = tokens.Typography.BodyMedium.FontSize
	local numLines = useMemo(function(): number
		local textLineCount = measureTextLineCount(
			text,
			state4 - 32,
			fontSize,
			BuilderSans,
			fIntMomentsTTSComposerMaxLines
		)
		return math.max(fIntMomentsTTSComposerMinLines, textLineCount)
	end, { text, state4, fontSize })

	local voiceButtonState = computeVoiceButtonState({
		text = text,
		lastGeneratedText = ref9.current,
		lastSavedText = lastSavedText,
		maxChars = fIntMomentsTTSMaxCharacters,
		ttsState = ttsState,
		errorReason = errorReason,
		hasGenerated = hasGenerated,
		hasCleared = hasCleared,
		startTime = startTime2,
		lastSavedStartTime = lastSavedStartTime,
		voiceId = voiceId,
		lastSavedVoiceId = lastSavedVoiceId,
	})
	local isGenerating = voiceButtonState.isGenerating
	local charCount = voiceButtonState.charCount
	local isOverLimit = voiceButtonState.isOverLimit
	local canGenerate = voiceButtonState.canGenerate

	local showSave = voiceButtonState.showSave and not current

	local isModerated = voiceButtonState.isModerated
	local isTooManyDigits = voiceButtonState.isTooManyDigits
	local isInputInvalid = isOverLimit or isModerated or isTooManyDigits
	local ref15 = React.useRef(false)

	useEffect(function()
		if ttsState ~= "loading" then
			ref15.current = false
		end
	end, { ttsState })

	local callback = useCallback(
		function(p: number?, flag: boolean?, p2: string?, flag2: boolean?)
			if ref15.current then
				return
			end

			if ttsAudio.getState(false) == "loading" then
				return
			end

			if not canGenerate and p2 == nil then
				return
			end

			if ref2.current ~= nil then
				ref2.current.releaseFocus()
			end
			if FFlagMomentsTTSComposerUncontrolledInput and setState2 and ref then
				setState2(ref.current)
			end

			ref15.current = true
			local voiceId2 = p or voiceId
			local trimmedWhitespace = trimWhitespace(p2 or text) -- inferred equivalent call
			ref9.current = trimmedWhitespace

			local activeSession = controller.getActiveSession(false)

			if trimmedWhitespace == "" then
				ref15.current = false
				controller.clearActiveTool()
				setHasGenerated(false)
				setHasCleared(true)
				return
			end

			setHasCleared(false)

			local currentStartTime = startTime2
			if GetFFlagMomentsTTSStartTimePositioning and not flag2 then
				if flag or playback.getIsPlaying(false) then
					currentStartTime = 0
				else
					currentStartTime = clampTtsStartTime(playback.getPosition(false), playback.getDuration(false))
				end
				setStartTime(currentStartTime)
				if currentStartTime > 0 and currentStartTime ~= startTime2 then
					local duration = playback.getDuration(false)
					fireAnalyticsEvent(
						EventNames.EditingFlowVoiceoverStartTimeAdjusted,
						makeCreationEventFields.makeVoiceEventFields({
							source = "generate",
							start_time_seconds = tostring(currentStartTime),
							video_duration_seconds = tostring(duration),
							start_time_fraction = tostring(if duration > 0 then currentStartTime / duration else 0),
						})
					)
				end
			end
			if activeSession ~= nil then
				activeSession.update({
					text = trimmedWhitespace,
					voiceId = voiceId2,
					startTime = currentStartTime,
				})
			end

			fireAnalyticsEvent(
				EventNames.EditingFlowVoiceGeneratePressed,
				makeCreationEventFields.makeVoiceEventFields()
			)

			ref10.current = false
			ref11.current = flag2 == true
			ttsAudio.generate(trimmedWhitespace, voiceId2)
		end,
		{ text, controller, canGenerate, startTime2, voiceId }
	)
	ref12.current = callback

	local onCreateVoiceover = useCallback(function()
		callback()
	end, { callback })

	local onSave = useCallback(function()
		local current = ref9.current
		local activeSession = controller.getActiveSession(false)
		if activeSession ~= nil then
			activeSession.update(if current ~= "" then {
				text = current,
				voiceId = voiceId,
				startTime = startTime2,
			} else nil)
		end

		setLastSavedText(current)
		setLastSavedStartTime(startTime2)
		if setState5 ~= nil then
			setState5(voiceId)
		end

		controller.commitActiveTool()
	end, { controller, startTime2, voiceId })

	local voiceSelector
	if FFlagMomentsTTSVoiceSelector then
		voiceSelector = useVoiceSelector({
			controller = controller,
			text = text,
			canGenerate = canGenerate,
			selectedVoiceId = selectedVoiceId,
			onCreateVoiceover = callback,
			lastGeneratedTextRef = ref9,
			createPreviewAudio = data.createPreviewAudio,
		})
	end
	local onOpenVoiceSelector = if voiceSelector ~= nil then voiceSelector.onOpenVoiceSelector else nil

	useEffect(function()
		if state5 > 0 and ref2.current ~= nil then
			ref2.current.focus()
		end
	end, { state5 })

	local onDelete = useCallback(function()
		ref8.current = current
		local function refocusIfEditing() -- 1 equivalent call inferred from this helper
			if ref8.current and ref2.current ~= nil then
				ref2.current.focus()
			end
		end
		local function performDelete()
			fireAnalyticsEvent(EventNames.EditingFlowVoiceoverDeleted, makeCreationEventFields.makeVoiceEventFields())
			controller.dismissModal()

			if ref2.current ~= nil then
				ref2.current.releaseFocus()
			end
			setText("")
			if FFlagMomentsTTSComposerUncontrolledInput and ref and setState2 then
				ref.current = ""
				setState2("")
			end
			setHasGenerated(false)
			setHasCleared(false)
			ref9.current = ""
			ref10.current = false

			controller.clearActiveTool()
			controller.saveActiveTool()
			setLastSavedText("")
			if ref8.current then
				setState4(function(x)
					return x + 1
				end)
			end
		end
		local function cancelDelete()
			fireAnalyticsEvent(
				EventNames.EditingFlowVoiceoverDeleteCancelled,
				makeCreationEventFields.makeVoiceEventFields()
			)
			controller.dismissModal()
			refocusIfEditing() -- inferred equivalent call
		end

		fireAnalyticsEvent(
			EventNames.EditingFlowVoiceoverDeleteButtonPressed,
			makeCreationEventFields.makeVoiceEventFields()
		)
		controller.showModal({
			modalType = DialogType.VoiceoverDelete,
			modalProps = {
				onConfirm = performDelete,
				onCancel = cancelDelete,
			},
		})
	end, { controller, current })

	local onTextBoxFocusLost = useCallback(function(p)
		if FFlagMomentsTTSComposerUncontrolledInput and setState2 and ref then
			setState2(ref.current)
		end

		if p == nil then
			return
		end
		local position = p.Position
		if isPointWithin(ref5.current, position.X, position.Y) then -- inferred equivalent call
			if showSave then
				onSave()
			else
				callback()
			end
		elseif isPointWithin(ref6.current, position.X, position.Y) then -- inferred equivalent call
			onDelete()
		elseif ref7 ~= nil and onOpenVoiceSelector ~= nil and isPointWithin(ref7.current, position.X, position.Y) then -- inferred equivalent call
			onOpenVoiceSelector()
		end
	end, { showSave, onSave, callback, onDelete, onOpenVoiceSelector })

	local capture, setCapture = useState(controller.preview.getCapture(false))

	local videoDuration, setVideoDuration = useState(playback.getDuration(false))
	useEffect(function()
		return Signals.createEffect(function(p)
			setCapture(controller.preview.getCapture(p))
			setVideoDuration(playback.getDuration(p))
		end)
	end, { controller, playback })

	local helperText
	if isOverLimit then
		helperText = localization.overLimit
	elseif isModerated then
		helperText = localization.moderationError
	elseif isTooManyDigits then
		helperText = localization.tooManyDigitsError
	elseif isGenerating then
		helperText = localization.generating
	else
		helperText = localization.helperDefault
	end
	local flag = (ttsState == "ready" or ttsState == "playing") and signalState > 0 and videoDuration > 0

	local ref16 = React.useRef(startTime2)

	local callback2 = useCallback(function(p: number)
		setStartTime(p)
		if FFlagMomentsTTSStartTimeScrubberFollow then
			ref16.current = p
		end
		local activeSession = controller.getActiveSession(false)
		if activeSession == nil then
			return
		end
		local draft = activeSession.getDraft(false)
		if draft ~= nil and draft.text ~= nil and draft.text ~= "" then
			activeSession.update({
				text = draft.text,
				voiceId = draft.voiceId,
				startTime = p,
			})
		end
	end, { controller })

	local ref17 = React.useRef(false)
	local ref18 = React.useRef(0)
	local ref19 = React.useRef(signalState)
	useEffect(function()
		ref16.current = startTime2
		ref19.current = signalState
	end, { startTime2, signalState })

	local callback3 = useCallback(function()
		ref18.current = ref16.current
		if playback.getIsPlaying(false) then
			ref17.current = true
			playback.pause()
		end
	end, { playback })

	local callback4 = useCallback(function(flag: boolean)
		local current = ref17.current
		ref17.current = false
		local refCurrent = ref16.current
		if GetFFlagMomentsTTSStartTimePositioning and refCurrent ~= ref18.current then
			local duration = playback.getDuration(false)
			fireAnalyticsEvent(
				EventNames.EditingFlowVoiceoverStartTimeAdjusted,
				makeCreationEventFields.makeVoiceEventFields({
					source = "drag",
					start_time_seconds = tostring(refCurrent),
					video_duration_seconds = tostring(duration),
					start_time_fraction = tostring(if duration > 0 then refCurrent / duration else 0),
				})
			)
		end
		if FFlagMomentsTTSStartTimeScrubberFollow and not flag and refCurrent ~= ref18.current then
			playback.seek(refCurrent)
			ttsAudio.seek(0)
			playback.play()
			ttsAudio.play()
			return
		end
		local position = playback.getPosition(false)
		local sum = refCurrent + ref19.current
		if position >= refCurrent and position < sum then
			ttsAudio.seek(position - refCurrent)
		else
			ttsAudio.pause()
		end
		if current then
			playback.play()
		end
	end, { playback })

	local ttsStartTimeDrag = useTtsStartTimeDrag(
		GetFFlagMomentsTTSStartTimePositioning and flag,
		videoDuration,
		startTime,
		callback2,
		callback3,
		callback4
	)

	return {
		layoutOrder = data.layoutOrder,

		playback = playback,
		capture = capture,
		onTimelineSeek = onTimelineSeek,
		playheadPosition =
			if FFlagMomentsTTSStartTimeScrubberFollow and ttsStartTimeDrag.isSelected then startTime else nil,

		showAudioWaveform = flag,
		audioDuration = signalState,
		videoDuration = videoDuration,
		startTime = startTime,
		waveformDragDetectorRef = ttsStartTimeDrag.dragDetectorRef,
		waveformSelected = ttsStartTimeDrag.isSelected,
		waveformSamples = waveformSamples,
		text = if FFlagMomentsTTSComposerUncontrolledInput then state3 else text,
		textBoxRef = ref2,
		composerContainerRef = composerContainerRef,
		numLines = numLines,
		onComposerResize = onComposerResize,
		onTextChanged = onTextChanged,
		onTextBoxFocusLost = onTextBoxFocusLost,
		createButtonRef = ref5,
		deleteButtonRef = ref6,
		placeholderText = localization.placeholderText,
		isGenerating = isGenerating,
		isInputInvalid = isInputInvalid,
		showVoiceSelector = FFlagMomentsTTSVoiceSelector,
		selectedVoiceName = if voice ~= nil then voice.name else nil,
		onOpenVoiceSelector = onOpenVoiceSelector,
		voiceSelectorButtonRef = ref7,
		helperText = helperText,
		charCount = charCount,
		maxChars = fIntMomentsTTSMaxCharacters,
		isOverLimit = isOverLimit,
		showSave = showSave,
		canGenerate = canGenerate,
		onSave = onSave,
		onCreateVoiceover = onCreateVoiceover,
		createText = localization.createText,
		saveText = localization.saveText,

		showDelete = flag,
		onDelete = onDelete,
	}
end

return useVoiceEditorViewModel