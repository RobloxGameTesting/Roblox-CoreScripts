local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local FFlagExpChatDictationFTUX = require(ExpChat.Flags.FFlagExpChatDictationFTUX)
local FFlagExpChatDictationFadeOverride = require(ExpChat.Flags.FFlagExpChatDictationFadeOverride)
local FFlagExpChatContinuousDictationIdleFade = require(ExpChat.Flags.FFlagExpChatContinuousDictationIdleFade)
local v = FFlagExpChatDictationFadeOverride and FFlagExpChatContinuousDictationIdleFade
local FFlagExpChatChannelChipMaxWidth = require(ExpChat.Flags.FFlagExpChatChannelChipMaxWidth)

local Config = require(ExpChat.Config)

local ChannelChip = require(script.Parent.Parent.ChannelChip)
local DictationFTUX = require(script.Parent.DictationFTUX)
local StopCountdown = require(script.Parent.Parent.StopCountdown)
local DictationWaveform = require(script.Parent.DictationWaveform)
local useDictationInputBar = require(script.Parent.useDictationInputBar)
local useDictationTextArea = require(script.Parent.useDictationTextArea)
local DictationAffordances = require(script.Parent.DictationAffordances)

local function lerp(a: number, b: number, t: number): number -- 2 equivalent calls inferred from this helper
	return a + (b - a) * t
end

local function setTransparency(p, transparencyValue) -- 3 equivalent calls inferred from this helper
	return transparencyValue:map(function(t: number)
		return lerp(p, 1, t) -- inferred equivalent call
	end)
end

