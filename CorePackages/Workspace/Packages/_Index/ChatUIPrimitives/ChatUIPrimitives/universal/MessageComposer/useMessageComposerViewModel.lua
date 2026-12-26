local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Types = require(script.Parent.Parent.Types)
local MessageDraftModel = require(script.Parent.Parent.MessageDraftModel)
local Types2 = require(ChatUIPrimitives.UniversalMessage.Types)
local createExpressionCatalogResource = require(ChatUIPrimitives.createExpressionCatalogResource)
local messageDraftFromExpressionContent = require(script.Parent.Parent.messageDraftFromExpressionContent)

local AutocompleteTypes = require(ChatUIPrimitives.universal.Autocomplete.AutocompleteTypes)
local ChatInputBarView = require(ChatUIPrimitives.Components.ChatInputBar.ChatInputBarView)
local getTextLengthIfValidUtf8 = require(ChatUIPrimitives.Components.ChatInputBar.getTextLengthIfValidUtf8)
local ModerationTimeout = require(script.Parent.ModerationTimeout)
local FFlagExpChatMessageComposerDictation = require(ChatUIPrimitives.Flags.FFlagExpChatMessageComposerDictation)
local FFlagExpChatTypingIndicators = require(parent.SharedFlags).FFlagExpChatTypingIndicators
local FFlagExpChatComposerTextWrap = require(parent.SharedFlags).FFlagExpChatComposerTextWrap
local useChatInputBarDictation = require(ChatUIPrimitives.Components.ChatInputBar.Dictation.useChatInputBarDictation)
local Components = require(parent.DictationCore.Components)
local Constants = require(parent.DictationCore.Constants)
local getDictationInputMode = require(ChatUIPrimitives.Components.ChatInputBar.Dictation.getDictationInputMode)
local DictationWaveformOverlay = require(ChatUIPrimitives.Components.ChatInputBar.Dictation.DictationWaveformOverlay)

