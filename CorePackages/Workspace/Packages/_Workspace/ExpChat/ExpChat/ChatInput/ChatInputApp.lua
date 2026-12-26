local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local GetTransparencyStore = require(ExpChat.Stores.GetTransparencyStore)
local Localization = require(ExpChat.Localization)
local LocalizationService = game:GetService("LocalizationService")

local parent = ExpChat.Parent
local ExpChatShared = require(parent.ExpChatShared)
local Roact = require(parent.Roact)
local React = require(parent.React)
local RoactRodux = require(parent.RoactRodux)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local tutils = require(parent.tutils)
local Config = require(ExpChat.Config)
local InputType = require(parent.InputType)
local getInputGroup = require(parent.InputType).getInputGroup
local SharedFlags = require(parent.SharedFlags)

local FocusChatHotKeyActivated = require(ExpChat.Actions.FocusChatHotKeyActivated)
local AutocompleteDropdownActivated = require(ExpChat.Actions.AutocompleteDropdownActivated)
local AutocompleteDropdownResultsChanged = require(ExpChat.Actions.AutocompleteDropdownResultsChanged)
local AutocompleteDropdownSelectionChanged = require(ExpChat.Actions.AutocompleteDropdownSelectionChanged)
local AutocompleteDropdownTypeChanged = require(ExpChat.Actions.AutocompleteDropdownTypeChanged)
local AutocompleteDropdownDeactivated = require(ExpChat.Actions.AutocompleteDropdownDeactivated)
local defineFastFlag = game:DefineFastFlag("MemoizeChatInputApp", false)

local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls
local FFlagLuaSupportMicroGamepadPreferredInput = SharedFlags.FFlagLuaSupportMicroGamepadPreferredInput
local FFlagExpChatUseChannelTabsStore = SharedFlags.FFlagExpChatUseChannelTabsStore
local GetFFlagTextChatEnableUniverseChatTabs = ExpChatShared.Flags.GetFFlagTextChatEnableUniverseChatTabs

local GetChannelTabsStore = if FFlagExpChatUseChannelTabsStore then require(ExpChat.Stores.GetChannelTabsStore) else nil

local Flags = ExpChat.Flags
local getFFlagUnreduxLastInputTypeChanged = require(Flags.getFFlagUnreduxLastInputTypeChanged)
local FFlagExpChatDictationFadeOverride = require(Flags.FFlagExpChatDictationFadeOverride)
local FFlagExpChatContinuousDictationIdleFade = require(Flags.FFlagExpChatContinuousDictationIdleFade)

local selectSelectedTabName = require(ExpChat.selectSelectedTabName)

local ui = script.Parent.UI
local ChatInputBar = require(ui.ChatInputBar)
local DictationState = require(ui.ChatInputBar.Dictation.DictationState)

local Localization2 = require(parent.InExperienceLocales).Localization
local Cryo = require(parent.Cryo)

local ChatInputBarApp = (if getFFlagUnreduxLastInputTypeChanged() then Roact.PureComponent else Roact.Component):extend(
	"ChatInputBarApp"
)
ChatInputBarApp.defaultProps = {
	addTopPadding = true,
	LayoutOrder = 1,
	onSendChat = nil,
	transparencyValue = Roact.createBinding(0.3),
}

if getFFlagUnreduxLastInputTypeChanged() then
	function ChatInputBarApp:init()
		self:setState({
			isUsingTouch = UserInputService.TouchEnabled,
			isUsingGamepad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
				or FFlagLuaSupportMicroGamepadPreferredInput
					and UserInputService.PreferredInput == Enum.PreferredInput.MicroGamepad,
		})

		self.connection = UserInputService.LastInputTypeChanged:Connect(function(lastInputType)
			local inputGroup = getInputGroup(lastInputType)

			self:setState({
				isUsingTouch = inputGroup == InputType.InputTypeConstants.Touch,
				isUsingGamepad = inputGroup == InputType.InputTypeConstants.Gamepad,
			})
		end)
	end

	function ChatInputBarApp:getPlaceholderText()
		if self.state.isUsingGamepad then
			return self.props.placeholderGamepadText
		elseif self.state.isUsingTouch then
			return self.props.placeholderTouchText
		end
		return self.props.placeholderKeyboardText
	end

	function ChatInputBarApp:willUnmount()
		if self.connection then
			self.connection:Disconnect()
		end
	end