local function DictationInputBar(props)
	local tokens = Foundation.Hooks.useTokens()

	local dictationInputBar = useDictationInputBar({
		inputText = props.inputText,
		setInputText = props.setInputText,
		chatInputBarSettings = props.chatInputBarSettings,
		customTextBoxRef = props.customTextBoxRef,
		textBoxRef = props.textBoxRef,
		targetTextChannel = props.targetTextChannel,
		isGlobalChatTabActive = props.isGlobalChatTabActive,
		onDictationActivityChanged = props.onDictationActivityChanged,
		onDictationStateChanged = props.onDictationStateChanged,
		onSendRecordingTap = props.onSendRecordingTap,
		onTranscriptionStaged = props.onTranscriptionStaged,
	})

	local micSendButton = DictationAffordances.deriveMicSendButton(dictationInputBar, {
		hasEmptyInputText = props.inputText == "",
		idleSendIcon = Foundation.Enums.IconName.PaperAirplane,
		idleSendVariant = Foundation.Enums.ButtonVariant.Emphasis,
		idleSendActivated = props.onSendActivated,
		idleSendDisabled = false,
	})

	local backgroundColors = DictationAffordances.deriveBackgroundColors(dictationInputBar, {
		defaultColor3 = props.chatInputBarSettings.BackgroundColor3,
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
		showPlaceholderText = props.showPlaceholderText,
	})

	local useLongPressOverlay = micSendButton.useLongPressOverlay
	local micGestureHandlers = dictationInputBar.micGestureHandlers

	return React.createElement(Foundation.View, {
		Name = "Background",
		tag = "row align-y-center gap-small size-full-0 auto-y padding-x-xsmall radius-medium",
		backgroundStyle = backgroundStyle,
		stroke = {
			Color = Config.ChatInputBarBorderColor3,
			Transparency = setTransparency(Config.ChatInputBarBorderTransparency, props.transparencyValue), -- inferred equivalent call
		},
	}, {
		StopCountdown = React.createElement(StopCountdown, {
			LayoutOrder = 1,
			countdownProgress = dictationInputBar.dictation.bindings.countdownProgress,
			onActivated = dictationInputBar.dictation.stopDictation,
			Visible = dictationInputBar.dictation.bindings.isRecording,
		}),
		TextArea = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			Size = UDim2.fromScale(0, 0),
			SelectionBehaviorDown = props.selectionBehavior,
			SelectionBehaviorLeft = props.selectionBehavior,
			SelectionBehaviorRight = props.selectionBehavior,
			SelectionBehaviorUp = props.selectionBehavior,
			SelectionGroup = props.selectionGroup,
		}, {
			TargetChannelChip = React.createElement(ChannelChip, {
				transparency = setTransparency(0, props.transparencyValue), -- inferred equivalent call
				onAbsoluteSizeChanged = props.onChannelChipAbsoluteSizeChanged,
				onChannelChipActivated = props.onChannelChipActivated,
				targetTextChannelDisplayName = props.targetTextChannelDisplayName or "",
				isChannelBarVisible = props.isChannelBarVisible,
				developerChannelTabsEnabled = props.developerChannelTabsEnabled,
			}),
			DisabledPlaceholderLabel = not props.canLocalUserChat and React.createElement("TextLabel", {
				AnchorPoint = Vector2.new(1, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Font = Config.ChatInputBarFont,
				Text = props.disabledChatPlaceholderText,
				Position = UDim2.fromScale(1, 0),
				Size = props.targetChannelWidth:map(function(value: number)
					return UDim2.new(1, -(value + 8), 0, 0)
				end),
				TextColor3 = props.showPlaceholderText and props.chatInputBarSettings.PlaceholderColor3
					or props.chatInputBarSettings.TextColor3,
				TextSize = if props.isSpatialUIEnabled
					then props.chatInputBarSettings.SpatialPanelTextSize
					else props.chatInputBarSettings.TextSize,
				TextTransparency = setTransparency( -- inferred equivalent call
					if props.showPlaceholderText then 0.5 else 0,
					props.transparencyValue
				),

				Selectable = props.isPlaceholderSelectable,
				SelectionImageObject = props.placeholderSelectionImageObject,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				ref = props.placeholderRef,
			}),
			TextBoxContainer = props.canLocalUserChat and React.createElement("Frame", {
				AnchorPoint = Vector2.new(1, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(1, 0),
				Size = props.targetChannelWidth:map(function(value: number)
					return UDim2.new(1, -(value + 8), 0, 0)
				end),
			}, {
				TextBox = React.createElement("TextBox", {
					AnchorPoint = Vector2.new(0, 0),
					AutomaticSize = Enum.AutomaticSize.XY,
					BackgroundTransparency = 1,
					ClearTextOnFocus = false,
					FontFace = props.chatInputBarSettings.FontFace,
					PlaceholderText = props.showPlaceholderText and props.placeholderText or "",
					Selectable = props.isTextBoxSelectable,
					SelectionImageObject = props.cursor,
					Size = UDim2.fromScale(1, 0),
					Text = "",
					PlaceholderColor3 = props.chatInputBarSettings.PlaceholderColor3,
					TextColor3 = props.chatInputBarSettings.TextColor3,
					TextSize = if props.isSpatialUIEnabled
						then props.chatInputBarSettings.SpatialPanelTextSize
						else props.chatInputBarSettings.TextSize,
					TextTransparency = dictationTextArea.textTransparency,
					TextStrokeTransparency = dictationTextArea.textStrokeTransparency,
					TextStrokeColor3 = props.chatInputBarSettings.TextStrokeColor3,
					TextTruncate = if FFlagExpChatChannelChipMaxWidth and props.showPlaceholderText
						then Enum.TextTruncate.AtEnd
						else nil,

					TextWrapped = not FFlagExpChatChannelChipMaxWidth or not props.showPlaceholderText,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					ZIndex = 2,

					[React.Event.Focused] = props.onFocused,
					[React.Event.FocusLost] = props.onFocusLost,
					[React.Change.Text] = props.onTextChanged,
					[React.Event.ReturnPressedFromOnScreenKeyboard] = props.onReturnPressedFromOnScreenKeyboard,
					ref = if props.chatInputBarSettings.TextBox then props.customTextBoxRef else props.textBoxRef,
				}),
			}) or nil,

			WaveformOverlay = React.createElement("Frame", {
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.new(
					1,
					0,
					0,
					if props.isSpatialUIEnabled then props.chatInputBarSettings.SpatialPanelTextSize else props.chatInputBarSettings.TextSize
				),
				Visible = dictationInputBar.dictation.bindings.isAudioActive,
				ZIndex = 3,
			}, {
				List = React.createElement(DictationWaveform, {
					isActive = dictationInputBar.isRecording or dictationInputBar.isListening,
					audioDeviceInput = dictationInputBar.dictation.audioDeviceInput,
					transcribedSamplesBinding = dictationInputBar.transcribedSamplesBinding,
					transparencyValue =
						if dictationInputBar.isListening and not shouldPreventFade then props.transparencyValue else nil,

					onSample = dictationInputBar.onWaveformSample,
				}),
			}),
			UIFlexItem = React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
		}),

		MicButton = React.createElement(Foundation.View, {
			ref = dictationInputBar.micButtonSlotRef,
			tag = "auto-xy padding-xsmall",
			GroupTransparency = groupTransparency,
			LayoutOrder = 3,
		}, {
			IconButton = React.createElement(Foundation.IconButton, {
				icon = micSendButton.icon,
				size = Foundation.Enums.InputSize.Small,
				variant = micSendButton.variant,
				isCircular = true,
				isDisabled = micSendButton.isDisabled,
				onActivated = if useLongPressOverlay then function() end else micSendButton.onActivated,

				Selectable = if useLongPressOverlay then false else nil,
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

		SendIcon = React.createElement(Foundation.Icon, {
			name = Foundation.Enums.IconName.PaperAirplane,
			style = {
				Color3 = props.chatInputBarSettings.PlaceholderColor3,
				Transparency = 0,
			},
			size = Foundation.Enums.IconSize.Small,
			Visible = false,
		}),
	})
end

return React.memo(DictationInputBar)