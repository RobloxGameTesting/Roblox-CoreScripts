local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local FFlagExpChatDictationExplicitFinish = require(ExpChat.Flags.FFlagExpChatDictationExplicitFinish)

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useAsync = require(parent.ReactUtils).useAsync
local SignalsReact = require(parent.SignalsReact)
local NotificationModalsManager = require(parent.NotificationModalsManager)
local SetUIBloxToast = NotificationModalsManager.SetUIBloxToast
local IXPServiceWrapper = require(parent.IxpServiceWrapper).IXPServiceWrapper

local LinkingProtocol = require(parent.LinkingProtocol)
local default = LinkingProtocol.LinkingProtocol.default
local SettingsRoute = LinkingProtocol.Enums.SettingsRoute

local ExpChatShared = require(parent.ExpChatShared)
local SharedFlags = require(parent.SharedFlags)
local FFlagExpChatLongPressContinuousDictation = SharedFlags.FFlagExpChatLongPressContinuousDictation

local fFlagExpChatContinuousDictation = SharedFlags.FFlagExpChatContinuousDictation
	or FFlagExpChatLongPressContinuousDictation

local FFlagExpChatDictationVoiceTypingModeSetting = SharedFlags.FFlagExpChatDictationVoiceTypingModeSetting
local FFlagExpChatDictationContinuousSafetyReminder = SharedFlags.FFlagExpChatDictationContinuousSafetyReminder
local FFlagExpChatDictationStopOnSafetyIntervention = SharedFlags.FFlagExpChatDictationStopOnSafetyIntervention
local FFlagEnableRetryForLinkingProtocolFetch = SharedFlags.FFlagEnableRetryForLinkingProtocolFetch
local FIntLinkingProtocolFetchRetries = SharedFlags.FIntLinkingProtocolFetchRetries
local FIntLinkingProtocolFetchTimeoutMS = SharedFlags.FIntLinkingProtocolFetchTimeoutMS
local FFlagMessageComposerDictationNotices = SharedFlags.FFlagMessageComposerDictationNotices
local FFlagDictationTranscriptionFinished = SharedFlags.FFlagDictationTranscriptionFinished
local GetFFlagTextChatEnableUniverseChatTabs = ExpChatShared.Flags.GetFFlagTextChatEnableUniverseChatTabs
local FFlagExpChatDictationFTUX = require(ExpChat.Flags.FFlagExpChatDictationFTUX)
local FFlagExpChatDictationU13PolicyToast = require(ExpChat.Flags.FFlagExpChatDictationU13PolicyToast)
local FFlagExpChatDictationMicToastFix = SharedFlags.FFlagExpChatDictationMicToastFix
local FFlagExpChatDictationStopOnRateLimit = require(ExpChat.Flags.FFlagExpChatDictationStopOnRateLimit)
local defineFastFlag = game:DefineFastFlag("ExpChatDictationMicToastAnalytics", false)

local FFlagExpChatContinuousDictationIxpExposure = require(ExpChat.Flags.FFlagExpChatContinuousDictationIxpExposure)

local defineFastString = game:DefineFastString(
	"ExpChatContinuousDictationIxpLayer",
	"UniverseChat.Dictation-Continuous-Follow-Ups"
)

local noMicAccessToastBodies = {
	"CoreScripts.TextChat.ChatWindow.TranscriptionNoMicAccessToastBody",
	"CoreScripts.TextChat.ChatWindow.TranscriptionNoMicAccessToastBodyAlternate",
}

local defineFastInt = game:DefineFastInt("ExpChatDictationNoMicAccessToastBodyKeyIndex", 1)
local noMicAccessToastBody = noMicAccessToastBodies[defineFastInt] or noMicAccessToastBodies[1]

local linkingResumeOnDataModelThread = FFlagExpChatDictationMicToastFix
	and game:GetEngineFeature("LinkingResumeOnDataModelThread")

local Localization = require(ExpChat.Localization)
local GetMessagesStore = require(ExpChat.Stores.GetMessagesStore)
local GetDictationModeSettingStore = require(ExpChat.Stores.GetDictationModeSettingStore)
local experienceChatInterventionShownSignal = require(parent.InterventionShared.experienceChatInterventionShownSignal)

