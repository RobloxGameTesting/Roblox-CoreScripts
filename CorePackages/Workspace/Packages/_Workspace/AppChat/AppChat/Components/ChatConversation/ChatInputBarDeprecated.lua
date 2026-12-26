local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local SocialLibraries = require(AppChat.SocialLibraries)
local Roact = require(parent.Roact)
local Text = require(parent.AppCommonLib).Text
local GetTextSize = require(parent.Style).GetTextSize
local isTenFootInterface = require(parent.AppCommonLib).isTenFootInterface
local UIBlox = require(parent.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local IconSize = UIBlox.App.Constant.IconSize
local Interactable = UIBlox.Core.Control.Interactable
local withStyle = UIBlox.Style.withStyle
local isMessageValid = require(script.Parent.isMessageValid)
local MessageCharacterLimit = require(script.Parent.MessageCharacterLimit)
local isKeyCodePressed = require(AppChat.Components.ChatConversation.Utils.isKeyCodePressed)
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local default = require(parent.LoggingProtocol).default
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local withChatPagePadding = require(AppChat.Contexts.ChatPagePadding.withChatPagePadding)
local withSelectionCursorProvider = UIBlox.App.SelectionImage.withSelectionCursorProvider
local CursorKind = UIBlox.App.SelectionImage.CursorKind
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local CallbackInputBox = SocialLibraries.Components.CallbackInputBox
local ChatInputBoxDisabled = require(AppChat.Components.ChatConversation.ChatInputBoxDisabled)

local SendButtonClickActionResult = require(AppChat.Analytics.Enums.SendButtonClickActionResult)
local getAppFeaturePolicies = require(parent.UniversalAppPolicy).getAppFeaturePolicies

local IsVRAppBuild = require(parent.AppCommonLib).IsVRAppBuild

local getFIntAppChatBehaviorCollectionEnabledPercentage = require(AppChat.Flags.getFIntAppChatBehaviorCollectionEnabledPercentage)
local FFlagAppChatOnConsoles = require(parent.SharedFlags).FFlagAppChatOnConsoles
local defineFastFlag = game:DefineFastFlag("AppChatUseTextBoxTextOnSend", false)

local ChatInputBarDeprecated = Roact.PureComponent:extend("ChatInputBarDeprecated")

local KeystrokeEvent = require(AppChat.Analytics.KeystrokeEvent)

ChatInputBarDeprecated.defaultProps = {
	userInputService = UserInputService,
	initialInputText = "",
	placeholderText = "Say something",
	inputBarDisabledText = "Chat Disabled",
	onDisabledInputBarActivated = function() end,
	sendButtonContainerSize = 45,
	LayoutOrder = 0,
	maxCharacterLength = MessageCharacterLimit,
	maxKeystrokeDataLength = 200,
	messageListRef = nil,
	onHeightChanged = function() end,
	onPositionChanged = function() end,
	onFocusLost = function() end,
	isDisabled = false,
	disabledEndTimestampDisplay = nil,
	moreMenuEnabled = false,
	onSendBtnClicked = nil,
	onSendChat = nil,

	onTextChanged = function() end,
	inputBoxRef = nil,
	inputBarRef = nil,

	eventLoggingFunc = default.logRobloxTelemetryEvent,
	textChangedFallback = false,
}

function ChatInputBarDeprecated:init()
	self.isMounted = false
	self.state = {
		inputText = self.props.initialInputText,
		showSendChat = false,
		chatBarWidth = 0,
		frameHeight = 0,
	}

	self.inputBoxRef = self.props.inputBoxRef or Roact.createRef()
	self.messageListRef = self.props.messageListRef
	self.inputBoxFocusLossKeyCodeRef = Roact.createRef()
	self.inputBoxFocusLossKeyCodeRef.current = Enum.KeyCode.None
	self.inputBarRef = self.props.inputBarRef or Roact.createRef()
	self.sendButtonRef = Roact.createRef()
	self.eventHandlerRegistration = nil

	self.textChangedFallback = self.props.textChangedFallback or not UserInputService.KeyboardEnabled

	function self.heightOfFourLines(p, p2, x)
		return GetTextSize("A\nB\nC\nD", p2, p, Vector2.new(x, 10000)).Y
	end

	function self.isMoreMenuEnabled()
		return self.props.moreMenuEnabled
	end

	function self.calculateInputBoxHeight(inputText, p, p2: number, x)
		local y = GetTextSize(inputText, p2, p, Vector2.new(x, 10000)).Y
		local heightOfFourLines = self.heightOfFourLines(p, p2, x)

		local inputBoxHeight
		if self.isMoreMenuEnabled() then
			inputBoxHeight = p2 + math.min(y, heightOfFourLines)
		else
			inputBoxHeight = p2 + math.min(y, heightOfFourLines) + 16
		end

		if self.props.onHeightChanged then
			self.props.onHeightChanged(inputBoxHeight)
		end

		return inputBoxHeight
	end

	self.inputConnectionActive = false
	self.inputBeganConnection = nil
	self.inputEndedConnection = nil
	self.keyPressedData = {}
	self.eventTypeData = {}
	self.timestampData = {}
	self.shouldCollectKeystrokes = false
	local keystrokeCollectionEnabled = getAppFeaturePolicies().getKeystrokeCollectionEnabled()
	local fIntAppChatBehaviorCollectionEnabledPercentage = getFIntAppChatBehaviorCollectionEnabledPercentage()
	if fIntAppChatBehaviorCollectionEnabledPercentage > 0 and Players.LocalPlayer and keystrokeCollectionEnabled then
		self.shouldCollectKeystrokes = fIntAppChatBehaviorCollectionEnabledPercentage > Players.LocalPlayer.UserId % 100
	end

	function self.onTextChanged(inputText, p, p2, p3)
		if not self.isMounted then
			return
		end

		local showSendChat = false
		if inputText and isMessageValid(inputText, self.props.maxCharacterLength) then
			showSendChat = true
		end

		local frameHeight = self.calculateInputBoxHeight(inputText, p, p2, p3)

		self:setState({
			inputText = inputText,
			showSendChat = showSendChat,
			frameHeight = frameHeight,
		})

		self.props.onTextChanged(inputText)

		if self.shouldCollectKeystrokes and self.textChangedFallback then
			self:recordTextChange(inputText)
		end
	end

	function self.onInputBeganEvent(input)
		if
			self.shouldCollectKeystrokes
			and not self.textChangedFallback
			and input.UserInputType == Enum.UserInputType.Keyboard
		then
			self:recordKeystroke(true, input.KeyCode)
		end

		if isKeyCodePressed({ input }, Enum.KeyCode.Return, Enum.KeyCode.KeypadEnter) and not isKeyCodePressed(
			self.props.userInputService:GetKeysPressed(),
			Enum.KeyCode.LeftShift,
			Enum.KeyCode.RightShift
		) then
			self.onSendActivated()
		end
	end

	function self.onInputEndedEvent(input)
		if
			self.shouldCollectKeystrokes
			and not self.textChangedFallback
			and input.UserInputType == Enum.UserInputType.Keyboard
		then
			self:recordKeystroke(false, input.KeyCode)
		end
	end

	function self.focusChanged(flag)
		if flag and not self.inputConnectionActive then
			self.inputBeganConnection = self.props.userInputService.InputBegan:Connect(self.onInputBeganEvent)
			self.inputEndedConnection = self.props.userInputService.InputEnded:Connect(self.onInputEndedEvent)
			self.inputConnectionActive = true
		elseif not flag and self.inputConnectionActive then
			self:disconnectInputConnection()
			self.props.onFocusLost()
		end
	end

	function self.onSendActivated()
		local text
		if defineFastFlag then
			text = if self.inputBoxRef.current then self.inputBoxRef.current.Text else ""
		else
			text = self.state.inputText
		end

		local v
		if defineFastFlag then
			v = text and isMessageValid(text, self.props.maxCharacterLength)
		else
			v = self.state.showSendChat
		end
		local trimmed = Text.Trim(text)
		local v2 = SendButtonClickActionResult.None

		if v and isMessageValid(trimmed, self.props.maxCharacterLength) then
			self.inputBoxRef:getValue().Text = ""

			if
				self.focusNavigationService
				and self.focusNavigationService.focusedGuiObject:getValue() == self.sendButtonRef:getValue()
			then
				self.focusNavigationService:focusGuiObject(self.inputBarRef:getValue(), false)
			end

			local tenFootInterface = if FFlagAppChatOnConsoles then isTenFootInterface() else nil
			if FFlagAppChatOnConsoles and tenFootInterface then
				self.inputBoxRef.current:ReleaseFocus()
			end

			self:setState({
				inputText = "",
				showSendChat = false,
			})

			if self.props.onSendChat then
				if trimmed == "/shrug" then
					self.props.onSendChat("¯\\_(ツ)_/¯")
				else
					self.props.onSendChat(trimmed)
				end
				v2 = SendButtonClickActionResult.WillSend
			end

			local listRef = self.messageListRef and self.messageListRef.current and self.messageListRef.current._listRef
			if listRef then
				listRef:scrollToOffset({ offset = 0 })
			end
		elseif v then
			v2 = SendButtonClickActionResult.MessageInvalid
		else
			v2 = SendButtonClickActionResult.ButtonInactive
		end

		if self.props.onSendBtnClicked then
			self.props.onSendBtnClicked(v2)
		end

		if self.shouldCollectKeystrokes then
			self:sendKeystrokeEvent("UASendPressed")
		end
	end

	function self.chatBoxSizeChanged(guiObject, inputText, font, p)
		local frameHeight = self.calculateInputBoxHeight(inputText, font, p, guiObject.AbsoluteSize.X)
		self:setState({
			chatBarWidth = guiObject.AbsoluteSize.X,
			frameHeight = frameHeight,
		})
	end

	function self.onDisabledInputBarActivated()
		self.props.onDisabledInputBarActivated()
	end

	function self.focusChatInputBox()
		if self.inputBoxRef and self.inputBoxRef.current then
			self.inputBoxRef.current:CaptureFocus()
		end
	end

	function self.focusNavigationEventHandler(object)
		if object.eventData and self.inputBoxFocusLossKeyCodeRef.current == object.eventData.KeyCode then
			object:cancel()
			self.inputBoxFocusLossKeyCodeRef.current = Enum.KeyCode.None
		end
	end
end

function ChatInputBarDeprecated:render()
	local isDisabled = self.props.isDisabled
	return Roact.createElement(ReactFocusNavigation.FocusNavigationContext.Consumer, {
		render = function(focusNavigationService)
			self.focusNavigationService = focusNavigationService
			return self:renderContent(isDisabled)
		end,
	})
end

function ChatInputBarDeprecated:renderContent(isDisabled)
	return withStyle(function(data)
		return withChatPagePadding(function(p)
			return withSelectionCursorProvider(function(callback)
				local font = data.Font
				local bodyLargeFont = data.Tokens.Typography.BodyLarge.Font
				local product = font.BaseSize * font.Body.RelativeSize

				local isVRAppBuild = if FFlagAppChatOnConsoles then IsVRAppBuild() or isTenFootInterface() else nil

				local yOffset = self.state.frameHeight
				if yOffset == 0 then
					yOffset = self.calculateInputBoxHeight(
						self.state.inputText,
						bodyLargeFont,
						product,
						self.state.chatBarWidth
					)
				end

				local udim = UDim.new(0, math.max(p.right - 6, 0))
				if isDisabled then
					udim = UDim.new(0, p.right)
				end

				return Roact.createElement("Frame", {
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					LayoutOrder = self.props.LayoutOrder,
					Size = UDim2.new(1, 0, 0, yOffset),

					[Roact.Change.AbsolutePosition] = self.props.onPositionChanged,
				}, {
					layout = Roact.createElement("UIListLayout", {
						VerticalAlignment = Enum.VerticalAlignment.Center,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					flex = if self.isMoreMenuEnabled()
						then Roact.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill })
						else nil,

					padding = if self.isMoreMenuEnabled()
						then nil
						else Roact.createElement("UIPadding", {
							PaddingLeft = UDim.new(0, p.left),
							PaddingRight = udim,
							PaddingBottom = UDim.new(0, 13),
							PaddingTop = UDim.new(0, 8),
						}),

					inputBorder = Roact.createElement(ImageSetLabel, {
						Size = UDim2.new(
							1,
							if isDisabled then 0 else -self.props.sendButtonContainerSize,
							1,
							0
						),
						BackgroundTransparency = 1,
						LayoutOrder = 1,
						Image = Images["component_assets/circle_21_stroke_1"],
						ImageColor3 = if self.props.isDisabled
							then data.Tokens.Color.System.Alert.Color3
							else data.Theme.Divider.Color,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(8, 8, 9, 9),
					}, {
						inputImage = Roact.createElement(Interactable, {
							Name = "inputBar",
							SelectionImageObject = callback(CursorKind.RoundedRectNoInset),
							Size = UDim2.new(1, 0, 1, 0),
							BackgroundTransparency = 1,
							LayoutOrder = 1,
							Selectable = true,
							NextSelectionRight = self.sendButtonRef,
							onActivated = self.focusChatInputBox,
							[Roact.Ref] = self.inputBarRef,
						}, {
							Roact.createElement(ImageSetLabel, {
								Size = UDim2.new(1, 0, 1, 0),
								BackgroundTransparency = 1,
								LayoutOrder = 1,
								Image = Images["component_assets/circle_21"],
								ImageColor3 = data.Theme.UIMuted.Color,
								ImageTransparency = data.Theme.UIMuted.Transparency,
								ScaleType = Enum.ScaleType.Slice,
								SliceCenter = Rect.new(8, 8, 9, 9),
							}, {
								padding = Roact.createElement("UIPadding", {
									PaddingTop = if self.isMoreMenuEnabled() then nil else UDim.new(0, product / 2.5),
									PaddingLeft = UDim.new(0.02, 0),
									PaddingRight = UDim.new(0.02, 0),
								}),

								inputBox = if isDisabled
									then Roact.createElement(ChatInputBoxDisabled, {
										bodyText = self.props.inputBarDisabledText,
										contentSize = product,
										endTimestamp = self.props.disabledEndTimestampDisplay,
										font = bodyLargeFont,
										onActivated = self.onDisabledInputBarActivated,
									})
									else Roact.createElement(CallbackInputBox, {
										initialInputText = self.props.initialInputText,
										inputTextFont = bodyLargeFont,
										inputTextColor3 = data.Theme.TextEmphasis.Color,
										inputTextSize = product,
										inputTextXAlignment = Enum.TextXAlignment.Left,

										inputTextYAlignment = if self.isMoreMenuEnabled()
											then Enum.TextYAlignment.Center
											else Enum.TextYAlignment.Top,

										placeholderText = self.props.placeholderText,
										placeholderTextColor3 = data.Theme.TextMuted.Color,
										placeholderTextTransparency = data.Theme.TextMuted.Transparency,

										clipsDescendants = false,
										multiLine = not IsVRAppBuild(),
										manualFocusRelease = true,
										textWrapped = true,
										focusChangedCallback = self.focusChanged,

										clearButtonDisabled = true,
										clearButtonSize = 0,

										textChangedCallback = function(p)
											self.onTextChanged(p, bodyLargeFont, product, self.state.chatBarWidth)
										end,
										[Roact.Change.AbsoluteSize] = function(p)
											self.chatBoxSizeChanged(p, self.state.inputText, bodyLargeFont, product)
										end,
										inputBoxRef = self.inputBoxRef,
										returnPressedFromOnScreenKeyboardCallback = if FFlagAppChatOnConsoles
											then (if isVRAppBuild then self.onSendActivated else nil)
											elseif IsVRAppBuild() then self.onSendActivated
											else nil,
									}),
							}),
						}),
					}),
					sendButton = if not isDisabled
						then withSelectionCursorProvider(function(callback)
							return Roact.createElement("TextButton", {
								Name = "sendButton",
								Size = UDim2.new(0, self.props.sendButtonContainerSize, 1, 0),
								LayoutOrder = 2,
								BackgroundTransparency = 1,
								Text = "",
								SelectionImageObject = callback(CursorKind.RoundedRectNoInset),
								Selectable = true,
								NextSelectionLeft = self.inputBarRef,
								[Roact.Event.Activated] = self.onSendActivated,
								[Roact.Ref] = self.sendButtonRef,
							}, {
								layout = Roact.createElement("UIListLayout", {
									VerticalAlignment = Enum.VerticalAlignment.Center,
									HorizontalAlignment = Enum.HorizontalAlignment.Right,
								}),

								sendIcon = Roact.createElement(ImageSetLabel, {
									Size = UDim2.new(0, IconSize.Regular, 0, IconSize.Regular),
									BackgroundTransparency = 1,
									ImageColor3 = if self.state.showSendChat
										then data.Tokens.Color.Content.Emphasis.Color3
										else data.Tokens.Color.Content.Default.Color3,
									ImageTransparency = if self.state.showSendChat then 0 else 0.5,
									Image = Images["icons/actions/send"],
								}),
							})
						end)
						else nil,
				})
			end)
		end)
	end)
end

function ChatInputBarDeprecated:didMount()
	self.isMounted = true
	if self.inputBoxRef and self.inputBoxRef.current then
		self.inputBoxRef.current.Selectable = false
		self.focusLostConnection = self.inputBoxRef.current.FocusLost:Connect(
			function(_: boolean, inputObject)
				self.inputBoxFocusLossKeyCodeRef.current =
					if inputObject then inputObject.KeyCode else Enum.KeyCode.None
			end
		)
	end

	if self.focusNavigationService and self.inputBarRef.current then
		self.eventHandlerRegistration = self.focusNavigationService:registerEventHandler(
			self.inputBarRef.current,
			FocusNavigationEventNameEnum.NavigateBack,
			self.focusNavigationEventHandler
		)
	end
end

function ChatInputBarDeprecated:willUnmount()
	self.isMounted = false

	if self.inputConnectionActive then
		self:disconnectInputConnection()
	end

	if self.props.onHeightChanged then
		self.props.onHeightChanged(0)
	end

	if self.focusLostConnection then
		self.focusLostConnection:Disconnect()
	end

	if self.eventHandlerRegistration then
		self.eventHandlerRegistration:Disconnect()
	end
end

function ChatInputBarDeprecated:recordKeystroke(flag, keyCode)
	if flag then
		table.insert(self.keyPressedData, keyCode.Name)
		table.insert(self.eventTypeData, 0)
		table.insert(self.timestampData, DateTime.now().UnixTimestampMillis)
	elseif keyCode ~= Enum.KeyCode.Return and keyCode ~= Enum.KeyCode.KeypadEnter or #self.keyPressedData ~= 0 then
		table.insert(self.keyPressedData, keyCode.Name)
		table.insert(self.eventTypeData, 1)
		table.insert(self.timestampData, DateTime.now().UnixTimestampMillis)
	end

	if #self.keyPressedData >= self.props.maxKeystrokeDataLength then
		self:sendKeystrokeEvent("UAMaxLengthReached")
	end
end

function ChatInputBarDeprecated:recordTextChange(inputText)
	table.insert(self.keyPressedData, inputText:sub(-1))
	table.insert(self.timestampData, DateTime.now().UnixTimestampMillis)

	if #self.keyPressedData >= self.props.maxKeystrokeDataLength then
		self:sendKeystrokeEvent("UAMaxLengthReached")
	end
end

function ChatInputBarDeprecated:sendKeystrokeEvent(chatContext)
	if #self.keyPressedData >= 0 then
		self.props.eventLoggingFunc(default, KeystrokeEvent, {}, {
			chatContext = chatContext,
			keyPressedData = table.concat(self.keyPressedData, ","),
			eventTypeData = table.concat(self.eventTypeData, ","),
			timestampData = table.concat(self.timestampData, ","),
		})
		self.keyPressedData = {}
		self.eventTypeData = {}
		self.timestampData = {}
	end
end

function ChatInputBarDeprecated:disconnectInputConnection()
	if self.inputBeganConnection then
		self.inputBeganConnection:Disconnect()
		self.inputBeganConnection = nil
	end
	if self.inputEndedConnection then
		self.inputEndedConnection:Disconnect()
		self.inputEndedConnection = nil
	end
	self.inputConnectionActive = false
end

return ChatInputBarDeprecated