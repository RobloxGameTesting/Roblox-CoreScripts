local Package = script.Parent.Parent

local React = require(Package.React)
local ReactUtils = require(Package.ReactUtils)
local Foundation = require(Package.Foundation)
local Responsive = require(Package.Responsive)
local ReactFocusNavigation = require(Package.ReactFocusNavigation)
local FocusNavigationUtils = require(Package.FocusNavigationUtils)
local InputHandlers = require(Package.InputHandlers)
local Signals = require(Package.Signals)
local ChatUIPrimitives = require(Package.ChatUIPrimitives)
local TextChatWindowInputBarHost = require(script.Parent.TextChatWindowInputBarHost)
local ChatWindowTopBanner = require(script.Parent.ChatWindowTopBanner)
local MessageListArea = require(script.Parent.MessageListArea)
local Message = require(script.Parent.Message)
local themeFromBackgroundColor = require(script.Parent.themeFromBackgroundColor)
local useChatWindowEntryHandoff = require(script.Parent.useChatWindowEntryHandoff)
local SelectionInputs = require(script.Parent.FocusNavigation.SelectionInputs)
local FFlagExpChatExpressionTrayReducedMotion = ChatUIPrimitives.Flags.FFlagExpChatExpressionTrayReducedMotion
local defineFastFlag = game:DefineFastFlag("ExpChatTCWAllowKeyboardNav", false)
local FFlagExpChatTCWMemoizeChatWindowBody = require(script.Parent.Flags.FFlagExpChatTCWMemoizeChatWindowBody)
local FFlagExpChatMessageListInlineMetrics = ChatUIPrimitives.Flags.FFlagExpChatMessageListInlineMetrics

local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local FocusNavigableSurfaceRegistry = FocusNavigationUtils.FocusNavigableSurfaceRegistry
local Provider = FocusNavigableSurfaceRegistry.Provider
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useFocusRoot = FocusNavigationUtils.useFocusRoot

local createNextOrder = ReactUtils.createNextOrder

local focusNavigationService = ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)

local navigateBacks = {}
if defineFastFlag then
	for _, v in SelectionInputs.Back do
		if v.EnumType == Enum.KeyCode then
			navigateBacks[v] = FocusNavigationEventNameEnum.NavigateBack
		end
	end
