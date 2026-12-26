local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local ExpChatShared = require(parent.ExpChatShared)

local Config = require(ExpChat.Config)
local ChannelChip = require(script.Parent.ChannelChip)

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls
local FFlagExpChatInputBarV2CustomSendButton = require(ExpChat.Flags.FFlagExpChatInputBarV2CustomSendButton)

local FFlagExpChatInputBarV2CornerAndTruncationFix = require(ExpChat.Flags.FFlagExpChatInputBarV2CornerAndTruncationFix)
local FFlagExpChatComposerInputBarFigmaParity = require(ExpChat.Flags.FFlagExpChatComposerInputBarFigmaParity)

local FFlagExpChatPresetChatEnabled = ExpChatShared.Flags.FFlagExpChatPresetChatEnabled
local FFlagExpChatFixBackspaceNilTargetChannel = ExpChatShared.Flags.FFlagExpChatFixBackspaceNilTargetChannel
local FFlagExpChatPresetChatGamepadEnabled = require(ExpChat.Flags.FFlagExpChatPresetChatGamepadEnabled)

local function renderCustomSendButton(props, tokens, hasEmptyInputText: boolean?, onSendActivated)
	local v = if hasEmptyInputText then tokens.Color.ActionStandard else tokens.Color.ActionEmphasis

	local size_800 = tokens.Size.Size_800

	return React.createElement("CanvasGroup", {
		AnchorPoint = Vector2.new(1, 0),
		BackgroundTransparency = 1,
		GroupTransparency =
			if hasEmptyInputText then props.setTransparency(0.5, props.transparencyValue) else props.transparencyValue,
		Position = UDim2.fromScale(1, 0),

		Size = UDim2.new(0, props.sendButtonContainerWidth + 6, 1, 0),
	}, {
		Layout = React.createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),

		SendButton = React.createElement("TextButton", {
			AutoButtonColor = false,
			BackgroundColor3 = v.Background.Color3,
			BackgroundTransparency = v.Background.Transparency,
			BorderSizePixel = 0,
			Selectable = if hasEmptyInputText then false elseif FFlagExpChatPresetChatGamepadEnabled then nil else false,
			Size = UDim2.fromOffset(size_800, size_800),
			Text = "",
			[React.Event.Activated] = if hasEmptyInputText then nil else onSendActivated,
		}, {
			UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			IconLayout = React.createElement("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
			Icon = React.createElement(Foundation.Icon, {
				name = Foundation.Enums.IconName.ArrowMediumUp,
				size = Foundation.Enums.IconSize.Small,
				style = v.Foreground,
			}),
		}),
	})
end

