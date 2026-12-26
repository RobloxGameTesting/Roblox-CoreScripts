local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local ReactIs = require(parent.ReactIs)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local FFlagChatInputBarGuardInvalidUtf8 = require(parent.SharedFlags).FFlagChatInputBarGuardInvalidUtf8
local FFlagExpChatComposerTextWrap = require(parent.SharedFlags).FFlagExpChatComposerTextWrap
local FFlagExpChatHidePlaceholderUnderOverlay = require(ChatUIPrimitives.Flags.FFlagExpChatHidePlaceholderUnderOverlay)
local FFlagExpChatComposerKeepTrayEntryMounted = require(ChatUIPrimitives.Flags.FFlagExpChatComposerKeepTrayEntryMounted)

local FFlagExpChatComposerKeepTrayEntryOnDisabledOverlay = require(ChatUIPrimitives.Flags.FFlagExpChatComposerKeepTrayEntryOnDisabledOverlay)
local FFlagExpChatComposerReportFocusAfterPick = require(ChatUIPrimitives.Flags.FFlagExpChatComposerReportFocusAfterPick)
local FFlagExpChatAutocompleteResyncKeyboardOnPick = require(ChatUIPrimitives.Flags.FFlagExpChatAutocompleteResyncKeyboardOnPick)

local FFlagExpChatLegacyAutocompleteReportFocusAfterPick = require(ChatUIPrimitives.Flags.FFlagExpChatLegacyAutocompleteReportFocusAfterPick)

local getTextLengthIfValidUtf8 = require(script.Parent.getTextLengthIfValidUtf8)
local ChannelChip = require(script.Parent.ChannelChip)
local AutocompleteTypes = require(ChatUIPrimitives.universal.Autocomplete.AutocompleteTypes)
local ChatAutocompleteDropdown = require(script.Parent.Autocomplete.ChatAutocompleteDropdown)
local useChatAutocompleteEngine = require(script.Parent.Autocomplete.useChatAutocompleteEngine)
local useAutocompleteSources = require(ChatUIPrimitives.universal.Autocomplete.useAutocompleteSources)
local ExpressionTrayView = require(ChatUIPrimitives.Components.ExpressionTray.ExpressionTrayView)
local useExpressionTray = require(ChatUIPrimitives.Hooks.useExpressionTray)

local function getPlaceholderText(props) -- 2 equivalent calls inferred from this helper
	if FFlagExpChatHidePlaceholderUnderOverlay and props.centerOverlay ~= nil and props.centerOverlayTextHidden then
		return ""
	end
	return props.placeholderText or ""
end

local function fade(p: number, p2: number): number -- 4 equivalent calls inferred from this helper
	return p + p2 * (1 - p)
end

local function deriveTransparency(p: number, transparencyValue) -- 7 equivalent calls inferred from this helper
	if ReactIs.isBinding(transparencyValue) then
		return transparencyValue:map(function(value: number)
			return fade(p, value) -- inferred equivalent call
		end)
	end

	return fade(p, transparencyValue) -- inferred equivalent call
end

local function deriveBackgroundStyle(color: Color3, p: number, object)
	if ReactIs.isBinding(object) then
		return object:map(function(value: number)
			return { Color3 = color, Transparency = fade(p, value) } -- inferred equivalent call
		end)
	end
	return { Color3 = color, Transparency = fade(p, object) } -- inferred equivalent call
end

local function withVariant(expressionTray, variant) -- 2 equivalent calls inferred from this helper
	local clone = table.clone(expressionTray)
	clone.variant = variant
	return clone
end

local function renderDropdown(props)
	if props.props.autocomplete == nil and props.props.autocompleteOptions == nil then
		return nil
	end
	local autocomplete = props.autocomplete
	return React.createElement(ChatAutocompleteDropdown, {
		isOpen = autocomplete.isOpen,
		results = autocomplete.results,
		selectedIndex = autocomplete.selectedIndex,
		keyboardIndex = autocomplete.keyboardIndex,
		renderEntry = autocomplete.renderEntry,
		anchorRef = props.barContainerRef,
		onHover = autocomplete.setSelectedIndex,
		onSelect = props.onCommitSelection,
		onDismiss = autocomplete.dismiss,
	})
end

