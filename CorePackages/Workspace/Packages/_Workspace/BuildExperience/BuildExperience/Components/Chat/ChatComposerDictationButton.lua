local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Components = require(parent.DictationCore.Components)
local Constants = require(parent.DictationCore.Constants)
local LinkingProtocol = require(parent.LinkingProtocol)

local AutoDismissSnackbar = require(BuildExperience.Components.AutoDismissSnackbar.AutoDismissSnackbar)
local GetPlayButtonStore = require(BuildExperience.Stores.GetPlayButtonStore)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local FFlagExpChatDictationU13PolicyToast = require(BuildExperience.Flags.FFlagExpChatDictationU13PolicyToast)

local FFlagBuildExperienceComposerDictationRecordingRow = require(BuildExperience.Flags.FFlagBuildExperienceComposerDictationRecordingRow)
local dictationU13NoticeLatch = require(BuildExperience.utils.dictationU13NoticeLatch)
local dictationU13PolicyLatch = require(BuildExperience.utils.dictationU13PolicyLatch)
local isLocalUserUnder13 = require(BuildExperience.utils.isLocalUserUnder13)
local createComposerDictationTelemetry = require(script.Parent.createComposerDictationTelemetry)
local ChatComposerDictationRow = require(script.Parent.ChatComposerDictationRow)
local useChatComposerDictation = require(script.Parent.useChatComposerDictation)
local useReleaseFocusOnDownSwipe = require(script.Parent.useReleaseFocusOnDownSwipe)

local DictationState = Constants.DictationState
local default = LinkingProtocol.LinkingProtocol.default
local SettingsRoute = LinkingProtocol.Enums.SettingsRoute
local DictationErrorReason = Constants.DictationErrorReason
local useLocalization = Localization.Hooks.useLocalization

