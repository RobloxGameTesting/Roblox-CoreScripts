local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local UserInputService = game:GetService("UserInputService")

local SocialLibraries = require(AppChat.SocialLibraries)
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local GetTextSize = require(parent.Style).GetTextSize
local Text = require(parent.AppCommonLib).Text
local UIBlox = require(parent.UIBlox)
local BuilderIcons = require(parent.BuilderIcons)
local useStyle = UIBlox.Core.Style.useStyle
local isKeyCodePressed = require(AppChat.Components.ChatConversation.Utils.isKeyCodePressed)
local default = require(parent.LoggingProtocol).default
local Cryo = require(parent.Cryo)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local CallbackInputBox = SocialLibraries.Components.CallbackInputBox
local ChatInputBoxDisabled = require(script.Parent.ChatInputBoxDisabled)
local isMessageValid = require(script.Parent.isMessageValid)
local MessageCharacterLimit = require(script.Parent.MessageCharacterLimit)
local useKeystrokeCollection = require(script.Parent.Hooks.useKeystrokeCollection)
local useInputConnections = require(script.Parent.Hooks.useInputConnections)
local useChatPagePadding = require(AppChat.Contexts.ChatPagePadding.useChatPagePadding)
local useIsSpatial = require(parent.Responsive).useIsSpatial

local SendButtonClickActionResult = require(AppChat.Analytics.Enums.SendButtonClickActionResult)
local types = require(AppChat.types)
local FFlagAppChatConsoleFocusFixes = require(AppChat.Flags.FFlagAppChatConsoleFocusFixes)
local useChatWideModeFocus = require(AppChat.Contexts.ChatWideModeFocus.useChatWideModeFocus)

local v = {
	userInputService = UserInputService,
	initialInputText = "",
	placeholderText = "Write a message",
	inputBarDisabledText = "Chat Disabled",
	inputBarRef = nil,
	inputBoxRef = nil,
	onDisabledInputBarActivated = function() end,
	LayoutOrder = 0,
	maxCharacterLength = MessageCharacterLimit,
	maxKeystrokeDataLength = 200,
	messageListRef = nil,
	onHeightChanged = function(_) end,
	onPositionChanged = function(_) end,
	onFocusLost = function() end,
	isDisabled = false,
	disabledEndTimestampDisplay = nil,
	onSendBtnClicked = function(_) end,
	onSendChat = function(_) end,
	onTextChanged = function(_) end,
	eventLoggingFunc = default.logRobloxTelemetryEvent,
	textChangedFallback = false,
	moreMenuEnabled = false,
}

local function heightOfNLines(p: number, font, p2, value: number?) -- 2 equivalent calls inferred from this helper
	return GetTextSize(string.rep("A\n", p - 1), p2, font, Vector2.new(value or 10000, 10000)).Y
end