local function useMessageComposerViewModel(props)
	local tokens = Foundation.Hooks.useTokens()
	local selectionImageObject = Foundation.Hooks.useCursor(Foundation.Enums.CursorType.RoundedRect)
	local moderationTimeout = props.moderationTimeout
	local transparency = props.transparency
	local flag = moderationTimeout ~= nil and moderationTimeout.status ~= "none"
	local isActive = moderationTimeout ~= nil and moderationTimeout.status == "active"
	local canLocalUserChat = props.chatAvailability.canSend and not flag
	local sendMessageDraft = props.messageDelivery.sendMessageDraft
	local onFocusChanged = props.onFocusChanged
	local expressionTray = props.expressionTray
	local destinationSubtitle = props.destinationSubtitle
	local canSend
	if expressionTray and expressionTray.canSend ~= nil then
		canSend = expressionTray.canSend
	else
		canSend = props.chatAvailability.canSend
	end
	local canSend2 = canSend and not flag

	local ref = React.useRef(sendMessageDraft)
	ref.current = sendMessageDraft

	local onSend = React.useCallback(function(p: string)
		ref.current(MessageDraftModel.fromPlainText(p))
	end, {})

	local sendExpression = React.useCallback(function(p): boolean
		local result = messageDraftFromExpressionContent(p)
		if result == nil then
			return false
		end
		ref.current(result)
		return true
	end, {})

	local autocomplete = props.autocomplete
	local autocompleteOptions = React.useMemo(function()
		if autocomplete == nil then
			return nil
		end
		return {
			sources = autocomplete.sources,
			onAction = function(p): boolean
				if p.kind ~= "sendDraft" then
					return false
				end
				ref.current(p.draft)
				return true
			end,
		}
	end, { autocomplete })

	local callback = React.useCallback(function()
		if onFocusChanged then
			onFocusChanged(true)
		end
	end, { onFocusChanged })

	local callback2 = React.useCallback(function()
		if onFocusChanged then
			onFocusChanged(false)
		end
	end, { onFocusChanged })

	local catalogResource = if expressionTray then expressionTray.catalogResource else nil
	local onKeyboardActivated = if expressionTray then expressionTray.onKeyboardActivated else nil
	local cooldownDurationSeconds = if expressionTray then expressionTray.cooldownDurationSeconds else nil
	local cooldownScope = if expressionTray then expressionTray.cooldownScope else nil
	local onOpenChanged = if expressionTray then expressionTray.onOpenChanged else nil
	local flag2 = expressionTray ~= nil
	local expressionTray2 = React.useMemo(
		function()
			if not flag2 then
				return nil
			end
			return {
				sendExpression = sendExpression,
				canLocalUserChat = canLocalUserChat,
				canSend = canSend2,
				catalogResource = catalogResource,
				onKeyboardActivated = onKeyboardActivated,
				cooldownDurationSeconds = cooldownDurationSeconds,
				cooldownScope = cooldownScope,
				focusNavEnabled = true,
				onOpenChanged = onOpenChanged,
			}
		end,
		{
			flag2,
			sendExpression,
			canLocalUserChat,
			canSend2,
			catalogResource,
			onKeyboardActivated,
			cooldownDurationSeconds,
			cooldownScope,
			onOpenChanged,
		}
	)

	local element = React.useMemo(function()
		if not flag then
			return nil
		end
		return React.createElement(ModerationTimeout, {
			state = moderationTimeout,
			transparency = transparency,
		})
	end, { flag, moderationTimeout, transparency })

	local textBoxRef = props.textBoxRef
	local navigationTargetRef = props.navigationTargetRef

	local ref2 = React.useRef(nil)
	local textBoxRef2 = textBoxRef or ref2

	React.useLayoutEffect(function()
		if not canLocalUserChat or navigationTargetRef == nil then
			return
		end
		local current = textBoxRef2.current
		if current == nil then
			return
		end
		navigationTargetRef.current = current
		return function()
			if navigationTargetRef.current == current then
				navigationTargetRef.current = nil
			end
		end
	end, { navigationTargetRef, textBoxRef2, canLocalUserChat })

	local disabledOverlay = if element then element elseif canLocalUserChat then nil else props.chatAvailability.upsell

	local callback3
	local primary
	local centerOverlay
	local isAudioActive
	local enableFocusedWrite

	if FFlagExpChatMessageComposerDictation then
		local isDisabled, setIsDisabled = React.useState(true)
		callback3 = React.useCallback(function(kind: string)
			setIsDisabled(kind == "")
		end, {})

		React.useEffect(function()
			if not canLocalUserChat then
				setIsDisabled(true)
			end
		end, { canLocalUserChat })

		local maximumCharacterLimit = props.maximumCharacterLimit

		local callback4 = React.useCallback(function(kind: string)
			if kind == "" then
				return
			end
			local textLengthIfValidUtf8 = getTextLengthIfValidUtf8(kind)
			if
				maximumCharacterLimit ~= nil
				and textLengthIfValidUtf8 ~= nil
				and textLengthIfValidUtf8 > maximumCharacterLimit
			then
				return
			end
			onSend(kind)
			local current = textBoxRef2.current
			if current then
				current.Text = ""
			end
			setIsDisabled(true)
		end, { onSend, textBoxRef2, maximumCharacterLimit })

		local chatInputBarDictation, v, v2 = useChatInputBarDictation(
			props.dictation,
			textBoxRef2,
			callback4,
			isDisabled,
			canLocalUserChat
		)
		local v3 = chatInputBarDictation and canLocalUserChat

		local onActivated = React.useCallback(function()
			local current = textBoxRef2.current
			callback4(if current then current.Text else "")
		end, { callback4, textBoxRef2 })

		local dictation = v.dictation
		local isMicVisible = v.isMicVisible
		local isSubmitVisible = v.isSubmitVisible

		local dictationInputMode = getDictationInputMode(if props.dictation then props.dictation.handsFreeEnabled else nil)

		primary = React.useMemo(
			function()
				if not v3 then
					return nil
				end
				return React.createElement(React.Fragment, nil, {
					SendButton = React.createElement(Foundation.View, {
						tag = "auto-xy",
						Visible = isSubmitVisible,
					}, {
						Content = React.createElement(Foundation.IconButton, {
							testId = "--social-exp-chat-iconbutton-dictation-send",
							icon = Foundation.Enums.IconName.ArrowMediumUp,
							variant = if isDisabled
								then Foundation.Enums.ButtonVariant.Standard
								else Foundation.Enums.ButtonVariant.Emphasis,
							size = Foundation.Enums.InputSize.Small,
							isCircular = true,
							isDisabled = isDisabled,
							onActivated = onActivated,
						}),
					}),
					DictationMic = React.createElement(Foundation.View, {
						tag = "auto-xy",
						Visible = isMicVisible,
					}, {
						Content = React.createElement(Components.MicButton, {
							getDictationState = dictation.getDictationState,
							getIsMicInUseElsewhere = dictation.getIsMicInUseElsewhere,
							onStart = dictation.startDictation,
							onStop = dictation.stopDictation,
							countdownProgress = dictation.bindings.countdownProgress,
							inputMode = dictationInputMode,
						}),
					}),
				})
			end,
			{
				v3,
				isMicVisible,
				isSubmitVisible,
				dictation.getDictationState,
				dictation.getIsMicInUseElsewhere,
				dictation.startDictation,
				dictation.stopDictation,
				dictation.bindings.countdownProgress,
				dictationInputMode,
				isDisabled,
				onActivated,
			}
		)

		if v3 then
			centerOverlay = React.createElement(DictationWaveformOverlay, {
				isAudioActive = v.isAudioActive,
				isAudioActiveBinding = dictation.bindings.isAudioActive,
				audioDeviceInput = dictation.audioDeviceInput,
				onWaveformSample = v.onWaveformSample,
				transcribedSamplesBinding = v.transcribedSamplesBinding,
				lineHeight = tokens.Typography.BodyMedium.FontSize,
				transparencyValue = transparency or 0,
			})
		else
			centerOverlay = nil
		end

		isAudioActive = if v3 then v.isAudioActive else nil

		enableFocusedWrite = if v3 then not v2 else nil
	end

	local onChange = callback3
	if FFlagExpChatTypingIndicators then
		local onDraftChanged = props.onDraftChanged
		local ref3 = React.useRef(onDraftChanged)
		ref3.current = onDraftChanged
		local ref4 = React.useRef("")
		local callback4 = React.useCallback(function(current: string)
			if callback3 then
				callback3(current)
			end
			if current == ref4.current then
				return
			end
			ref4.current = current
			local refCurrent = ref3.current
			if refCurrent then
				refCurrent(current)
			end
		end, { callback3 })

		local callback5 = React.useCallback(function()
			if ref4.current == "" then
				return
			end
			ref4.current = ""
			local current = ref3.current
			if current then
				current("")
			end
		end, {})
		React.useEffect(function()
			if not canLocalUserChat then
				callback5()
			end
		end, { canLocalUserChat, callback5 })
		React.useEffect(function()
			return callback5
		end, { callback5 })
		local flag3 = onDraftChanged ~= nil
		React.useEffect(function()
			if not flag3 then
				ref4.current = ""
			end
		end, { flag3 })
		if flag3 then
			onChange = callback4
		end
	end

	return {
		composerLayout = true,
		themedColors = true,
		onSend = onSend,
		canLocalUserChat = canLocalUserChat,
		disabledOverlay = disabledOverlay,
		pillStrokeStyle = if isActive then tokens.Color.System.Alert else nil,
		expressionTray = expressionTray2,
		sideChipText = if destinationSubtitle then destinationSubtitle.text else nil,
		showSideChip = destinationSubtitle ~= nil,
		onSideChipActivated = if destinationSubtitle then destinationSubtitle.onActivated else nil,
		placeholderText = props.placeholderText,
		maximumCharacterLimit = props.maximumCharacterLimit,
		textWrapped = if FFlagExpChatComposerTextWrap then props.textWrapped else nil,
		autocompleteOptions = autocompleteOptions,
		textBoxRef = textBoxRef2,
		selectionImageObject = selectionImageObject,
		fontFace = props.fontFace,
		transparencyValue = transparency,
		onFocusGained = if onFocusChanged then callback else nil,
		onFocusLost = if onFocusChanged then callback2 else nil,
		enableFocusedWrite = enableFocusedWrite,
		onChange = onChange,
		primary = primary,
		centerOverlay = centerOverlay,
		centerOverlayTextHidden = isAudioActive,
	}
end

return useMessageComposerViewModel