local function ChatComposerDictationButton(props)
	local localization = useLocalization({
		failed = LocalizationStrings.CHAT_DICTATION_FAILED,
		listening = LocalizationStrings.CHAT_COMPOSER_DICTATION_LISTENING,
		languageUnsupported = LocalizationStrings.CHAT_DICTATION_LANGUAGE_UNSUPPORTED,
		noMicAccess = LocalizationStrings.CHAT_DICTATION_NO_MIC_ACCESS,
		openSettings = LocalizationStrings.CHAT_OPEN_SETTINGS,
		u13Notice = LocalizationStrings.CHAT_DICTATION_U13_BODY,
	})

	local onNoticeChanged = props.onNoticeChanged
	local ref = React.useRef(nil)
	local callback = React.useCallback(function()
		if ref.current ~= nil then
			pcall(task.cancel, ref.current)
			ref.current = nil
		end
		if onNoticeChanged ~= nil then
			onNoticeChanged(nil)
		end
	end, { onNoticeChanged })
	local callback2 = React.useCallback(function(p: string, duration: number)
		if onNoticeChanged == nil then
			return
		end
		if ref.current ~= nil then
			pcall(task.cancel, ref.current)
		end
		onNoticeChanged(p)
		ref.current = task.delay(duration, function()
			ref.current = nil
			onNoticeChanged(nil)
		end)
	end, { onNoticeChanged })
	React.useEffect(function()
		return callback
	end, { callback })

	local state, setState = React.useState(nil)
	local ref2 = React.useRef(0)
	local ref3 = React.useRef(true)
	React.useEffect(function()
		ref3.current = true
		return function()
			ref3.current = false
		end
	end, {})
	local callback3 = React.useCallback(function(title: string, action)
		ref2.current += 1
		setState({ title = title, action = action, shownCount = ref2.current })
	end, {})
	local onClose = React.useCallback(function()
		setState(nil)
	end, {})

	local onError = React.useCallback(
		function(p)
			if p == DictationErrorReason.PermissionDenied then
				local noMicAccess = localization.noMicAccess
				local openSettings = localization.openSettings
				local success, result = pcall(function()
					return default:supportsSwitchToSettingsApp(SettingsRoute.Microphone)
				end)
				if not success then
					callback3(noMicAccess, nil)
					return
				end
				result:andThen(function(flag: boolean?)
					if not ref3.current then
						return
					end
					callback3(
						noMicAccess,
						if flag == true then {
							text = openSettings,
							onActivated = function()
								default:switchToSettingsApp(SettingsRoute.Microphone):catch(function() end)
							end,
						} else nil
					)
				end, function()
					if ref3.current then
						callback3(noMicAccess, nil)
					end
				end)
			elseif p == DictationErrorReason.LanguageUnsupported then
				callback2(localization.languageUnsupported, 5)
			else
				callback2(localization.failed, 5)
			end
		end,
		{
			callback2,
			callback3,
			localization.noMicAccess,
			localization.openSettings,
			localization.languageUnsupported,
			localization.failed,
		}
	)
	local callback4 = React.useCallback(function()
		callback2(localization.failed, 5)
	end, { callback2, localization.failed })

	local onPermissionResolved = React.useCallback(function(kind: string)
		if
			not FFlagExpChatDictationU13PolicyToast
			or kind ~= "granted"
			or dictationU13NoticeLatch.hasShown()
			or not isLocalUserUnder13()
		then
			return
		end
		dictationU13NoticeLatch.markShown()

		dictationU13PolicyLatch.markTold()
		callback3(localization.u13Notice, nil)
	end, { callback3, localization.u13Notice })
	local onRecordingStart = React.useCallback(function()
		if
			not FFlagExpChatDictationU13PolicyToast
			or not isLocalUserUnder13()
			or dictationU13PolicyLatch.hasBeenTold()
		then
			return
		end
		dictationU13PolicyLatch.markTold()

		callback3(localization.u13Notice, nil)
	end, { callback3, localization.u13Notice })

	local ref4 = if FFlagBuildExperienceComposerDictationRecordingRow then React.useRef(false) else { current = false }
	local onTextChanged = props.onTextChanged
	local onSendRequested = props.onSendRequested

	local onTextChanged2 = if FFlagBuildExperienceComposerDictationRecordingRow
		then React.useCallback(function(p: string)
			onTextChanged(p)

			if ref4.current then
				ref4.current = false
				if onSendRequested ~= nil then
					onSendRequested()
				end
			end
		end, { onTextChanged, onSendRequested })
		else nil

	local telemetry = props.telemetry
	local chatComposerDictation, v = useChatComposerDictation({
		getText = props.getText,
		onTextChanged = onTextChanged2 or props.onTextChanged,
		isDisabled = props.isDisabled,
		onTranscript = props.onTranscript,
		onEmptyTranscript = callback4,
		onNoSpeech = callback4,
		onError = onError,
		onPermissionResolved = onPermissionResolved,
		onRecordingStart = onRecordingStart,
		telemetry = telemetry,
	})

	local textBoxRef = props.textBoxRef
	local startDictation = chatComposerDictation.startDictation
	local callback5 = React.useCallback(function(p)
		if textBoxRef ~= nil and textBoxRef.current ~= nil then
			textBoxRef.current.releaseFocus()
		end
		callback()
		startDictation(p)
	end, { textBoxRef, startDictation, callback })

	local onStart = React.useCallback(function(p)
		if v then
			return
		end
		if telemetry ~= nil then
			telemetry.logMicTap("composer")
		end
		callback5(p)
	end, { v, telemetry, callback5 })

	local signalState = SignalsReact.useSignalState(chatComposerDictation.getDictationState)
	local onBusyChanged = props.onBusyChanged

	local v2 = v or signalState ~= DictationState.Idle
	React.useEffect(function()
		if onBusyChanged == nil then
			return nil
		end
		onBusyChanged(v2)
		return function()
			onBusyChanged(false)
		end
	end, { v2, onBusyChanged })

	local isRecording = FFlagBuildExperienceComposerDictationRecordingRow
		and (signalState == DictationState.Recording or signalState == DictationState.Transcribing)
	local onRecordingRowChanged = props.onRecordingRowChanged
	if FFlagBuildExperienceComposerDictationRecordingRow then
		React.useEffect(function()
			if onRecordingRowChanged == nil then
				return nil
			end
			if isRecording then
				onRecordingRowChanged(true, localization.listening)
			else
				onRecordingRowChanged(false)
			end
			return function()
				onRecordingRowChanged(false)
			end
		end, { isRecording, onRecordingRowChanged, localization.listening })

		React.useEffect(function()
			if signalState ~= DictationState.Idle or not ref4.current then
				return
			end

			task.defer(function()
				ref4.current = false
			end)
		end, { signalState })
	end
	local stopDictation = chatComposerDictation.stopDictation
	local cancel = chatComposerDictation.cancel
	local getDictationState = chatComposerDictation.getDictationState

	local onSend = if FFlagBuildExperienceComposerDictationRecordingRow
		then React.useCallback(function()
			ref4.current = true
			if getDictationState(false) == DictationState.Recording then
				stopDictation()
			end
		end, { getDictationState, stopDictation })
		else nil

	local onCancel = if FFlagBuildExperienceComposerDictationRecordingRow
		then React.useCallback(function()
			ref4.current = false
			cancel()
		end, { cancel })
		else nil

	local playButtonStore = GetPlayButtonStore()
	local signalState2 = SignalsReact.useSignalState(playButtonStore.getIsDictationRequested)
	local isDisabled = props.isDisabled
	React.useEffect(
		function()
			if not signalState2 then
				return
			end
			playButtonStore.setIsDictationRequested(false)

			if
				not isDisabled
				and not v
				and chatComposerDictation.getDictationState(false) == DictationState.Idle
				and not chatComposerDictation.getIsMicInUseElsewhere(false)
			then
				if telemetry ~= nil then
					telemetry.logMicTap("shell_mic")
				end
				callback5(Constants.DictationMode.Standard)
			end
		end,
		{
			signalState2,
			isDisabled,
			v,
			playButtonStore,
			chatComposerDictation.getDictationState,
			callback5,
			telemetry,
		}
	)

	local fillsRow = isRecording and props.fillsRow == true
	return React.createElement(Foundation.View, {
		LayoutOrder = props.LayoutOrder,
		tag = {
			["size-full-0 auto-y"] = fillsRow,
			["auto-xy"] = not fillsRow,
		},
	}, {
		Row = if isRecording
			then React.createElement(ChatComposerDictationRow, {
				audioDeviceInput = chatComposerDictation.audioDeviceInput,
				isRecording = signalState == DictationState.Recording,
				countdownSeconds = chatComposerDictation.bindings.countdownSeconds,
				onCancel = onCancel,
				onStop = stopDictation,
				onSend = onSend,
				isSendDisabled = props.isSendDisabled == true,
				fillsWidth = fillsRow,
			})
			else nil,

		Mic = if isRecording
			then nil
			else React.createElement(Components.MicButton, {
				getDictationState = chatComposerDictation.getDictationState,
				getIsMicInUseElsewhere = chatComposerDictation.getIsMicInUseElsewhere,
				onStart = onStart,
				onStop = chatComposerDictation.stopDictation,
				countdownProgress = chatComposerDictation.bindings.countdownProgress,
				isDictationEligible = not props.isDisabled,
				size = Foundation.Enums.InputSize.Small,
				testId = "ChatComposer.Dictation",
			}),
		Snackbar = if state ~= nil
			then React.createElement(React.Fragment, nil, {
				[`Shown{state.shownCount}`] = React.createElement(AutoDismissSnackbar, {
					title = state.title,
					action = state.action,
					onClose = onClose,
					autoDismissSeconds = 8,
					testId = "ChatComposer.Dictation.Snackbar",
				}),
			})
			else nil,
	})
end

return ChatComposerDictationButton