else
	function ChatInputBarApp:getPlaceholderText()
		if self.props.isUsingGamepad then
			return self.props.placeholderGamepadText
		elseif self.props.isUsingTouch then
			return self.props.placeholderTouchText
		end
		return self.props.placeholderKeyboardText
	end
end

function ChatInputBarApp:render()
	return React.createElement(ChatInputBar, {
		userInputService = UserInputService,
		contextActionService = game:GetService("ContextActionService"),
		messageCharacterLimit = Config.MessageCharacterLimit,
		sendButtonContainerWidth = 30,
		addTopPadding = self.props.addTopPadding,
		LayoutOrder = self.props.LayoutOrder,
		placeholderText = self:getPlaceholderText(),
		disabledChatPlaceholderText = self.props.disabledChatPlaceholderText,
		size = UDim2.fromScale(1, 0),
		chatIntervention = self.props.chatIntervention,
		onSendChat = self.props.onSendChat,
		onSendGlobalChat = self.props.onSendGlobalChat,
		transparencyValue = self.props.transparencyValue,
		canLocalUserChat = self.props.canLocalUserChat,
		targetTextChannel = self.props.targetTextChannel,
		localTeam = self.props.localTeam,
		localPlayer = self.props.localPlayer,
		defaultSystemTextChannel = self.props.defaultSystemTextChannel,
		shouldFocusChatInputBar = self.props.shouldFocusChatInputBar,
		resetTargetChannel = self.props.resetTargetChannel,
		focusChatHotKeyActivated = self.props.focusChatHotKeyActivated,
		devDefinedFocusKeyCode = self.props.devDefinedFocusKeyCode,
		visible = self.props.visible,
		onFocus = self.props.onFocus,
		onUnfocus = self.props.onUnfocus,
		onHovered = self.props.onHovered,
		onUnhovered = self.props.onUnhovered,
		onAbsoluteSizeChanged = self.props.onAbsoluteSizeChanged,
		onAbsolutePositionChanged = self.props.onAbsolutePositionChanged,
		chatWindowSettings = self.props.chatWindowSettings,
		chatInputBarSettings = self.props.chatInputBarSettings,
		isChatHotkeyEnabled = self.props.isChatHotkeyEnabled,
		autocompleteDropdownReducer = self.props.autocompleteDropdownReducer,
		autocompleteDropdownActivated = self.props.autocompleteDropdownActivated,
		autocompleteDropdownResultsChanged = self.props.autocompleteDropdownResultsChanged,
		autocompleteDropdownSelectionChanged = self.props.autocompleteDropdownSelectionChanged,
		autocompleteDropdownTypeChanged = self.props.autocompleteDropdownTypeChanged,
		autocompleteDropdownDeactivated = self.props.autocompleteDropdownDeactivated,
		autocompleteEnabled = self.props.autocompleteEnabled,
		isChannelBarVisible = self.props.isChannelBarVisible,
		isGlobalChatTabActive = self.props.isGlobalChatTabActive,
		developerChannelTabsEnabled = self.props.developerChannelTabsEnabled,
		onDictationActivityChanged = self.props.onDictationActivityChanged,
		onDictationStateChanged = self.props.onDictationStateChanged,
	})
end