local function ChatInputBarV2(props)
	local tokens = Foundation.Hooks.useTokens()
	local setTransparency = props.setTransparency
	local chatInputBarSettings = props.chatInputBarSettings
	local chatInputBarBackgroundTransparency = props.chatInputBarBackgroundTransparency
	local isSpatialUIEnabled = props.isSpatialUIEnabled
	local canLocalUserChatDerived = props.canLocalUserChatDerived
	local targetChannelWidth = props.targetChannelWidth
	local showPlaceholderText = props.showPlaceholderText
	local hasEmptyInputText = props.hasEmptyInputText
	local cursor = props.cursor
	local placeholderRef = props.placeholderRef
	local textBoxRef = props.textBoxRef
	local customTextBoxRef = props.customTextBoxRef
	local onAbsoluteSizeChanged = props.onAbsoluteSizeChanged
	local onFocused = props.onFocused
	local onFocusLost = props.onFocusLost
	local onTextChanged = props.onTextChanged
	local onReturnPressedFromOnScreenKeyboard = props.onReturnPressedFromOnScreenKeyboard
	local onSendActivated = props.onSendActivated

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
			InputGroup = React.createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = chatInputBarSettings.BackgroundColor3,
				BackgroundTransparency = setTransparency(chatInputBarBackgroundTransparency, props.transparencyValue),
				LayoutOrder = 1,
				Position = UDim2.fromScale(0, 0),
				Size = UDim2.fromScale(1, 0),
			}, {
				UICorner = React.createElement("UICorner", {
					CornerRadius =
						if FFlagExpChatInputBarV2CornerAndTruncationFix then UDim.new(0, 20) else UDim.new(1, 0),
				}),
				UIStroke = React.createElement("UIStroke", {
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Color = tokens.Color.Stroke.Default.Color3,
					Transparency = setTransparency(tokens.Color.Stroke.Default.Transparency, props.transparencyValue),
				}),
				UIPadding = React.createElement("UIPadding", { PaddingRight = UDim.new(0, 2) }),
				TextContainer = React.createElement("Frame", {
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0, 0),
					Size = UDim2.new(1, -(props.sendButtonContainerWidth + 6), 0, 0),
				}, {
					TargetChannelChip = React.createElement(ChannelChip, {
						transparency = setTransparency(0, props.transparencyValue),
						onAbsoluteSizeChanged = onAbsoluteSizeChanged,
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
						ref = placeholderRef,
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
							TextTransparency = setTransparency(
								if showPlaceholderText and not FFlagExpChatComposerInputBarFigmaParity then 0.5 else 0,
								props.transparencyValue
							),
							TextStrokeTransparency = setTransparency(
								chatInputBarSettings.TextStrokeTransparency,
								props.transparencyValue
							),
							TextStrokeColor3 = chatInputBarSettings.TextStrokeColor3,
							TextWrapped = if FFlagExpChatInputBarV2CornerAndTruncationFix
								then not showPlaceholderText
								else not (FFlagExpChatPresetChatEnabled and showPlaceholderText and props.shouldTruncatePlaceholder),

							TextTruncate = if FFlagExpChatInputBarV2CornerAndTruncationFix and showPlaceholderText
								then Enum.TextTruncate.AtEnd
								elseif FFlagExpChatPresetChatEnabled and showPlaceholderText
								then Enum.TextTruncate.AtEnd
								else nil,

							TextXAlignment = Enum.TextXAlignment.Left,
							TextYAlignment = Enum.TextYAlignment.Top,
							ZIndex = 2,

							[React.Event.Focused] = onFocused,
							[React.Event.FocusLost] = onFocusLost,
							[React.Change.Text] = onTextChanged,
							[React.Event.ReturnPressedFromOnScreenKeyboard] = onReturnPressedFromOnScreenKeyboard,
							ref = if chatInputBarSettings.TextBox then customTextBoxRef else textBoxRef,
						}),
					}),
					UIPadding = React.createElement("UIPadding", {
						PaddingBottom = UDim.new(0, 10),
						PaddingLeft = UDim.new(0, 10),
						PaddingRight = UDim.new(0, 10),
						PaddingTop = UDim.new(0, 10),
					}),
				}),
				SendButtonContainer = if FFlagExpChatInputBarV2CustomSendButton
					then renderCustomSendButton(props, tokens, hasEmptyInputText, onSendActivated)
					else React.createElement("CanvasGroup", {
						AnchorPoint = Vector2.new(1, 0),
						BackgroundTransparency = 1,
						GroupTransparency = props.transparencyValue,
						Position = UDim2.fromScale(1, 0),

						Size = UDim2.new(0, props.sendButtonContainerWidth + 6, 1, 0),
					}, {
						Layout = React.createElement("UIListLayout", {
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							VerticalAlignment = Enum.VerticalAlignment.Center,
						}),

						SendButton = React.createElement(Foundation.IconButton, {
							icon = Foundation.Enums.IconName.ArrowMediumUp,
							variant = if hasEmptyInputText
								then Foundation.Enums.ButtonVariant.Standard
								else Foundation.Enums.ButtonVariant.Emphasis,
							size = Foundation.Enums.InputSize.Small,
							isCircular = true,
							isDisabled = hasEmptyInputText,
							Selectable = if FFlagExpChatPresetChatGamepadEnabled then nil else false,
							onActivated = onSendActivated,
						}),
					}),
			}),
		}),
	})
end

return React.memo(ChatInputBarV2)