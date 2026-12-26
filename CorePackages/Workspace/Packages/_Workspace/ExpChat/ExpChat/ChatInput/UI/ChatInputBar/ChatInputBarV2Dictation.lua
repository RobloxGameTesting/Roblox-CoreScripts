local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local ExpChatShared = require(parent.ExpChatShared)

local Config = require(ExpChat.Config)
local FFlagExpChatPresetChatEnabled = ExpChatShared.Flags.FFlagExpChatPresetChatEnabled
local FFlagExpChatFixBackspaceNilTargetChannel = ExpChatShared.Flags.FFlagExpChatFixBackspaceNilTargetChannel
local FFlagExpChatDictationFTUX = require(ExpChat.Flags.FFlagExpChatDictationFTUX)

local FFlagExpChatInputBarV2CornerAndTruncationFix = require(ExpChat.Flags.FFlagExpChatInputBarV2CornerAndTruncationFix)
local FFlagExpChatComposerInputBarFigmaParity = require(ExpChat.Flags.FFlagExpChatComposerInputBarFigmaParity)
local FFlagExpChatDictationStopReplacesSend = require(ExpChat.Flags.FFlagExpChatDictationStopReplacesSend)
local FFlagExpChatDictationFadeOverride = require(ExpChat.Flags.FFlagExpChatDictationFadeOverride)
local FFlagExpChatContinuousDictationIdleFade = require(ExpChat.Flags.FFlagExpChatContinuousDictationIdleFade)
local v = FFlagExpChatDictationFadeOverride and FFlagExpChatContinuousDictationIdleFade

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls

local ChannelChip = require(script.Parent.ChannelChip)
local StopCountdown = require(script.Parent.StopCountdown)
local Dictation = require(script.Parent.Dictation)
local DictationFTUX = require(script.Parent.Dictation.DictationFTUX)
local DictationWaveform = require(script.Parent.Dictation.DictationWaveform)
local useDictationInputBar = require(script.Parent.Dictation.useDictationInputBar)
local useDictationTextArea = require(script.Parent.Dictation.useDictationTextArea)
local DictationAffordances = require(script.Parent.Dictation.DictationAffordances)

local function lerp(a: number, b: number, t: number): number -- 1 equivalent call inferred from this helper
	return a + (b - a) * t
end