local parentModule = require(script.Parent)
local DictationMode = require(script.Parent.DictationMode)
local DictationAnalytics = require(script.Parent.DictationAnalytics)
local DictationRateLimit = require(script.Parent.DictationRateLimit)
local useDictationFTUX = require(script.Parent.useDictationFTUX)
local useDictationTelemetry = require(script.Parent.useDictationTelemetry)
local useTranscribedSamples = require(script.Parent.useTranscribedSamples)
local useDictationEligibility = require(script.Parent.useDictationEligibility)
local useIsLocalUserUnder13 = require(script.Parent.useIsLocalUserUnder13)
local useLongPress = require(script.Parent.Parent.useLongPress)
local U13PolicyToastStorage = require(parent.ExpChatShared.U13PolicyToastStorage)
local DictationSafetyReminder = require(script.Parent.DictationSafetyReminder)
local requestMicPermission = require(script.Parent.requestMicPermission)
local PermissionStatus = requestMicPermission.PermissionStatus

local DictationState = parentModule.DictationState
local DictationErrorReason = parentModule.DictationErrorReason
local useDictation = parentModule.useDictation

local function getTapDictationMode() -- 1 equivalent call inferred from this helper
	if FFlagExpChatLongPressContinuousDictation then
		return DictationMode.Standard
	end
	if fFlagExpChatContinuousDictation then
		return DictationMode.Continuous
	end
	return DictationMode.Standard
end

local function getLongPressDictationMode() -- 1 equivalent call inferred from this helper
	if FFlagExpChatDictationVoiceTypingModeSetting then
		return nil
	end
	if FFlagExpChatLongPressContinuousDictation then
		return DictationMode.Continuous
	end
	return nil
end

local function getSystemMessageChannelName(targetTextChannel, isGlobalChatTabActive: boolean?) -- 1 equivalent call inferred from this helper
	if GetFFlagTextChatEnableUniverseChatTabs() and isGlobalChatTabActive then
		return "RBXGlobal"
	end
	if targetTextChannel then
		return targetTextChannel.Name
	end
	return "RBXGeneral"
end