local result = RoactRodux.connect(function(data)
	local isRBXGlobal
	local channelTabsConfigurationEnabled
	if not FFlagExpChatUseChannelTabsStore then
		local channelTabs = data.ChannelTabs
		isRBXGlobal = GetFFlagTextChatEnableUniverseChatTabs() and selectSelectedTabName(data) == "RBXGlobal"
		if GetFFlagTextChatEnableUniverseChatTabs() and channelTabs then
			channelTabsConfigurationEnabled = channelTabs.channelTabsConfigurationEnabled
		else
			channelTabsConfigurationEnabled = false
		end
	end
	return {
		targetTextChannel = data.TextChannels.targetTextChannel,
		localPlayer = Players.LocalPlayer,
		localTeam = data.LocalTeam,
		isUsingTouch = if not getFFlagUnreduxLastInputTypeChanged() then data.isUsingTouch else nil,
		isUsingGamepad = if not getFFlagUnreduxLastInputTypeChanged() then data.isUsingGamepad else nil,
		devDefinedFocusKeyCode = data.ChatLayout.ChatInputBarSettings.KeyboardKeyCode,
		defaultSystemTextChannel = data.TextChannels.allTextChannels.RBXSystem,
		shouldFocusChatInputBar = data.shouldFocusChatInputBar,
		chatInputBarSettings = data.ChatLayout.ChatInputBarSettings,
		chatIntervention = data.ChatIntervention,
		isChatHotkeyEnabled = data.ChatVisibility.isChatHotkeyEnabled.value,
		autocompleteDropdownReducer = data.AutocompleteDropdown,
		autocompleteEnabled = data.ChatLayout.ChatInputBarSettings.AutocompleteEnabled,
		isGlobalChatTabActive = isRBXGlobal,
		developerChannelTabsEnabled = channelTabsConfigurationEnabled,
	}
end, function(callback)
	local transparencyStore = GetTransparencyStore(false)
	local v = FFlagExpChatDictationFadeOverride and FFlagExpChatContinuousDictationIdleFade

	local function setDictationHold(isRecording: boolean) -- 1 equivalent call inferred from this helper
		if isRecording then
			transparencyStore.setDictationActive()
		else
			transparencyStore.clearDictationActive()
		end
	end

	return {
		focusChatHotKeyActivated = function()
			return callback(FocusChatHotKeyActivated())
		end,

		onFocus = function()
			return transparencyStore.setTextboxFocus()
		end,

		onUnfocus = function()
			return transparencyStore.clearTextboxFocus()
		end,

		onHovered = function()
			return transparencyStore.resetAllTransparency()
		end,

		onUnhovered = function()
			return transparencyStore.resetAllTransparency()
		end,

		onDictationActivityChanged = if FFlagExpChatDictationFadeOverride and not v then setDictationHold else nil,

		onDictationStateChanged = if v
			then function(p)
				setDictationHold(p == DictationState.Recording or p == DictationState.Transcribing) -- inferred equivalent call
			end
			else nil,

		autocompleteDropdownActivated = function(p)
			return callback(AutocompleteDropdownActivated(p))
		end,

		autocompleteDropdownResultsChanged = function(a, b)
			return callback(AutocompleteDropdownResultsChanged(a, b))
		end,

		autocompleteDropdownSelectionChanged = function(p)
			return callback(AutocompleteDropdownSelectionChanged(p))
		end,

		autocompleteDropdownTypeChanged = function(p)
			return callback(AutocompleteDropdownTypeChanged(p))
		end,

		autocompleteDropdownDeactivated = function()
			return callback(AutocompleteDropdownDeactivated())
		end,
	}
end)(Localization.connect(function(p)
	return {
		placeholderKeyboardText = {
			"CoreScripts.TextChat.InputBar.Hint.MouseKeyboard",
			{ KEY = UserInputService:GetStringForKeyCode(p.devDefinedFocusKeyCode) },
		},
		placeholderTouchText = "CoreScripts.TextChat.InputBar.Hint.Touch",
		disabledChatPlaceholderText = "CoreScripts.TextChat.InputBar.Hint.PrivacySettingsDisabled",
	}
end)(ChatInputBarApp))

local function ResultComponentWithSignals(p)
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local channelTabsState = GetChannelTabsStore(false).getChannelTabsState(p)
			return {
				developerChannelTabsEnabled = if GetFFlagTextChatEnableUniverseChatTabs()
					then channelTabsState.channelTabsConfigurationEnabled
					else false,

				isGlobalChatTabActive = GetFFlagTextChatEnableUniverseChatTabs()
					and channelTabsState.selectedTabName == "RBXGlobal",
			}
		end, tutils.deepEqual)
	end, {})
	local signalState = SignalsReact.useSignalState(computed)
	return React.createElement(result, Cryo.Dictionary.union(p, signalState))
end

local v = if FFlagExpChatUseChannelTabsStore then ResultComponentWithSignals else result

local function fn(p)
	local localization = Localization2.new(LocalizationService.RobloxLocaleId)

	local placeholderGamepadText
	if FFlagEnableConsoleExpControls then
		placeholderGamepadText = localization:Format("CoreScripts.TextChat.InputBar.Hint.GamepadConnected", {
			CONFIRM_KEY = localization:Format("CoreScripts.TextChat.InputBar.Hint.GamepadConnectedConfirm"),
		})
	else
		placeholderGamepadText = localization:Format("CoreScripts.TextChat.InputBar.Hint.Gamepad", {
			CHAT_BUTTON = localization:Format("CoreScripts.TopBar.Chat"),
		})
	end

	local joined = Cryo.Dictionary.join(p, { placeholderGamepadText = placeholderGamepadText })

	return React.createElement(v, joined)
end

return if defineFastFlag then React.memo(fn) else fn