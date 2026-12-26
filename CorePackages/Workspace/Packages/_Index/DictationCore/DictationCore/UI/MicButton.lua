local DictationCore = script:FindFirstAncestor("DictationCore")
local parent = DictationCore.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local useDictation = require(DictationCore.Dictation.useDictation)
local DictationState = useDictation.DictationState
local DictationMode = require(DictationCore.Dictation.DictationMode)
local DictationInputMode = require(DictationCore.Dictation.DictationInputMode)
local DictationAffordances = require(script.Parent.DictationAffordances)
local CountdownRing = require(script.Parent.CountdownRing)
local StopCountdownButton = require(script.Parent.StopCountdownButton)
local useLongPress = require(script.Parent.useLongPress)

local FFlagDictationMicKeepsFocus = require(DictationCore.Flags.FFlagDictationMicKeepsFocus)

local useSignalState = SignalsReact.useSignalState

local signal = Signals.createSignal(false)

local function noop() end

local function MicButton(props)
	local getDictationState = props.getDictationState
	local onStart = props.onStart
	local onStop = props.onStop
	local inputMode = props.inputMode or DictationInputMode.Standard
	local isDictationEligible = props.isDictationEligible == nil or props.isDictationEligible
	local v = if inputMode == DictationInputMode.Continuous then DictationMode.Continuous else DictationMode.Standard

	local signalState = useSignalState(getDictationState)
	local isMicInUseElsewhere = useSignalState(props.getIsMicInUseElsewhere or signal)

	local callback = React.useCallback(function()
		if getDictationState(false) == DictationState.Idle then
			onStart(v)
		else
			onStop()
		end
	end, { getDictationState, onStart, onStop, v })

	local callback2 = React.useCallback(function()
		if getDictationState(false) == DictationState.Idle then
			onStart(DictationMode.Continuous)
		end
	end, { getDictationState, onStart })

	local micGestureHandlers = useLongPress({
		onLongPress = if inputMode == DictationInputMode.Hybrid then callback2 else nil,
		onTap = callback,
	})

	local v2 = {
		isRecording = signalState == DictationState.Recording,
		isTranscribing = signalState == DictationState.Transcribing,
		isListening = signalState == DictationState.Listening,
		isMicInUseElsewhere = isMicInUseElsewhere,
		isDictationEligible = isDictationEligible,
		onMicTap = callback,
		dictation = { cancel = callback },
		micGestureHandlers = micGestureHandlers,
	}

	local micSendButton = DictationAffordances.deriveMicSendButton(v2, {
		hasEmptyInputText = true,
		idleSendIcon = Foundation.Enums.IconName.Microphone,
		idleSendVariant = Foundation.Enums.ButtonVariant.Utility,
		idleSendActivated = nil,
		idleSendDisabled = not isDictationEligible,
	})
	local useLongPressOverlay = micSendButton.useLongPressOverlay

	if not FFlagDictationMicKeepsFocus and v2.isRecording then
		return React.createElement(StopCountdownButton, {
			countdownProgress = props.countdownProgress,
			onActivated = onStop,
		})
	end

	local isRecording = FFlagDictationMicKeepsFocus and v2.isRecording
	local countdownProgress = props.countdownProgress

	local button = React.createElement(Foundation.IconButton, {
		icon = if isRecording then Foundation.Enums.IconName.StopSmall else micSendButton.icon,
		size = props.size or Foundation.Enums.InputSize.Small,
		variant = if isRecording then Foundation.Enums.ButtonVariant.Utility else micSendButton.variant,
		isCircular = true,
		testId = props.testId,
		isDisabled = micSendButton.isDisabled,

		Selectable = if useLongPressOverlay then false else nil,
		onActivated = if useLongPressOverlay then noop else micSendButton.onActivated or noop,
		tag = props.tag,
	})

	if not FFlagDictationMicKeepsFocus and micGestureHandlers == nil then
		return button
	end

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		Size = UDim2.new(),
	}, {
		Progress = if isRecording and countdownProgress ~= nil
			then React.createElement(CountdownRing, { countdownProgress = countdownProgress })
			else nil,

		Button = button,
		HoldTarget = if useLongPressOverlay and micGestureHandlers ~= nil
			then React.createElement("TextButton", {
				Active = true,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Text = "",
				ZIndex = 2,
				Selectable = true,
				[React.Event.Activated] = micGestureHandlers[React.Event.Activated],
				[React.Event.InputBegan] = micGestureHandlers[React.Event.InputBegan],
				[React.Event.InputEnded] = micGestureHandlers[React.Event.InputEnded],
			})
			else nil,
	})
end

return React.memo(MicButton)