local function useDictationInputBar(data)
	local tokens = Foundation.Hooks.useTokens()

	local micCursor = Foundation.Hooks.useCursor({
		radius = UDim.new(0, tokens.Radius.Circle),
		offset = tokens.Size.Size_150,
		borderWidth = tokens.Stroke.Thicker,
	})
	local ref = React.useRef(false)

	local ref2 = React.useRef(nil)
	local ref3 = if FFlagExpChatDictationFTUX then React.useRef(nil) else nil
	local ref4 = if FFlagExpChatDictationFTUX then React.useRef(false) else nil

	local dictationTelemetry = useDictationTelemetry()

	local ref5 = if defineFastFlag then React.useRef(nil) else nil

	local onActivated = if defineFastFlag
		then React.useCallback(function()
			dictationTelemetry.logMicToastActivated(ref5.current, false)
		end, { dictationTelemetry.logMicToastActivated })
		else nil

	local dictationEligibility = useDictationEligibility()
	local isLocalUserUnder13 = useIsLocalUserUnder13()

	local ref6 = React.useRef(not FFlagMessageComposerDictationNotices and U13PolicyToastStorage.hasBeenShown())

	local async = useAsync(function()
		if not linkingResumeOnDataModelThread then
			return false
		end
		if FFlagEnableRetryForLinkingProtocolFetch then
			local v = false
			local v2
			for _ = 0, FIntLinkingProtocolFetchRetries do
				local thread = task.spawn(function()
					v, v2 = default:supportsSwitchToSettingsApp(SettingsRoute.Microphone):await()
				end)
				task.wait(FIntLinkingProtocolFetchTimeoutMS / 1000)

				if coroutine.status(thread) ~= "dead" then
					task.cancel(thread)
				end
				if v2 ~= nil then
					break
				end
			end
			return v and v2 == true
		end
		local success, result = default:supportsSwitchToSettingsApp(SettingsRoute.Microphone):await()
		return success and result == true
	end, {})

	local localization = Localization.useLocalization({
		transcriptionFailedText = "CoreScripts.TextChat.ChatWindow.TranscriptionFailed",
		transcriptionLanguageUnsupportedText = "CoreScripts.TextChat.ChatWindow.TranscriptionLanguageUnsupported",
		noMicAccessToastHeader = "CoreScripts.TextChat.ChatWindow.TranscriptionNoMicAccessToastHeader",
		noMicAccessToastBody = noMicAccessToastBody,
		u13PolicyToastHeader = "CoreScripts.TextChat.ChatWindow.DictationU13PolicyToastHeader",
		u13PolicyToastBody = "CoreScripts.TextChat.ChatWindow.DictationU13PolicyToastBody",
		u13MicAccessToastHeader = "CoreScripts.TextChat.ChatWindow.TranscriptionU13MicAccessToastHeader",
		u13MicAccessToastBody = "CoreScripts.TextChat.ChatWindow.TranscriptionU13MicAccessToastBody",
	})
	local transcriptionFailedText = if localization.transcriptionFailedText and localization.transcriptionFailedText ~= ""
		then localization.transcriptionFailedText
		else "Sorry did not get that! Try to speak again."

	local transcriptionLanguageUnsupportedText = if localization.transcriptionLanguageUnsupportedText and localization.transcriptionLanguageUnsupportedText ~= ""
		then localization.transcriptionLanguageUnsupportedText
		else "Sorry, that language isn't supported yet."

	local noMicAccessToastHeader = if localization.noMicAccessToastHeader and localization.noMicAccessToastHeader ~= ""
		then localization.noMicAccessToastHeader
		else "Microphone access needed"

	local noMicAccessToastBody2 = if localization.noMicAccessToastBody and localization.noMicAccessToastBody ~= ""
		then localization.noMicAccessToastBody
		else "Enable microphone access in your device settings to use voice input."

	local u13PolicyToastHeader = if localization.u13PolicyToastHeader and localization.u13PolicyToastHeader ~= ""
		then localization.u13PolicyToastHeader
		else "You've enabled voice to text chat"

	local u13PolicyToastBody = if localization.u13PolicyToastBody and localization.u13PolicyToastBody ~= ""
		then localization.u13PolicyToastBody
		else "To send messages with your voice, we'll process your audio and delete it right away, per our privacy policy."

	local u13MicAccessToastHeader = if localization.u13MicAccessToastHeader and localization.u13MicAccessToastHeader ~= ""
		then localization.u13MicAccessToastHeader
		else "Microphone enabled"

	local u13MicAccessToastBody = if localization.u13MicAccessToastBody and localization.u13MicAccessToastBody ~= ""
		then localization.u13MicAccessToastBody
		else "Your voice is converted to text and never shared with other players."

	local callback = React.useCallback(
		function(p: string): boolean
			local current
			if data.customTextBoxRef.current then
				current = data.customTextBoxRef.current
			else
				current = data.textBoxRef.current
			end
			if current == nil then
				return false
			end
			current.Text = p
			data.setInputText(p)
			return true
		end,
		{
			data.setInputText,
			data.customTextBoxRef,
			data.textBoxRef,
			data.chatInputBarSettings.TextBox,
		}
	)

	local callback2 = React.useCallback(
		function(p: string)
			local systemMessageChannelName = getSystemMessageChannelName( -- inferred equivalent call
				data.targetTextChannel,
				data.isGlobalChatTabActive
			)
			local messagesStore = GetMessagesStore(false)
			messagesStore.addSystemMessage(p, systemMessageChannelName, "Roblox.Dictation.Error", nil, true)
		end,
		{
			data.targetTextChannel,
			data.isGlobalChatTabActive,
		}
	)

	local onError = React.useCallback(
		function(current, p, p2: string?)
			ref.current = false
			if p == DictationErrorReason.PermissionDenied then
				local uiBloxToast = {
					toastTitle = noMicAccessToastHeader,
					toastSubtitle = noMicAccessToastBody2,
					sequenceNumber = if linkingResumeOnDataModelThread then DateTime.now().UnixTimestamp else nil,
					onActivated = if linkingResumeOnDataModelThread and async.status == "ok" and async.value
						then function()
							default:switchToSettingsApp(SettingsRoute.Microphone)
						end
						else nil,
				}

				if defineFastFlag then
					local uiBloxToastOnActivated = uiBloxToast.onActivated
					ref5.current = current
					if uiBloxToastOnActivated then
						function uiBloxToast.onActivated()
							dictationTelemetry.logMicToastActivated(current, true)
							uiBloxToastOnActivated()
						end
					else
						uiBloxToast.onActivated = onActivated
					end

					function uiBloxToast.onAppeared()
						dictationTelemetry.logMicToastShown(current, uiBloxToastOnActivated ~= nil)
					end

					local done = false
					function uiBloxToast.onTouchSwipeUp()
						if done then
							return
						end
						done = true
						dictationTelemetry.logMicToastDismissed(
							current,
							DictationAnalytics.DismissReasons.UserInteraction
						)
					end
				end
				SetUIBloxToast(uiBloxToast)
				return
			end

			if FFlagDictationTranscriptionFinished then
				dictationTelemetry.logTranscriptionFailed(current, p2)
			else
				dictationTelemetry.logTranscriptionFailed(current)
			end
			if p == DictationErrorReason.LanguageUnsupported then
				callback2(transcriptionLanguageUnsupportedText)
				return
			end
			callback2(transcriptionFailedText)
		end,
		{
			callback2,
			transcriptionFailedText,
			transcriptionLanguageUnsupportedText,
			noMicAccessToastHeader,
			noMicAccessToastBody2,
			async,
			dictationTelemetry.logTranscriptionFailed,
			table.unpack(if defineFastFlag then {
				dictationTelemetry.logMicToastShown,
				dictationTelemetry.logMicToastActivated,
				dictationTelemetry.logMicToastDismissed,
				onActivated,
			} else {}),
		}
	)

	local transcribedSamples = useTranscribedSamples()

	local ref7 = React.useRef(nil)

	local onWaveformSample = React.useCallback(function(current: number, _: number)
		ref7.current = current
	end, {})

	local onSpeechStarted = React.useCallback(function(p)
		if p ~= DictationMode.Continuous then
			return
		end
		if ref7.current ~= nil then
			transcribedSamples.begin(ref7.current)
		end
		dictationTelemetry.logSpeechStarted()
	end, { transcribedSamples, dictationTelemetry.logSpeechStarted })

	local onTranscription = React.useCallback(
		function(p: string, p2)
			if p2 == DictationMode.Continuous then
				if ref7.current ~= nil then
					transcribedSamples.commit(ref7.current)
				end
				local result = callback(p)
				dictationTelemetry.logTranscription(p, p2, result)
				if result then
					if FFlagExpChatDictationContinuousSafetyReminder then
						DictationSafetyReminder.trackContinuousSend(p)
					end
					data.onSendRecordingTap({
						mode = DictationAnalytics.Modes.Continuous,
						outcome = DictationAnalytics.Outcomes.Full,
						textStt = p,
						textSent = p,
					})
				end
				return
			end

			if not ref.current and data.onTranscriptionStaged ~= nil then
				data.onTranscriptionStaged(p, DictationAnalytics.Modes.Standard)
			end

			local result = callback(p)
			dictationTelemetry.logTranscription(p, p2, result)
			if result and ref.current then
				ref.current = false
				data.onSendRecordingTap({
					mode = DictationAnalytics.Modes.Standard,
					outcome = DictationAnalytics.Outcomes.Full,
					textStt = p,
					textSent = p,
				})
			end
		end,
		{
			callback,
			data.onSendRecordingTap,
			data.onTranscriptionStaged,
			transcribedSamples,
			dictationTelemetry.logTranscription,
		}
	)

	local onActivityChanged = React.useCallback(
		function(flag: boolean)
			if flag then
				if FFlagExpChatDictationFTUX and ref3.current and ref4.current then
					ref4.current = false
					ref3.current.markUsed()
				end

				if FFlagExpChatDictationU13PolicyToast and isLocalUserUnder13 and not ref6.current then
					ref6.current = true

					if not FFlagMessageComposerDictationNotices or not U13PolicyToastStorage.hasBeenShown() then
						U13PolicyToastStorage.markShown()
						SetUIBloxToast({
							toastTitle = u13PolicyToastHeader,
							toastSubtitle = u13PolicyToastBody,
							duration = 5,
							onActivated = function() end,
						})
					end
				end
			else
				ref7.current = nil
				transcribedSamples.reset()
			end
			local onDictationActivityChanged = data.onDictationActivityChanged
			if onDictationActivityChanged ~= nil then
				onDictationActivityChanged(flag)
			end
		end,
		{
			isLocalUserUnder13,
			data.onDictationActivityChanged,
			transcribedSamples,
			u13PolicyToastBody,
			u13PolicyToastHeader,
		}
	)

	local ref8 = React.useRef(false)
	local onPermissionResolved = React.useCallback(
		function(p, p2)
			dictationTelemetry.logPermissionResolved(p2, p)

			if
				not FFlagExpChatDictationU13PolicyToast
				or p ~= PermissionStatus.Granted
				or ref8.current
				or not isLocalUserUnder13
			then
				return
			end

			ref8.current = true

			ref6.current = true
			SetUIBloxToast({
				toastTitle = u13MicAccessToastHeader,
				toastSubtitle = u13MicAccessToastBody,
			})
		end,
		{
			dictationTelemetry.logPermissionResolved,
			isLocalUserUnder13,
			u13MicAccessToastHeader,
			u13MicAccessToastBody,
		}
	)

	local dictation = useDictation({
		onTranscription = onTranscription,
		onSpeechStarted = onSpeechStarted,
		onActivityChanged = onActivityChanged,
		onStateChanged = data.onDictationStateChanged,
		onPermissionResolved = onPermissionResolved,
		onRecordingStart = dictationTelemetry.logRecordingStart,
		onRecordingStop = dictationTelemetry.logRecordingStop,
		onError = onError,
	})

	local state = SignalsReact.useSignalState(dictation.getDictationState)
	local isRecording = state == DictationState.Recording
	local isTranscribing = state == DictationState.Transcribing
	local isListening = state == DictationState.Listening

	local startDictation = dictation.startDictation
	if FFlagExpChatContinuousDictationIxpExposure then
		local startDictation2 = startDictation
		startDictation = React.useCallback(function(p)
			if p == DictationMode.Continuous then
				IXPServiceWrapper:LogFlagLinkedUserLayerExposure(defineFastString)
			end
			startDictation2(p)
		end, { startDictation2 })
	end
	local stopDictation = dictation.stopDictation

	if FFlagExpChatDictationStopOnSafetyIntervention then
		React.useEffect(function()
			local connection = experienceChatInterventionShownSignal:connect(function()
				if
					FFlagExpChatDictationExplicitFinish
					or dictation.getDictationState(false) == DictationState.Listening
				then
					stopDictation(DictationAnalytics.TriggerTypes.SafetyIntervention)
				end
			end)
			return function()
				connection:disconnect()
			end
		end, { dictation.getDictationState, stopDictation })
	end

	if FFlagExpChatDictationStopOnRateLimit then
		React.useEffect(function()
			local stopRequestedConnection = DictationRateLimit.stopRequested:connect(function()
				if dictation.getDictationState(false) == DictationState.Listening then
					stopDictation(DictationAnalytics.TriggerTypes.RateLimited)
				end
			end)
			return function()
				stopRequestedConnection:disconnect()
			end
		end, { dictation.getDictationState, stopDictation })
	end
	local tapDictationMode = getTapDictationMode() -- inferred equivalent call
	if FFlagExpChatDictationVoiceTypingModeSetting then
		tapDictationMode = SignalsReact.useSignalState(GetDictationModeSettingStore(false).getMode)
	end
	local longPressDictationMode = getLongPressDictationMode() -- inferred equivalent call

	local dictationFTUX = if FFlagExpChatDictationFTUX and FFlagExpChatLongPressContinuousDictation and not FFlagExpChatDictationVoiceTypingModeSetting
		then useDictationFTUX({
			isEligible = dictationEligibility,
			isComposing = data.inputText ~= "",
			isActive = state ~= DictationState.Idle,
		})
		else nil

	if ref3 then
		ref3.current = dictationFTUX
	end

	local callback3 = React.useCallback(
		function()
			local dictationState = dictation.getDictationState(false)
			if dictationState == DictationState.Recording then
				ref.current = true
				stopDictation()
			else
				ref.current = false
				dictationTelemetry.logMicClick(tapDictationMode, DictationAnalytics.EntryPoints.Tap)

				if FFlagExpChatDictationFTUX and dictationFTUX and dictationFTUX.shouldShow then
					dictationFTUX.dismiss()
				elseif ref4 then
					ref4.current = true
				end
				startDictation(tapDictationMode)
			end
		end,
		{
			tapDictationMode,
			startDictation,
			stopDictation,
			dictationFTUX,
			dictation.getDictationState,
			ref4,
			dictationTelemetry.logMicClick,
		}
	)

	local callback4 = React.useCallback(
		function()
			if dictation.getDictationState(false) == DictationState.Idle then
				dictationTelemetry.logMicClick(DictationMode.Continuous, DictationAnalytics.EntryPoints.LongPress)

				if FFlagExpChatDictationFTUX and dictationFTUX and dictationFTUX.shouldShow then
					dictationFTUX.dismiss()
				end
				startDictation(DictationMode.Continuous)
			end
		end,
		{
			dictation.getDictationState,
			startDictation,
			dictationFTUX,
			dictationTelemetry.logMicClick,
		}
	)

	local micGestureHandlers = useLongPress({
		onLongPress = if longPressDictationMode == DictationMode.Continuous then callback4 else nil,
		onTap = callback3,
	})

	return {
		state = state,
		isRecording = isRecording,
		isTranscribing = isTranscribing,
		isListening = isListening,
		isDictationEligible = dictationEligibility,
		dictation = dictation,
		onMicTap = callback3,
		micGestureHandlers = micGestureHandlers,
		micCursor = micCursor,
		ftux = dictationFTUX,
		micButtonSlotRef = ref2,
		onWaveformSample = onWaveformSample,
		transcribedSamplesBinding = transcribedSamples.binding,

		chatInputBarSettings = data.chatInputBarSettings,
		customTextBoxRef = data.customTextBoxRef,
		textBoxRef = data.textBoxRef,
	}
end

return useDictationInputBar