local function ChatInputBarV2Dictation(props)
	local tokens = Foundation.Hooks.useTokens()
	local setTransparency = props.setTransparency
	local chatInputBarSettings = props.chatInputBarSettings
	local isSpatialUIEnabled = props.isSpatialUIEnabled
	local canLocalUserChatDerived = props.canLocalUserChatDerived
	local targetChannelWidth = props.targetChannelWidth
	local showPlaceholderText = props.showPlaceholderText
	local hasEmptyInputText = props.hasEmptyInputText == true
	local cursor = props.cursor

	local dictationInputBar = useDictationInputBar({
		inputText = props.inputText,
		setInputText = props.setInputText,
		chatInputBarSettings = chatInputBarSettings,
		customTextBoxRef = props.customTextBoxRef,
		textBoxRef = props.textBoxRef,
		targetTextChannel = props.targetTextChannel,
		isGlobalChatTabActive = props.isGlobalChatTabActive,
		onDictationActivityChanged = props.onDictationActivityChanged,
		onDictationStateChanged = props.onDictationStateChanged,
		onSendActivated = props.onSendActivated,
		onSendRecordingTap = props.onSendRecordingTap,
		onTranscriptionStaged = props.onTranscriptionStaged,
	})

	local micSendButton = DictationAffordances.deriveMicSendButton(dictationInputBar, {
		hasEmptyInputText = hasEmptyInputText,
		idleSendIcon = Foundation.Enums.IconName.ArrowMediumUp,
		idleSendVariant = if hasEmptyInputText
			then Foundation.Enums.ButtonVariant.Standard
			else Foundation.Enums.ButtonVariant.Emphasis,
		idleSendActivated = props.onSendActivated,
		idleSendDisabled = hasEmptyInputText,
	})

	local backgroundColors = DictationAffordances.deriveBackgroundColors(dictationInputBar, {
		defaultColor3 = chatInputBarSettings.BackgroundColor3,
		defaultTransparency = props.chatInputBarBackgroundTransparency,
		listeningColor3 = tokens.Color.Shift.Shift_200.Color3,
		listeningTransparency = tokens.Color.Shift.Shift_200.Transparency,
	})
	local backgroundStyle = React.useMemo(function()
		return props.transparencyValue:map(function(t: number)
			return {
				Color3 = backgroundColors.color3,
				Transparency = lerp(backgroundColors.baseTransparency, 1, t), -- inferred equivalent call
			}
		end)
	end, { props.transparencyValue, backgroundColors.color3, backgroundColors.baseTransparency })

	local shouldPreventFade = DictationAffordances.shouldPreventFade(dictationInputBar, v)
	local groupTransparency = React.useMemo(function()
		if shouldPreventFade then
			return props.transparencyValue:map(function(_: number)
				return 0
			end)
		end
		return props.transparencyValue
	end, { shouldPreventFade, props.transparencyValue })

	local dictationTextArea = useDictationTextArea(dictationInputBar, {
		transparencyValue = props.transparencyValue,
		showPlaceholderText = showPlaceholderText,
	})

	local useLongPressOverlay = micSendButton.useLongPressOverlay
	local micGestureHandlers = dictationInputBar.micGestureHandlers
	local isRecording = FFlagExpChatDictationStopReplacesSend and dictationInputBar.isRecording

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
	}, {
		Container = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.fromScale(1, 0),
			BackgroundTransparency = 1,
		}, {
			InputGroup = React.createElement(Foundation.View, {
				tag = {
					["row align-y-center auto-y padding-x-xxsmall"] = true,
					["radius-circle"] = not FFlagExpChatInputBarV2CornerAndTruncationFix,
				},
				cornerRadius = if FFlagExpChatInputBarV2CornerAndTruncationFix then UDim.new(0, 20) else nil,
				backgroundStyle = backgroundStyle,
				stroke = {
					Color = tokens.Color.Stroke.Default.Color3,
					Transparency = setTransparency(tokens.Color.Stroke.Default.Transparency, props.transparencyValue),
				},
				LayoutOrder = 1,
				Position = UDim2.fromScale(0, 0),
				Size = UDim2.fromScale(1, 0),
			}, {
				StopCountdown = if FFlagExpChatDictationStopReplacesSend
					then nil
					else React.createElement(StopCountdown, {
						LayoutOrder = 1,
						countdownProgress = dictationInputBar.dictation.bindings.countdownProgress,
						onActivated = dictationInputBar.dictation.stopDictation,
						Visible = dictationInputBar.dictation.bindings.isRecording,
					}),
				TextContainer = React.createElement("Frame", {
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					LayoutOrder = 2,
					Size = UDim2.fromScale(0, 0),
				}, {
					TargetChannelChip = React.createElement(ChannelChip, {
						transparency = setTransparency(0, props.transparencyValue),
						onAbsoluteSizeChanged = props.onAbsoluteSizeChanged,
						onChannelChipActivated = if FFlagExpChatFixBackspaceNilTargetChannel
							then function()
								props.resetTargetChannel(props.isGlobalChatTabActive)
							end
							else props.resetTargetChannel,
						targetTextChannelDisplayName = props.targetTextChannelDisplayName or "",
						isChannelBarVisible = props.isChannelBarVisible,
						developerChannelTabsEnabled = props.developerChannelTabsEnabled,
					}),
					DisabledPlaceholderLabel = not canLocalUserChatDerived and React.createElement("TextLabel", {
						AnchorPoint = Vector2.new(1, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						BackgroundTransparency = 1,
						Font = Config.ChatInputBarFont,
						Text = props.disabledChatPlaceholderText,
						Position = UDim2.fromScale(1, 0),
						Size = targetChannelWidth:map(function(value: number)
							return UDim2.new(1, -(value + 8), 0, 0)
						end),
						TextColor3 = showPlaceholderText and chatInputBarSettings.PlaceholderColor3
							or chatInputBarSettings.TextColor3,
						TextSize = if isSpatialUIEnabled
							then chatInputBarSettings.SpatialPanelTextSize
							else chatInputBarSettings.TextSize,
						TextTransparency = setTransparency(
							if showPlaceholderText then 0.5 else 0,
							props.transparencyValue
						),
						Selectable = true,
						SelectionImageObject = cursor,
						TextWrapped = if FFlagExpChatInputBarV2CornerAndTruncationFix
							then not showPlaceholderText
							else not (FFlagExpChatPresetChatEnabled and showPlaceholderText and props.shouldTruncatePlaceholder),

						TextTruncate = if FFlagExpChatInputBarV2CornerAndTruncationFix and showPlaceholderText
							then Enum.TextTruncate.AtEnd
							elseif FFlagExpChatPresetChatEnabled and showPlaceholderText then Enum.TextTruncate.AtEnd
							else nil,

						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Top,
						ref = props.placeholderRef,
					}),
					TextBoxContainer = canLocalUserChatDerived and React.createElement("Frame", {
						AnchorPoint = Vector2.new(1, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						BackgroundTransparency = 1,
						Position = UDim2.fromScale(1, 0),
						Size = targetChannelWidth:map(function(value: number)
							return UDim2.new(1, -(value + 8), 0, 0)
						end),
					}, {
						TextBox = canLocalUserChatDerived and React.createElement("TextBox", {
							AnchorPoint = Vector2.new(0, 0),
							AutomaticSize = Enum.AutomaticSize.XY,
							BackgroundTransparency = 1,
							ClearTextOnFocus = false,
							FontFace = chatInputBarSettings.FontFace,
							PlaceholderText = showPlaceholderText and props.placeholderText or "",
							Selectable = if FFlagEnableConsoleExpControls then true else nil,
							SelectionImageObject = cursor,
							Size = UDim2.fromScale(1, 0),
							Text = "",
							PlaceholderColor3 = if FFlagExpChatComposerInputBarFigmaParity and chatInputBarSettings.PlaceholderColor3 == Config.ChatInputBarPlaceholderColor
								then tokens.DarkMode.Content.Default.Color3
								else chatInputBarSettings.PlaceholderColor3,
							TextColor3 = chatInputBarSettings.TextColor3,
							TextSize = if isSpatialUIEnabled
								then chatInputBarSettings.SpatialPanelTextSize
								else chatInputBarSettings.TextSize,
							TextTransparency = dictationTextArea.textTransparency,
							TextStrokeTransparency = dictationTextArea.textStrokeTransparency,
							TextStrokeColor3 = chatInputBarSettings.TextStrokeColor3,
							TextWrapped = not FFlagExpChatInputBarV2CornerAndTruncationFix or not showPlaceholderText,

							TextTruncate = if FFlagExpChatInputBarV2CornerAndTruncationFix and showPlaceholderText
								then Enum.TextTruncate.AtEnd
								else nil,

							TextXAlignment = Enum.TextXAlignment.Left,
							TextYAlignment = Enum.TextYAlignment.Top,
							ZIndex = 2,

							[React.Event.Focused] = props.onFocused,
							[React.Event.FocusLost] = props.onFocusLost,
							[React.Change.Text] = props.onTextChanged,
							[React.Event.ReturnPressedFromOnScreenKeyboard] = props.onReturnPressedFromOnScreenKeyboard,
							ref = if chatInputBarSettings.TextBox then props.customTextBoxRef else props.textBoxRef,
						}),
					}),

					WaveformOverlay = React.createElement("Frame", {
						BackgroundTransparency = 1,
						ClipsDescendants = true,
						AnchorPoint = Vector2.new(0, 0.5),
						Position = UDim2.fromScale(0, 0.5),
						Size = UDim2.new(
							1,
							0,
							0,
							if isSpatialUIEnabled then chatInputBarSettings.SpatialPanelTextSize else chatInputBarSettings.TextSize
						),
						Visible = dictationInputBar.dictation.bindings.isAudioActive,
						ZIndex = 3,
					}, {
						List = React.createElement(DictationWaveform, {
							isActive = dictationInputBar.isRecording or dictationInputBar.isListening,
							audioDeviceInput = dictationInputBar.dictation.audioDeviceInput,
							transcribedSamplesBinding = dictationInputBar.transcribedSamplesBinding,
							transparencyValue = if dictationInputBar.isListening and not shouldPreventFade
								then props.transparencyValue
								else nil,

							onSample = dictationInputBar.onWaveformSample,
						}),
					}),
					UIFlexItem = React.createElement("UIFlexItem", {
						FlexMode = Enum.UIFlexMode.Fill,
					}),
					UIPadding = React.createElement("UIPadding", {
						PaddingBottom = UDim.new(0, 10),
						PaddingLeft = UDim.new(0, tokens.Padding.Medium),
						PaddingRight = UDim.new(0, tokens.Padding.Medium),
						PaddingTop = UDim.new(0, 10),
					}),
				}),

				SendButtonContainer = React.createElement(Foundation.View, {
					ref = dictationInputBar.micButtonSlotRef,
					tag = "auto-xy padding-xxsmall",
					GroupTransparency = groupTransparency,
					LayoutOrder = 3,
				}, {
					TrailingStopCountdown = if isRecording
						then React.createElement(StopCountdown, {
							countdownProgress = dictationInputBar.dictation.bindings.countdownProgress,
							onActivated = dictationInputBar.dictation.stopDictation,
						})
						else nil,

					SendButton = React.createElement(Foundation.IconButton, {
						icon = micSendButton.icon,
						variant = micSendButton.variant,
						size = Foundation.Enums.InputSize.Small,
						isCircular = true,
						isDisabled = micSendButton.isDisabled,

						Selectable = if useLongPressOverlay then false else nil,
						onActivated = if useLongPressOverlay then function() end else micSendButton.onActivated,
						Visible = if isRecording then false else nil,
					}),

					InputTarget = if useLongPressOverlay and micGestureHandlers ~= nil
						then React.createElement("TextButton", {
							Active = true,
							BackgroundTransparency = 1,
							Size = UDim2.fromScale(1, 1),
							Text = "",
							ZIndex = 2,
							Selectable = true,
							SelectionImageObject = dictationInputBar.micCursor,
							[React.Event.Activated] = micGestureHandlers[React.Event.Activated],
							[React.Event.InputBegan] = micGestureHandlers[React.Event.InputBegan],
							[React.Event.InputEnded] = micGestureHandlers[React.Event.InputEnded],
						})
						else nil,
				}),

				FTUX = if FFlagExpChatDictationFTUX and dictationInputBar.ftux and dictationInputBar.ftux.shouldShow
					then React.createElement(DictationFTUX, {
						anchorRef = dictationInputBar.micButtonSlotRef,
						onDismiss = if FFlagExpChatDictationFTUX then dictationInputBar.ftux.dismiss else nil,
					})
					else nil,
			}),
		}),
	})
end

return React.memo(ChatInputBarV2Dictation)