local function renderSideChip(props)
	return React.createElement(ChannelChip, {
		transparency = props.transparencyValue,
		sideChipText = props.props.sideChipText,
		showSideChip = props.props.showSideChip,
		onSideChipActivated = props.props.onSideChipActivated,
		onAbsoluteSizeChanged = props.onChannelChipAbsoluteSizeChanged,
	})
end

local function renderSendButton(props)
	return React.createElement(Foundation.IconButton, {
		icon = Foundation.Enums.IconName.ArrowMediumUp,
		variant = if props.isSendDisabled
			then Foundation.Enums.ButtonVariant.Standard
			else Foundation.Enums.ButtonVariant.Emphasis,
		size = Foundation.Enums.InputSize.Small,
		isCircular = true,
		isDisabled = props.isSendDisabled,
		onActivated = props.onSendActivated,
	})
end

local function renderLegacy(props)
	local tokens = props.tokens
	local props2 = props.props
	local textSize = props2.textSize or tokens.Typography.CaptionMedium.FontSize

	local hasPrimary = props2.primary ~= nil
	local v = not props.shouldReplaceDisabledContent
		and (not props.hasLeadingAction or not props.isEmpty and props.canChat)
		and not hasPrimary
	local xOffset = if props.showLeadingAction then 36 else 0
	local v2 = if v or hasPrimary then props.sendButtonContainerWidth + 6 else 0

	return React.createElement(Foundation.View, {
		tag = "auto-y",
		Size = UDim2.new(1, 0, 0, 0),
		ref = props.barContainerRef,
	}, {
		Dropdown = renderDropdown(props),
		TrayOverlay = props.trayOverlay,
		Container = React.createElement(Foundation.View, {
			tag = "auto-y",
			Size = UDim2.fromScale(1, 0),
		}, {
			InputGroup = React.createElement(Foundation.View, {
				LayoutOrder = 2,
				cornerRadius = UDim.new(0, 20),
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.fromScale(1, 0),
				backgroundStyle = deriveBackgroundStyle(props.surfaceColor, 0.2, props.transparencyValue),
				stroke = {
					Color = tokens.Color.Stroke.Default.Color3,
					Transparency = deriveTransparency(tokens.Color.Stroke.Default.Transparency, props.transparencyValue), -- inferred equivalent call
				},
				padding = { right = UDim.new(0, 2) },
			}, {
				CustomDisabledContent = if props.shouldReplaceDisabledContent then props2.disabledOverlay else nil,

				LeadingActionContainer = if props.showLeadingAction
					then React.createElement(Foundation.View, {
						tag = "position-top-left",
						Size = UDim2.new(0, xOffset, 1, 0),
					}, {
						Layout = React.createElement("UIListLayout", {
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							VerticalAlignment = Enum.VerticalAlignment.Center,
						}),
						Action = props.leadingAddon,
					})
					else nil,

				TextContainer = if not props.shouldReplaceDisabledContent
					then React.createElement(Foundation.View, {
						tag = "auto-y",
						Position = UDim2.fromOffset(xOffset, 0),
						Size = UDim2.new(1, -(xOffset + v2), 0, 0),
						padding = {
							top = UDim.new(0, 10),
							bottom = UDim.new(0, 10),
							left = UDim.new(0, 10),
							right = UDim.new(0, 10),
						},
					}, {
						SideChip = renderSideChip(props),

						CenterOverlay = props2.centerOverlay,

						DisabledLabel = if not props.canChat
							then React.createElement(Foundation.Text, {
								tag = "position-top-right anchor-top-right auto-y text-caption-medium text-wrap text-align-x-left text-align-y-top content-muted",
								Text = props2.disabledChatPlaceholderText or "",
								Size = props.reserveSize,
								TextTransparency = deriveTransparency(0.5, props.transparencyValue), -- inferred equivalent call
							})
							else nil,

						TextBoxContainer = if props.canChat
							then React.createElement(Foundation.View, {
								tag = "position-top-right anchor-top-right auto-y",
								Size = props.reserveSize,
							}, {
								TextBox = React.createElement("TextBox", {
									AnchorPoint = Vector2.new(0, 0),
									AutomaticSize = Enum.AutomaticSize.XY,
									BackgroundTransparency = 1,
									ClearTextOnFocus = false,
									MaxVisibleGraphemes = props2.maximumCharacterLimit or -1,
									FontFace = props2.fontFace
										or normalizeFontFace(tokens.Typography.CaptionMedium.Font),
									PlaceholderText = getPlaceholderText(props2), -- inferred equivalent call
									PlaceholderColor3 = props.placeholderColor,
									Size = UDim2.fromScale(1, 0),
									Text = props2.defaultValue or "",
									TextColor3 = props.textColor,
									TextSize = textSize,
									TextTransparency = if props2.centerOverlay ~= nil and props2.centerOverlayTextHidden
										then 1
										else deriveTransparency(0, props.transparencyValue), -- inferred equivalent call
									TextWrapped = true,
									TextXAlignment = Enum.TextXAlignment.Left,
									TextYAlignment = Enum.TextYAlignment.Top,
									TextEditable = props2.enableFocusedWrite ~= false,
									ZIndex = 2,

									[React.Change.Text] = props.onTextChanged,
									[React.Event.ReturnPressedFromOnScreenKeyboard] = props.onReturnPressedFromOnScreenKeyboard,
									[React.Event.Focused] = props.onFocused,
									[React.Event.FocusLost] = props.onFocusLost,
									ref = props.textBoxRef,
									SelectionImageObject = props2.selectionImageObject,
									Selectable = if props2.selectionImageObject ~= nil then true else nil,
								}),
							})
							else nil,
					})
					else nil,

				SendButtonContainer = if v or hasPrimary
					then React.createElement("CanvasGroup", {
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
						SendButton = if hasPrimary then props2.primary else renderSendButton(props),
					})
					else nil,
			}),
		}),
	})