else
	navigateBacks[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack
end

local v = {}

local stops = {
	SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
	SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
	SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
	SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
}

local function ChatWindowBody(props)
	local nextOrder = createNextOrder()

	return React.createElement(Foundation.View, {
		Size = props.Size or UDim2.fromScale(1, 1),
		ref = props.focusRootRef,
		selectionGroup = if props.focusNavEnabled then stops else nil,
	}, {
		chatView = React.createElement(
			Foundation.View,
			{ tag = "col fill size-full clip" },
			{
				messageList = React.createElement(Foundation.View, {
					tag = "fill size-full-0",
					LayoutOrder = nextOrder(),
				}, {
					content = React.createElement(MessageListArea, {
						channelState = props.channelState,
						messagesSignal = props.messagesSignal,
						fontFace = props.fontFace,
						windowName = props.windowName,
						selectableRows = props.focusNavEnabled,
						selectionCursor = props.selectionCursor,
						onLatestUsernameChanged = props.onLatestUsernameChanged,
						showAvatars = if FFlagExpChatMessageListInlineMetrics then props.showAvatars else nil,
					}),
				}),

				inputBar = React.createElement(Foundation.View, {
					tag = "size-full-0 auto-y padding-small",
					LayoutOrder = nextOrder(),
				}, {
					host = React.createElement(TextChatWindowInputBarHost, {
						targetChannel = props.targetChannel,
						canLocalUserChat = props.canLocalUserChat,
						localUserId = props.localUserId,
						fontFace = props.fontFace,
						textBoxRef = props.inputTextBoxRef,
						focusNavEnabled = props.focusNavEnabled,
						selectionCursor = props.selectionCursor,
						onExpressionTrayOpenChanged = props.setExpressionTrayOpen,
					}),
				}),
			}
		),

		topBanner = React.createElement(ChatWindowTopBanner, {
			ZIndex = 2,
			messagesSignal = props.messagesSignal,
			targetChannel = props.targetChannel,
			focusNavEnabled = props.focusNavEnabled,
			onOpenChanged = props.setReportMenuOpen,
		}),
	})
end

local v2 = if FFlagExpChatTCWMemoizeChatWindowBody then React.memo(ChatWindowBody) else ChatWindowBody

local function ChatAppFocusNav(props)
	local ref = React.useRef(nil)
	local isDirectional = Responsive.usePreferredInput() == Responsive.Input.Directional

	local hasWindowInstance
	if defineFastFlag then
		hasWindowInstance = props.windowInstance ~= nil
	else
		hasWindowInstance = isDirectional and props.windowInstance ~= nil
	end
	local selectionCursor = Foundation.Hooks.useCursor(Foundation.Enums.CursorType.RoundedRect)

	local reportMenuOpen, setReportMenuOpen = React.useState(false)
	local expressionTrayOpen, setExpressionTrayOpen = React.useState(false)

	local windowInstance = props.windowInstance

	local callback = React.useCallback(function()
		GuiService.SelectedCoreObject = nil
		if windowInstance and windowInstance:IsDescendantOf(game) then
			GuiService.SelectedObject = windowInstance
		end
	end, { windowInstance })

	local setSelection = ReactFocusNavigation.useFocusGuiObject()
	local eventHandlers = React.useMemo(function()
		local byNavigateBack = {}
		byNavigateBack[FocusNavigationEventNameEnum.NavigateBack] = {
			handler = InputHandlers.onRelease(function(object)
				if UserInputService:GetFocusedTextBox() ~= nil then
					return
				end
				callback()
				object:cancel()
			end),
		}
		return byNavigateBack
	end, { callback })
	local focusRootRef = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isAutoFocusRoot = false,
		shouldRestoreFocus = false,

		eventMap = if reportMenuOpen or expressionTrayOpen then v else navigateBacks,
		eventHandlers = eventHandlers,
	})

	useChatWindowEntryHandoff({
		enabled = hasWindowInstance,
		windowInstance = props.windowInstance,
		focusTargetRef = ref,
		setSelection = setSelection,
	})

	local ref2 = React.useRef(nil)
	local onLatestUsernameChanged = React.useCallback(function(p)
		local current = ref.current
		local refCurrent = ref2.current
		if refCurrent ~= nil and refCurrent ~= p then
			refCurrent.NextSelectionDown = nil
		end
		ref2.current = p
		if current == nil then
			return
		end
		current.NextSelectionUp = p
		if p ~= nil then
			p.NextSelectionDown = current
		end
	end, { ref })

	local clone = table.clone(props)
	clone.focusNavEnabled = hasWindowInstance
	clone.selectionCursor = selectionCursor
	clone.focusRootRef = focusRootRef
	clone.onLatestUsernameChanged = onLatestUsernameChanged
	clone.inputTextBoxRef = ref
	clone.setReportMenuOpen = setReportMenuOpen
	clone.setExpressionTrayOpen = setExpressionTrayOpen
	return React.createElement(v2, clone)
end

local function useReducedMotion()
	local state, setState = React.useState(UserGameSettings.ReducedMotion)
	React.useEffect(function()
		setState(UserGameSettings.ReducedMotion)
		local reducedMotionChangedConnection = UserGameSettings:GetPropertyChangedSignal("ReducedMotion")
			:Connect(function()
				setState(UserGameSettings.ReducedMotion)
			end)
		return function()
			reducedMotionChangedConnection:Disconnect()
		end
	end, {})
	return state
end

local function ChatApp(props)
	local colorMode
	if props.backgroundColor then
		colorMode = themeFromBackgroundColor(props.backgroundColor)
	else
		colorMode = Foundation.Enums.ColorMode.Dark
	end
	local reducedMotion = if FFlagExpChatExpressionTrayReducedMotion then useReducedMotion() else false

	local inner = React.createElement(
		ReactFocusNavigation.FocusNavigationContext.Provider,
		{ value = focusNavigationService },
		{
			registryProvider = React.createElement(Provider, nil, {
				inner = React.createElement(ChatAppFocusNav, props),
			}),
		}
	)

	return React.createElement(Foundation.FoundationProvider, {
		colorMode = colorMode,
		preferences = if FFlagExpChatExpressionTrayReducedMotion then { reducedMotion = reducedMotion } else nil,
	}, { inner = inner })
end

return ChatApp