local function ChatInputBar(input)
	local union = Cryo.Dictionary.union(v, input)

	local state, setState = React.useState(0)
	local state2, setState2 = React.useState(0)
	local bgactionemphasis, setBgactionemphasis = React.useState(false)

	local ref = React.useRef(nil)
	if union.inputBoxRef then
		ref = union.inputBoxRef
	end
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	if union.inputBarRef then
		ref2 = union.inputBarRef
	end
	local ref4 = React.useRef(Enum.KeyCode.None)
	local ref5 = ReactFocusNavigation.useEventHandler(
		FocusNavigationEventNameEnum.NavigateBack,
		function(object)
			if object.eventData and ref4.current == object.eventData.KeyCode then
				object:cancel()
				ref4.current = Enum.KeyCode.None
			end
		end,
		"Bubble",
		ref2
	)
	local ref6 = React.useRef(union.initialInputText or "")
	local ref7 = React.useRef(false)
	local ref8 = React.useRef(union.textChangedFallback or not UserInputService.KeyboardEnabled)

	local visible, setVisible = React.useBinding(ref6.current ~= "")

	useChatPagePadding()
	local chatWideModeFocus = if FFlagAppChatConsoleFocusFixes then useChatWideModeFocus() else nil
	local tokens = Foundation.Hooks.useTokens()
	local style = useStyle()
	local font = tokens.Typography.BodyLarge.Font
	local product = style.Font.BaseSize * style.Font.Body.RelativeSize

	local result = React.useMemo(function()
		return heightOfNLines(4, font, product, state) -- inferred equivalent call
	end, { font, product, state })
	local result2 = React.useMemo(function()
		return heightOfNLines(1, font, product) -- inferred equivalent call
	end, { font, product })

	local keystrokeCollection = useKeystrokeCollection({
		eventLoggingFunc = union.eventLoggingFunc,
		maxKeystrokeDataLength = union.maxKeystrokeDataLength,
	})

	local callback = React.useCallback(function()
		return ref6.current and isMessageValid(ref6.current, union.maxCharacterLength)
	end, { union.maxCharacterLength })

	local focusNavigation = React.useContext(ReactFocusNavigation.FocusNavigationContext)
	local onActivated = React.useCallback(
		function()
			local current = ref6.current
			if ref.current then
				current = ref.current.Text or ""
			end
			local trimmed = Text.Trim(current)

			local _none = SendButtonClickActionResult.None
			local v

			if callback() and isMessageValid(trimmed, union.maxCharacterLength) then
				if ref.current then
					ref.current.Text = ""
				end

				if focusNavigation and focusNavigation.focusedGuiObject:getValue() == ref3.current then
					focusNavigation:focusGuiObject(ref2.current, false)
				end

				ref6.current = ""
				setVisible(false)

				if trimmed == "/shrug" then
					union.onSendChat("¯\\_(ツ)_/¯")
				else
					union.onSendChat(trimmed)
				end
				v = SendButtonClickActionResult.WillSend

				local listRef = union.messageListRef
					and union.messageListRef.current
					and union.messageListRef.current._listRef
				if listRef then
					listRef:scrollToOffset({ offset = 0 })
				end
			elseif callback() then
				v = SendButtonClickActionResult.MessageInvalid
			else
				v = SendButtonClickActionResult.ButtonInactive
			end

			union.onSendBtnClicked(v)

			keystrokeCollection.sendKeystrokeEventOnSend()
		end,
		{
			callback,
			union.onSendChat,
			union.onSendBtnClicked,
			keystrokeCollection.sendKeystrokeEventOnSend,
			focusNavigation,
		}
	)

	local onInputEnded = React.useCallback(function(input, _)
		if keystrokeCollection and not ref8.current and input.UserInputType == Enum.UserInputType.Keyboard then
			keystrokeCollection.recordKeystroke(false, input.KeyCode)
		end
	end, { keystrokeCollection.recordKeystroke })

	local onInputBegan = React.useCallback(
		function(input, _)
			if keystrokeCollection and not ref8.current and input.UserInputType == Enum.UserInputType.Keyboard then
				keystrokeCollection.recordKeystroke(true, input.KeyCode)
			end
			if isKeyCodePressed({ input }, Enum.KeyCode.Return, Enum.KeyCode.KeypadEnter) and not isKeyCodePressed(
				union.userInputService:GetKeysPressed(),
				Enum.KeyCode.LeftShift,
				Enum.KeyCode.RightShift
			) then
				onActivated()
			end
		end,
		{
			union.userInputService,
			keystrokeCollection.recordKeystroke,
			keystrokeCollection.sendKeystrokeEventOnSend,
			onActivated,
		}
	)

	local inputConnections = useInputConnections({
		userInputService = union.userInputService,
		onInputBegan = onInputBegan,
		onInputEnded = onInputEnded,
		onFocusLost = union.onFocusLost,
	})

	local callback2 = React.useCallback(function(p: string, x: number)
		local y = GetTextSize(p, product, tokens.Typography.BodyLarge.Font, Vector2.new(x, 10000)).Y

		local sum = product + math.min(y, result)

		if union.onHeightChanged then
			union.onHeightChanged(sum)
		end

		return sum
	end, { tokens, result, union.onHeightChanged, font, product })

	local textChangedCallback = React.useCallback(
		function(current: string)
			if not ref7.current then
				return
			end

			ref6.current = current
			setVisible(current ~= "")
			setBgactionemphasis(callback())

			if keystrokeCollection and ref8.current then
				keystrokeCollection.recordTextChange(current)
			end

			local result = callback2(current, state)
			setState2(result)

			if union.onTextChanged then
				union.onTextChanged(current)
			end
		end,
		{ keystrokeCollection.recordTextChange, callback2, union.onTextChanged, state }
	)

	local callback3 = React.useCallback(function(guiObject)
		local result = callback2(ref6.current, guiObject.AbsoluteSize.X)
		setState(guiObject.AbsoluteSize.X)
		setState2(result)
	end, { callback2 })

	local onActivated2 = React.useCallback(function()
		if ref.current then
			ref.current:CaptureFocus()
		end
	end, {})

	React.useEffect(function()
		ref7.current = true
		return function()
			ref7.current = false
			if union.onHeightChanged then
				union.onHeightChanged(0)
			end
		end
	end, { union.onHeightChanged })

	React.useEffect(
		function()
			local focusLostConnection
			if ref and ref.current then
				ref.current.Selectable = false
				focusLostConnection = ref.current.FocusLost:Connect(
					function(_: boolean, inputObject)
						if inputObject then
							ref4.current = inputObject.KeyCode
						else
							ref4.current = Enum.KeyCode.None
						end
					end
				)
			end
			return function()
				if focusLostConnection then
					focusLostConnection:Disconnect()
				end
			end
		end,
		{}
	)

	local moreMenuEnabled = union.moreMenuEnabled
	local isSpatial = useIsSpatial()
	local yOffset = if state2 ~= 0 then state2 else callback2(ref6.current, state)
	local sum = product + result2
	local isDisabled = union.isDisabled
	return React.createElement(Foundation.View, {
		tag = {
			["padding-x-xlarge"] = not moreMenuEnabled,

			fill = moreMenuEnabled,
		},
		Size = UDim2.new(if moreMenuEnabled then 0 else 1, 0, 0, yOffset),
		LayoutOrder = union.LayoutOrder,
		onAbsolutePositionChanged = union.onPositionChanged,
	}, {
		inputBar = React.createElement(Foundation.View, {
			tag = {
				["row size-full"] = true,
				["stroke-emphasis stroke-thick"] = not isDisabled,
				["stroke-alert"] = isDisabled,
			},
			onActivated = onActivated2,
			ref = ref5,
			cornerRadius = UDim.new(0, sum / 2),
			selection = {
				Selectable = true,
				NextSelectionRight = ref3,
				NextSelectionLeft = if FFlagAppChatConsoleFocusFixes and chatWideModeFocus
					then chatWideModeFocus.conversationListRef
					else nil,
			},

			cursor = {
				radius = UDim.new(0, sum / 2),
				offset = 0,
			},
			LayoutOrder = 1,
		}, {
			inputBoxWrapper = React.createElement(Foundation.View, {
				tag = "size-0-full fill padding-left-large",
				padding = {
					top = UDim.new(0, product / 2),
					bottom = UDim.new(0, product / 2),
				},
				LayoutOrder = 1,
			}, {
				inputBox = if isDisabled
					then React.createElement(ChatInputBoxDisabled, {
						bodyText = union.inputBarDisabledText,
						font = font,
						contentSize = product,
						endTimestamp = union.disabledEndTimestampDisplay,
						onActivated = union.onDisabledInputBarActivated,
					})
					else React.createElement(CallbackInputBox, {
						initialInputText = union.initialInputText,
						inputTextFont = font,
						inputTextColor3 = style.Theme.TextEmphasis.Color,
						inputTextSize = product,
						inputTextXAlignment = Enum.TextXAlignment.Left,

						inputTextYAlignment = Enum.TextYAlignment.Center,

						placeholderText = union.placeholderText,
						placeholderTextColor3 = style.Theme.TextMuted.Color,
						placeholderTextTransparency = style.Theme.TextMuted.Transparency,

						clipsDescendants = false,
						multiLine = not isSpatial,
						manualFocusRelease = true,
						textWrapped = true,
						focusChangedCallback = inputConnections.focusChanged,

						clearButtonDisabled = true,
						clearButtonSize = 0,

						textChangedCallback = textChangedCallback,
						[React.Change.AbsoluteSize] = callback3,
						inputBoxRef = ref,
						returnPressedFromOnScreenKeyboardCallback = if isSpatial then onActivated else nil,
					}),
			}),

			sendButtonColumn = React.createElement(Foundation.View, {
				tag = "col size-0-full auto-x align-y-bottom",
				LayoutOrder = 2,
				Visible = visible,
			}, {
				sendButtonWrapper = React.createElement(Foundation.View, {
					tag = "col flex-around padding-small",
					Size = UDim2.new(0, sum, 0, sum),
				}, {
					sendButton = React.createElement(Foundation.View, {
						tag = {
							["col radius-circle flex-around"] = true,
							["bg-action-emphasis"] = bgactionemphasis,
							["bg-action-standard"] = not bgactionemphasis,
						},
						Size = UDim2.new(
							0,
							sum - tokens.Padding.Small,
							0,
							sum - tokens.Padding.Small
						),
						isDisabled = not bgactionemphasis,
						onActivated = onActivated,
						selection = {
							Selectable = true,
							NextSelectionLeft = ref2,
						},
						cursor = {
							radius = UDim.new(0, sum / 2),
							offset = tokens.Padding.Small / 2,
						},
						ref = ref3,
					}, {
						sendButtonIcon = React.createElement(Foundation.Icon, {
							style = tokens.Color.ActionEmphasis.Foreground,
							size = Foundation.Enums.IconSize.Small,
							name = BuilderIcons.Icon.ArrowLargeUp,
						}),
					}),
				}),
			}),
		}),
	})
end

return React.memo(ChatInputBar)