end

local function renderComposer(props)
	local tokens = props.tokens
	local props2 = props.props
	local fontSize = tokens.Typography.BodyMedium.FontSize
	local hasPrimary = props2.primary ~= nil
	local flag = not props.shouldReplaceDisabledContent
	local v = props.sendButtonContainerWidth + 6
	local textWrapped = FFlagExpChatComposerTextWrap and props2.textWrapped == true

	return React.createElement(Foundation.View, {
		tag = "size-full-0 auto-y",
		ref = props.barContainerRef,
	}, {
		Dropdown = renderDropdown(props),
		TrayOverlay = props.trayOverlay,
		Container = React.createElement(
			Foundation.View,
			{ tag = "row align-y-center gap-small size-full-0 auto-y" },
			{
				LeadingButton = if FFlagExpChatComposerKeepTrayEntryMounted
					then (if props.hasLeadingAction then React.createElement(Foundation.View, {
						LayoutOrder = 1,
						tag = "auto-xy",
						Visible = props.showLeadingAction,
					}, { Action = props.leadingAddon }) else nil)
					elseif props.showLeadingAction then React.createElement(
						Foundation.View,
						{ LayoutOrder = 1, tag = "auto-xy" },
						{ Action = props.leadingAddon }
					)
					else nil,

				InputGroup = React.createElement(Foundation.View, {
					LayoutOrder = 2,
					cornerRadius = UDim.new(0, if textWrapped then 20 else tokens.Radius.Circle),
					tag = "grow size-0 auto-y",
					backgroundStyle = props.pillBackgroundStyle,
					stroke = props.pillStroke,
					sizeConstraint = { MinSize = Vector2.new(0, 40) },
					padding = { right = UDim.new(0, 4) },
				}, {
					CustomDisabledContent = if props.shouldReplaceDisabledContent then props2.disabledOverlay else nil,

					TextContainer = if not props.shouldReplaceDisabledContent
						then React.createElement(Foundation.View, {
							tag = "auto-y",
							AnchorPoint = if textWrapped then Vector2.new(0, 0) else Vector2.new(0, 0.5),
							Position = if textWrapped then UDim2.fromScale(0, 0) else UDim2.fromScale(0, 0.5),
							ClipsDescendants = true,
							Size = UDim2.new(1, -v, 0, 0),
							padding = {
								left = UDim.new(0, 16),
								right = UDim.new(0, 4),
								top = UDim.new(0, 10),
								bottom = UDim.new(0, 10),
							},
						}, {
							SideChip = renderSideChip(props),

							CenterOverlay = props2.centerOverlay,

							DisabledLabel = if not props.canChat
								then React.createElement(Foundation.Text, {
									tag = "position-top-right anchor-top-right auto-y text-body-medium text-align-x-left text-truncate-end content-muted",
									Text = props2.disabledChatPlaceholderText or "",
									Size = props.reserveSize,
									TextTransparency = deriveTransparency(0.5, props.transparencyValue), -- inferred equivalent call
								})
								else nil,

							TextBoxContainer = if props.canChat
								then React.createElement(Foundation.View, {
									tag = "position-top-right anchor-top-right auto-y clip",
									Size = props.reserveSize,
								}, {
									TextBox = React.createElement("TextBox", {
										AnchorPoint = Vector2.new(0, 0),
										AutomaticSize = Enum.AutomaticSize.Y,
										BackgroundTransparency = 1,
										ClearTextOnFocus = false,
										MaxVisibleGraphemes = props2.maximumCharacterLimit or -1,
										FontFace = props2.fontFace
											or normalizeFontFace(tokens.Typography.BodyMedium.Font),
										PlaceholderText = getPlaceholderText(props2), -- inferred equivalent call
										PlaceholderColor3 = props.composerPlaceholderColor,
										Size = if textWrapped then UDim2.new(1, 0, 0, 20) else UDim2.fromScale(1, 0),
										Text = props2.defaultValue or "",
										TextColor3 = props.textColor,
										TextSize = fontSize,
										TextTransparency = if props2.centerOverlay ~= nil and props2.centerOverlayTextHidden
											then 1
											else props.textTransparency,
										TextWrapped = textWrapped,
										TextXAlignment = Enum.TextXAlignment.Left,
										TextYAlignment = Enum.TextYAlignment.Center,
										TextEditable = props2.enableFocusedWrite ~= false,
										ZIndex = 2,

										[React.Change.Text] = props.onTextChanged,
										[React.Event.ReturnPressedFromOnScreenKeyboard] = props.onReturnPressedFromOnScreenKeyboard,
										[React.Event.Focused] = props.onFocused,
										[React.Event.FocusLost] = props.onFocusLost,
										ref = props.textBoxRef,
										SelectionImageObject = props2.selectionImageObject,
										Selectable = if props2.selectionImageObject ~= nil then true else nil,
									}),
								})
								else nil,
						})
						else nil,

					SendButtonContainer = if flag
						then React.createElement("CanvasGroup", {
							AnchorPoint = Vector2.new(1, 0),
							AutomaticSize = Enum.AutomaticSize.X,
							BackgroundTransparency = 1,
							GroupTransparency = props.pillTransparency,
							Position = UDim2.fromScale(1, 0),
							Size = UDim2.new(0, 0, 1, 0),
						}, {
							Layout = React.createElement("UIListLayout", {
								HorizontalAlignment = Enum.HorizontalAlignment.Center,
								VerticalAlignment = Enum.VerticalAlignment.Center,
							}),
							SendButton = if hasPrimary then props2.primary else renderSendButton(props),
						})
						else nil,
				}),
			}
		),
	})
end

local function ChatInputBarView(props)
	local tokens = Foundation.Hooks.useTokens()

	local themedColors = props.themedColors

	local color3 =
		if themedColors then tokens.Color.Surface.Surface_100.Color3 else tokens.DarkMode.Surface.Surface_100.Color3

	local color3_2
	if themedColors then
		color3_2 = tokens.Color.Content.Muted.Color3
	else
		color3_2 = tokens.DarkMode.Content.Muted.Color3
	end

	local color3_3
	if themedColors then
		color3_3 = tokens.Color.Content.Emphasis.Color3
	else
		color3_3 = tokens.DarkMode.Content.Emphasis.Color3
	end

	local color3_4
	if themedColors then
		color3_4 = tokens.Color.Content.Default.Color3
	else
		color3_4 = tokens.DarkMode.Content.Default.Color3
	end

	local onChange = props.onChange
	local onSend = props.onSend
	local canLocalUserChat = props.canLocalUserChat
	local transparencyValue = props.transparencyValue or 0
	local maximumCharacterLimit = props.maximumCharacterLimit
	local shouldReplaceDisabledContent = not canLocalUserChat and props.disabledOverlay ~= nil

	local pillStrokeStyle = props.pillStrokeStyle
	local pillTransparency = React.useMemo(function()
		if not canLocalUserChat and pillStrokeStyle == nil then
			return (deriveTransparency(0.5, transparencyValue)) -- inferred equivalent call
		end
		return transparencyValue
	end, { canLocalUserChat, transparencyValue, pillStrokeStyle })
	local pillBackgroundStyle = React.useMemo(function()
		return deriveBackgroundStyle(color3, 0.2, pillTransparency)
	end, { color3, pillTransparency })
	local pillStroke = React.useMemo(function()
		if pillStrokeStyle then
			return {
				Color = pillStrokeStyle.Color3,
				Transparency = deriveTransparency(pillStrokeStyle.Transparency or 0, transparencyValue), -- inferred equivalent call
			}
		end
		return {
			Color = tokens.Color.Stroke.Default.Color3,
			Transparency = deriveTransparency(tokens.Color.Stroke.Default.Transparency, pillTransparency), -- inferred equivalent call
		}
	end, { tokens, pillTransparency, pillStrokeStyle, transparencyValue })
	local textTransparency = React.useMemo(function()
		return deriveTransparency(0, transparencyValue)
	end, { transparencyValue })

	local ref = React.useRef(nil)
	local textBoxRef = props.textBoxRef or ref
	local ref2 = React.useRef(nil)
	local chatAutocompleteEngine = useChatAutocompleteEngine(
		textBoxRef,
		props.autocomplete,
		if FFlagExpChatLegacyAutocompleteReportFocusAfterPick or FFlagExpChatAutocompleteResyncKeyboardOnPick then props.onFocusGained else nil
	)

	local autocompleteSources = useAutocompleteSources(
		textBoxRef,
		props.autocompleteOptions,
		nil,
		if FFlagExpChatComposerReportFocusAfterPick or FFlagExpChatAutocompleteResyncKeyboardOnPick then props.onFocusGained else nil
	)

	local autocomplete = if props.autocompleteOptions ~= nil then autocompleteSources else chatAutocompleteEngine
	local ref3 = React.useRef(props.defaultValue or "")
	local state, setState = React.useState(function()
		return (props.defaultValue or "") == ""
	end)

	local state2, setState2 = React.useBinding(0)

	local onChannelChipAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState2(guiObject.AbsoluteSize.X)
	end, {})

	local size_200 = tokens.Size.Size_200
	local composerLayout = props.composerLayout == true
	local reserveSize = React.useMemo(function()
		if composerLayout then
			return state2:map(function(value: number): UDim2
				local v = if value > 0 then value + size_200 else 0
				return UDim2.new(1, -v, 0, 0)
			end)
		end
		return state2:map(function(value: number)
			return UDim2.new(1, -(value + size_200), 0, 0)
		end)
	end, { state2, size_200, composerLayout })

	local onSendActivated = React.useCallback(function()
		local current = textBoxRef.current
		local text = if current then current.Text else ""
		if text == "" then
			return
		end
		onSend(text)
		if current then
			current.Text = ""
		end
		setState(true)
	end, { onSend, textBoxRef })

	local onReturnPressedFromOnScreenKeyboard = React.useCallback(function()
		local current = textBoxRef.current
		if current then
			current:ReleaseFocus(true)
		end
	end, { textBoxRef })

	local onTextChanged = React.useCallback(function(guiObject)
		local text = guiObject.Text
		if maximumCharacterLimit ~= nil then
			if FFlagChatInputBarGuardInvalidUtf8 then
				local textLengthIfValidUtf8 = getTextLengthIfValidUtf8(text)
				if textLengthIfValidUtf8 ~= nil then
					if textLengthIfValidUtf8 > maximumCharacterLimit then
						guiObject.Text = ref3.current
						return
					end
					ref3.current = text
				end
			else
				local result = utf8.nfcnormalize(text)
				if (utf8.len(result) or #result) > maximumCharacterLimit then
					guiObject.Text = ref3.current
					return
				end
				ref3.current = text
			end
		end
		setState(text == "")
		if onChange then
			onChange(text)
		end
		autocomplete.onTextChanged(text)
	end, { onChange, maximumCharacterLimit, autocomplete.onTextChanged })

	local onFocused = React.useCallback(function()
		if props.onFocusGained then
			props.onFocusGained()
		end
	end, { props.onFocusGained })

	local callback = React.useCallback(function(guiObject)
		if props.autocompleteOptions ~= nil then
			setState(guiObject.Text == "")
		end
	end, { props.autocompleteOptions })

	local onCommitSelection = React.useCallback(function(p: number)
		autocomplete.commitSelection(p)
		local current = textBoxRef.current
		if current ~= nil then
			callback(current)
		end
	end, { autocomplete.commitSelection, textBoxRef, callback })

	local onFocusLost = React.useCallback(
		function(_, flag: boolean)
			local current = textBoxRef.current
			if current and autocomplete.interceptSend(current, flag) then
				callback(current)
			elseif flag then
				onSendActivated()
			end
			if props.onFocusLost then
				props.onFocusLost()
			end
		end,
		{
			onSendActivated,
			props.onFocusLost,
			textBoxRef,
			autocomplete.interceptSend,
			callback,
		}
	)

	React.useEffect(function()
		if not canLocalUserChat then
			setState(true)
		end
	end, { canLocalUserChat })

	local expressionTray = useExpressionTray(props.expressionTray)
	local element
	local trayOverlay
	if expressionTray ~= nil and expressionTray.isVisible then
		element = React.createElement(ExpressionTrayView, withVariant(expressionTray, "entry")) -- inferred equivalent call
		trayOverlay = React.createElement(ExpressionTrayView, withVariant(expressionTray, "overlay")) -- inferred equivalent call
	end

	local leadingAddon = if element ~= nil then element else props.leftAddon
	local hasLeadingAction = leadingAddon ~= nil

	local showLeadingAction
	if FFlagExpChatComposerKeepTrayEntryOnDisabledOverlay then
		showLeadingAction = hasLeadingAction and state and (element ~= nil or not shouldReplaceDisabledContent)
	else
		showLeadingAction = hasLeadingAction and state and not shouldReplaceDisabledContent
	end

	if FFlagExpChatComposerKeepTrayEntryMounted then
		local v = props.composerLayout == true
			and expressionTray ~= nil
			and expressionTray.isOpen
			and not showLeadingAction
		local onPressedOutside = if expressionTray ~= nil then expressionTray.onPressedOutside else nil
		React.useEffect(function()
			if v and onPressedOutside ~= nil then
				onPressedOutside()
			end
		end, { v, onPressedOutside })
	end

	assert(
		props.autocomplete == nil or props.autocompleteOptions == nil,
		"Pass autocomplete or autocompleteOptions, not both"
	)

	local props2 = {
		tokens = tokens,
		props = props,
		leadingAddon = leadingAddon,
		trayOverlay = trayOverlay,
		canChat = canLocalUserChat,
		isEmpty = state,
		isSendDisabled = state or not canLocalUserChat,
		hasLeadingAction = hasLeadingAction,
		showLeadingAction = showLeadingAction,
		shouldReplaceDisabledContent = shouldReplaceDisabledContent,
		transparencyValue = transparencyValue,
		textColor = color3_3,
		surfaceColor = color3,
		placeholderColor = color3_2,
		composerPlaceholderColor = color3_4,
		pillTransparency = pillTransparency,
		pillBackgroundStyle = pillBackgroundStyle,
		pillStroke = pillStroke,
		textTransparency = textTransparency,
		textBoxRef = textBoxRef,
		barContainerRef = ref2,
		reserveSize = reserveSize,
		autocomplete = autocomplete,
		sendButtonContainerWidth = 30,
		onChannelChipAbsoluteSizeChanged = onChannelChipAbsoluteSizeChanged,
		onSendActivated = onSendActivated,
		onCommitSelection = onCommitSelection,
		onReturnPressedFromOnScreenKeyboard = onReturnPressedFromOnScreenKeyboard,
		onTextChanged = onTextChanged,
		onFocused = onFocused,
		onFocusLost = onFocusLost,
	}

	if props.composerLayout == true then
		return renderComposer(props2)
	end
	return renderLegacy(props2)
end

return React.memo(ChatInputBarView)