local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local ExpChatShared = require(parent.ExpChatShared)
local FocusUtils = require(parent.Chrome).FocusUtils
local useFocusInputBar = require(parent.ChatUIPrimitives).Hooks.useFocusInputBar
local useInputBarTabNavigation = require(parent.ChatUIPrimitives).Hooks.useInputBarTabNavigation

local GetMessagesStore = require(ExpChat.Stores.GetMessagesStore)
local IXPServiceWrapper = require(parent.IxpServiceWrapper).IXPServiceWrapper
local GetChatTooltipStore = require(ExpChat.Stores.GetChatTooltipStore)

local UIBlox = require(parent.UIBlox)
local Promise = require(parent.Promise)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local List = require(parent.llama).List
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local useCursor = UIBlox.App.SelectionCursor.useCursor

local useInterpolatedClientSettings = require(ExpChat.ClientSettings.useInterpolatedClientSettings)
local Config = require(ExpChat.Config)
local GetFocusNavigationStore = require(ExpChat.Stores.GetFocusNavigationStore)
local GetPresetChatStore = require(ExpChat.Stores.GetPresetChatStore)
local result = ExpChatShared.Logger:new("ExpChat/" .. script.Name)
local autoCastCommand = ExpChatShared.Commands.autoCastCommand
local RBXWhisperCommand = ExpChatShared.Commands.Whisper.RBXWhisperCommand
local RBXTeamCommand = ExpChatShared.Commands.RBXTeamCommand

local Localization = require(ExpChat.Localization)
local getOtherDisplayNameInWhisperChannel = require(ExpChat.getOtherDisplayNameInWhisperChannel)

local ChannelChip = require(script.Parent.ChannelChip)

local AutocompleteText = require(ExpChat.Autocomplete.AutocompleteText)
local PresetEntryText = require(ExpChat.Autocomplete.PresetEntryText)
local PresetSearch = require(ExpChat.Autocomplete.PresetSearch)
local Constants = require(ExpChat.PresetChat.Constants)
local sendPreset = require(ExpChat.PresetChat.sendPreset)
local initializeEmojis = require(ExpChat.Autocomplete.Initializations.initializeEmojis)
local initializeCommands = require(ExpChat.Autocomplete.Initializations.initializeCommands)
local initializeGlobalCommands = require(ExpChat.Autocomplete.Initializations.initializeGlobalCommands)
local initialCommands = require(ExpChat.Autocomplete.Initializations.initialCommands)
local sortEmojiResultsCallback = require(ExpChat.Autocomplete.SortingCallbacks.sortEmojiResultsCallback)
local sortCommandResultsCallback = require(ExpChat.Autocomplete.SortingCallbacks.sortCommandResultsCallback)

local ChatInput = script:FindFirstAncestor("ChatInput")
local AutocompleteDropdown = require(ChatInput.UI.AutocompleteDropdown)

local ChatInputBarV2 = require(script.Parent.ChatInputBarV2)
local ChatInputBarV2Dictation = require(script.Parent.ChatInputBarV2Dictation)
local FFlagExpChatPresetChatEnabled = ExpChatShared.Flags.FFlagExpChatPresetChatEnabled

local FFlagExpChatPresetChatAutocompleteEnabled = require(ExpChat.Flags.FFlagExpChatPresetChatAutocompleteEnabled)

local FFlagExpChatReleaseFocusClosesAutocomplete = require(ExpChat.Flags.FFlagExpChatReleaseFocusClosesAutocomplete)

local FFlagExpChatPresetChatAutocompleteAnalyticsEnabled = require(ExpChat.Flags.FFlagExpChatPresetChatAutocompleteAnalyticsEnabled)
local FFlagExpChatEmojiDropdownShowAnalytics = require(ExpChat.Flags.FFlagExpChatEmojiDropdownShowAnalytics)

local FFlagExpChatEmojiDropdownDismissAnalytics = require(ExpChat.Flags.FFlagExpChatEmojiDropdownDismissAnalytics)
local FFlagExpChatUniverseChatPresetEnabled = require(ExpChat.Flags.FFlagExpChatUniverseChatPresetEnabled)
local FFlagExpChatUseUnifiedTooltipStore = ExpChatShared.Flags.FFlagExpChatUseUnifiedTooltipStore
local FFlagExpChatNewInputBar = require(ExpChat.Flags.FFlagExpChatNewInputBar)
local FFlagExpChatAutocompleteDropdownRedesign = require(ExpChat.Flags.FFlagExpChatAutocompleteDropdownRedesign)
local FFlagExpChatNewInputBarDictation = require(ExpChat.Flags.FFlagExpChatNewInputBarDictation)
local FFlagExpChatPresetChatGamepadEnabled = require(ExpChat.Flags.FFlagExpChatPresetChatGamepadEnabled)

local defineFastFlag = game:DefineFastFlag("ExpChatPresetChatIXPExposure", false)
local defineFastString = game:DefineFastString("ExpChatPresetChatIXPLayerName", "UniverseChat.PresetChat")

local defineFastFlag2 = game:DefineFastFlag("ExpChatDictationIXPExposure", false)
local defineFastString2 = game:DefineFastString("ExpChatDictationIXPLayerName", "UniverseChat.Dictation")

local defineFastFlag3 = game:DefineFastFlag("ExpChatPresetAutocompleteIxpEnabled", false)
local defineFastString3 = game:DefineFastString("ExpChatPresetAutocompleteIxpLayer", "")

local defineFastFlag4 = game:DefineFastFlag("ExpChatPresetAutocompleteSearchVariants", false)

local fFlagExpChatPresetChatSendEnabled = require(ExpChat.Flags.FFlagExpChatPresetAutocompleteIxpGated)
	and ExpChatShared.Flags.FFlagExpChatPresetChatSendEnabled

local defineFastFlag5 = game:DefineFastFlag("ExpChatMainInputBarClickAnalytics", false)
local FFlagExpChatFixDevTextBoxReset = require(ExpChat.Flags.FFlagExpChatFixDevTextBoxReset)

local getEnableChatInputBarConfigurationAutocompleteEnabled = require(ExpChat.Flags.getEnableChatInputBarConfigurationAutocompleteEnabled)

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls
local FFlagChromeChatGamepadSupportFix = SharedFlags.FFlagChromeChatGamepadSupportFix
local FFlagConsoleChatUseChromeFocusUtils = SharedFlags.FFlagConsoleChatUseChromeFocusUtils
local defineFastFlag6 = game:DefineFastFlag("ChatOptimizeCommandProcessing", false)
local defineFastFlag7 = game:DefineFastFlag("ExpChatDoNotSetCursorPosition", false)

local FFlagExpChatBackspaceExitsTargetChannelInGlobalTabs = require(ExpChat.Flags.FFlagExpChatBackspaceExitsTargetChannelInGlobalTabs)
local FFlagExpChatFixBackspaceNilTargetChannel = ExpChatShared.Flags.FFlagExpChatFixBackspaceNilTargetChannel
local FFlagExpChatChannelChipMaxWidth = require(ExpChat.Flags.FFlagExpChatChannelChipMaxWidth)
local GetFFlagTextChatEnableUniverseChatTabs = ExpChatShared.Flags.GetFFlagTextChatEnableUniverseChatTabs

local FFlagExpChatDictation = SharedFlags.FFlagExpChatDictation
local FFlagExpChatContinuousDictation = SharedFlags.FFlagExpChatContinuousDictation
local FFlagExpChatTabShortcutNav = SharedFlags.FFlagExpChatTabShortcutNav
local enabled = FFlagExpChatDictation or FFlagExpChatContinuousDictation

local DictationInputBar = require(script.Parent.Dictation.DictationInputBar)
local useSendTelemetry = require(script.Parent.Dictation.useSendTelemetry)
local usePresetAutocompleteAnalytics = require(script.Parent.usePresetAutocompleteAnalytics)

local ExpChatPresetChatAutocompleteExperimentation = require(parent.SocialExperiments).ExpChatPresetChatAutocompleteExperimentation

local ActionBindableEvent = ExpChatShared.ActionBindableEvent
local focusNavigationStore = GetFocusNavigationStore(false)
local v = ExpChatShared.Flags.FIntPresetChatCooldownLuaMs / 1000

local function setTransparency(p: number, transparencyValue) -- 8 equivalent calls inferred from this helper
	return transparencyValue:map(function(value: number)
		return p + value * (1 - p)
	end)
end

local autocompleteText
local autocompleteText2
local autocompleteText3
local child
local textChatServiceChild

local function onChatInputBarFocusLost(onSelectionLost, keybinds, onFocusLost)
	local list = { Enum.KeyCode.ButtonB }
	local v = keybinds or list
	local inputBeganConnection
	inputBeganConnection = UserInputService.InputBegan:Connect(function(input)
		local keyCode = if input then input.KeyCode else nil
		for _, v2 in v do
			if keyCode == v2 then
				GuiService:SetMenuIsOpen(false, "ExperienceChat")
				onFocusLost()
				if onSelectionLost then
					onSelectionLost()
				else
					GuiService.SelectedCoreObject = nil
				end

				if not inputBeganConnection then
					break
				end
				inputBeganConnection:Disconnect()
				inputBeganConnection = nil

				return
			end
		end
	end)

	return inputBeganConnection
end

local function useEffectChatInputBarFocus(ref, ref2, ref3, onFocused, onFocusLost)
	if FFlagConsoleChatUseChromeFocusUtils then
		React.useEffect(function()
			local byKeyCode = {}
			local inputBeganConnection

			local effect = Signals.createEffect(function(p)
				local chatInputBarFocused = focusNavigationStore.getChatInputBarFocused(p)

				local current = if ref2.current then ref2.current else ref.current

				local selectedCoreObject = current or ref3.current

				if not selectedCoreObject then
					return
				end

				if chatInputBarFocused then
					GuiService:SetMenuIsOpen(true, "ExperienceChat")
					onFocused()
					GuiService.SelectedCoreObject = selectedCoreObject

					if not inputBeganConnection then
						inputBeganConnection = UserInputService.InputBegan:Connect(function(input)
							if input and byKeyCode[input.KeyCode] then
								FocusUtils.FocusOnChrome(function()
									focusNavigationStore.unfocusChatInputBar()
								end, "chat")
							end
						end)
					end
				elseif GuiService.MenuIsOpen then
					GuiService:SetMenuIsOpen(false, "ExperienceChat")
					onFocusLost()
					if inputBeganConnection then
						inputBeganConnection:Disconnect()
						inputBeganConnection = nil
					end
				end
			end)

			return function()
				effect()

				if inputBeganConnection then
					inputBeganConnection:Disconnect()
					inputBeganConnection = nil
				end
			end
		end, {})
	elseif FFlagChromeChatGamepadSupportFix then
		React.useEffect(function()
			local connection
			local thread

			local function onEvent(data)
				local current = if ref2.current then ref2.current else ref.current

				if FFlagEnableConsoleExpControls and data.type == "ChatTopBarFocusSelect" and current then
					GuiService:SetMenuIsOpen(true, "ExperienceChat")
					onFocused()
					GuiService.SelectedCoreObject = current

					thread = task.delay(0, function()
						thread = nil
						if connection then
							connection:Disconnect()
						end
						connection = onChatInputBarFocusLost(data.onSelectionLost, data.keybinds, onFocusLost)
					end)
				end
			end

			local eventConnection = ActionBindableEvent.Event:Connect(onEvent)

			return function()
				eventConnection:disconnect()

				if thread then
					task.cancel(thread)
					thread = nil
				end
				if connection then
					connection:Disconnect()
					connection = nil
				end
			end
		end, { ref.current, ref2.current })
	end
end

local function ChatInputBar(props)
	local ref = React.useRef("")

	if FFlagExpChatUseUnifiedTooltipStore then
		local setIsChatInputBarVisible = GetChatTooltipStore(false).setIsChatInputBarVisible

		React.useEffect(function()
			if props.visible ~= nil then
				setIsChatInputBarVisible(props.visible)
			else
				setIsChatInputBarVisible(true)
			end
			return function()
				setIsChatInputBarVisible(false)
			end
		end, { props.visible, setIsChatInputBarVisible })
	end

	local inputText, setInputText = React.useState("")
	local state, setState = React.useState(0)
	local state2, setState2 = React.useState(0)

	local ref2 = if defineFastFlag5 then React.useRef(false) else nil

	local isFocused, setIsFocused = React.useState(false)
	local result2 = React.useState(true)
	local targetChannelWidth, setTargetChannelWidth = React.useBinding(0)
	local ref3 = React.useRef(false)
	local ref4 = React.useRef(nil)
	local ref5 = React.useRef(nil)

	local sendTelemetry = if enabled
		then useSendTelemetry({
			enabled = enabled,
			textBoxRef = ref4,
			customTextBoxRef = ref5,
		})
		else nil

	local ref6 = React.useRef(nil)
	local ref7 = React.useRef(nil)
	local ref8
	if FFlagExpChatEmojiDropdownDismissAnalytics then
		ref8 = React.useRef(nil)
	end
	local ref9 = React.useRef(nil)
	local ref10 = React.useRef(nil)
	local ref11 = React.useRef(false)
	local focusGuiObject = ReactFocusNavigation.useFocusGuiObject()

	local signalState = SignalsReact.useSignalState(focusNavigationStore.getChatInputBarFocused)

	local messagesStore = GetMessagesStore(false)
	local canLocalUserChatDerived = SignalsReact.useSignalState(messagesStore.getCanLocalUserChat)

	local signalState2 = if FFlagExpChatPresetChatEnabled
		then SignalsReact.useSignalState(GetPresetChatStore(false).getIsTrayOpen)
		else nil

	local signalState3
	if FFlagExpChatPresetChatEnabled then
		signalState3 = SignalsReact.useSignalState(GetPresetChatStore(false).getIsEnabled)
	end

	local ref12 = React.useRef(false)

	React.useEffect(function()
		ref5.current = props.chatInputBarSettings.TextBox
	end, { if props.chatInputBarSettings.TextBox ~= nil then props.chatInputBarSettings.TextBox else "nil" })

	local focus
	if FFlagExpChatTabShortcutNav then
		local ref13 = if props.chatInputBarSettings.TextBox ~= nil then ref5 else ref4
		focus = useFocusInputBar(ref13).focus
		useInputBarTabNavigation(ref13, props.userInputService)
	end

	React.useEffect(function()
		if not FFlagExpChatTabShortcutNav then
			return
		end
		return Signals.createEffect(function(p)
			local chatInputBarFocusRequestTime = focusNavigationStore.getChatInputBarFocusRequestTime(p)
			if chatInputBarFocusRequestTime == nil then
				return
			end
			if os.clock() - chatInputBarFocusRequestTime <= 5 then
				focus()
			end
			focusNavigationStore.clearChatInputBarFocusRequest()
		end)
	end, { focus })

	React.useEffect(function()
		if not props.autocompleteEnabled then
			return
		end
		local connections = {}
		local descendantAddedConnection = TextChatService.DescendantAdded:Connect(function(textChatCommand)
			if textChatCommand:IsA("TextChatCommand") and string.sub(textChatCommand.PrimaryAlias, 1, 1) == "/" then
				autocompleteText2 = AutocompleteText.new(initializeCommands)

				local autocompleteVisibleChangedConnection = textChatCommand:GetPropertyChangedSignal("AutocompleteVisible")
					:Connect(function()
						autocompleteText2 = AutocompleteText.new(initializeCommands)
					end)
				table.insert(connections, autocompleteVisibleChangedConnection)
			end
		end)

		local descendantRemovingConnection = TextChatService.DescendantRemoving:Connect(function(textChatCommand)
			if textChatCommand:IsA("TextChatCommand") and string.sub(textChatCommand.PrimaryAlias, 1, 1) == "/" then
				autocompleteText2 = AutocompleteText.new(initializeCommands)
			end
		end)

		if getEnableChatInputBarConfigurationAutocompleteEnabled() then
			autocompleteText2 = AutocompleteText.new(initializeCommands)
			autocompleteText = AutocompleteText.new(initializeEmojis)
			if GetFFlagTextChatEnableUniverseChatTabs() then
				autocompleteText3 = AutocompleteText.new(initializeGlobalCommands)
			end
			local instances = initialCommands()
			if instances then
				for _, instance in instances do
					local autocompleteVisibleChangedConnection = instance:GetPropertyChangedSignal("AutocompleteVisible")
						:Connect(function()
							autocompleteText2 = AutocompleteText.new(initializeCommands)
						end)
					table.insert(connections, autocompleteVisibleChangedConnection)
				end
			end
		end

		return function()
			if descendantRemovingConnection then
				descendantRemovingConnection:Disconnect()
			end
			descendantAddedConnection:Disconnect()
			for _, connection in ipairs(connections) do
				connection:Disconnect()
			end
			table.clear(connections)
		end
	end, {})

	local onSendActivated = React.useCallback(
		function()
			result:trace("onSendActivated with input text: '{}'", inputText)

			if not ref3.current or not canLocalUserChatDerived then
				result:debug(
					"onSendActivated could not send message. isMounted: {} canLocalUserChat: {}",
					tostring(ref3.current),
					canLocalUserChatDerived
				)
				return
			end

			if ref4.current or ref5.current then
				local text = if ref5.current then ref5.current.Text else ref4.current.Text

				local v = if sendTelemetry then sendTelemetry.consumeOnSend(text) else nil
				local chat
				if
					GetFFlagTextChatEnableUniverseChatTabs()
					and props.isGlobalChatTabActive
					and props.onSendGlobalChat
				then
					chat = props.onSendGlobalChat
				else
					chat = props.onSendChat
				end
				if chat and string.find(text, "%S") ~= nil then
					if FFlagExpChatDictation then
						chat(text, v, v ~= nil)
					else
						chat(text)
					end
				else
					result:debug(
						"onSendActivated could not send message. text: '{}' canLocalUserChat: {}",
						text,
						canLocalUserChatDerived
					)
				end

				if ref5.current then
					ref5.current.Text = ""
					ref5.current:ReleaseFocus()
				end
				if ref4.current then
					ref4.current.Text = ""
					ref4.current:ReleaseFocus()
				end
				setInputText("")

				if FFlagExpChatPresetChatGamepadEnabled then
					local current = ref5.current or ref4.current
					if current then
						GuiService.SelectedCoreObject = current
					end
				end

				if props.targetTextChannel and props.targetTextChannelDisplayName ~= "" then
					ref11.current = true
				end
			else
				result:debug("onSendActivated could not send message because textBoxRef.current was nil")
			end
		end,
		{
			inputText,
			ref5.current,
			canLocalUserChatDerived,
			props.canLocalUserChat,
			props.isGlobalChatTabActive,
			props.onSendChat or false,
			props.onSendGlobalChat or false,
			props.targetTextChannel or false,
			props.targetTextChannelDisplayName,
			if sendTelemetry then sendTelemetry.consumeOnSend else false,
		}
	)

	local onSendRecordingTap = if enabled
		then React.useCallback(
			function(p)
				local canLocalUserChatDerived2 = canLocalUserChatDerived
				if not ref3.current or not canLocalUserChatDerived2 then
					return
				end
				local textSent = p and p.textSent or ""
				local chat
				if
					GetFFlagTextChatEnableUniverseChatTabs()
					and props.isGlobalChatTabActive
					and props.onSendGlobalChat
				then
					chat = props.onSendGlobalChat
				else
					chat = props.onSendChat
				end
				if chat and string.find(textSent, "%S") ~= nil then
					chat(textSent, p, true)
				end
				if ref5.current then
					ref5.current.Text = ""
					ref5.current:ReleaseFocus()
				end
				if ref4.current then
					ref4.current.Text = ""
					ref4.current:ReleaseFocus()
				end
				setInputText("")
				if FFlagExpChatPresetChatGamepadEnabled then
					local current = ref5.current or ref4.current
					if current then
						GuiService.SelectedCoreObject = current
					end
				end
				if props.targetTextChannel and props.targetTextChannelDisplayName ~= "" then
					ref11.current = true
				end
			end,
			{
				ref5.current,
				canLocalUserChatDerived,
				props.canLocalUserChat,
				props.isGlobalChatTabActive,
				props.onSendChat or false,
				props.onSendGlobalChat or false,
				props.targetTextChannel or false,
				props.targetTextChannelDisplayName,
			}
		)
		else nil

	local recordPresetChosen
	if FFlagExpChatPresetChatAutocompleteAnalyticsEnabled then
		local presetAutocompleteAnalytics = usePresetAutocompleteAnalytics({
			isFocused = isFocused,
			autocompleteEnabled = props.autocompleteEnabled,
			autocompleteDropdownReducer = props.autocompleteDropdownReducer,
		})
		recordPresetChosen = presetAutocompleteAnalytics.recordPresetChosen
	end

	local function sendSelectedPreset(p: string)
		local presetChatStore = GetPresetChatStore(false)
		local presetId = PresetSearch.getPresetIdForValue(presetChatStore, p)
		if presetId == nil then
			result:warning("Could not resolve a preset id for autocomplete entry '{}'; skipping send.", p)
			return
		end

		presetChatStore.setPresetCooldownEndsAt(os.clock() + v)

		local result3 = sendPreset(presetId, props.targetTextChannel)
		if result3 ~= "Sent" then
			presetChatStore.setPresetCooldownEndsAt(nil)
			result:warning("Could not send preset {} from autocomplete: {}", presetId, result3)
			return
		end

		ExpChatShared.Analytics:TelemetryLogEvent(
			ExpChatShared.Analytics.ExpChatPresetActionConfig,
			{
				event_type = Constants.Analytics.EventTypes.Click,
				component = if FFlagExpChatPresetChatAutocompleteAnalyticsEnabled
					then Constants.Analytics.Components.AutocompleteDropdown
					else Constants.Analytics.Components.PresetAutocomplete,
				preset_id = presetId,
			},
			if FFlagExpChatPresetChatAutocompleteAnalyticsEnabled then Constants.Analytics.ExtendedStandardizedFields else ExpChatShared.Analytics.DefaultStandardizedFields
		)
	end

	local onAutocompleteSelected = React.useCallback(function(gui)
		local result3
		if FFlagExpChatAutocompleteDropdownRedesign then
			result3 = props.autocompleteDropdownReducer.results[gui.Parent.LayoutOrder]
		end

		local v
		if
			FFlagExpChatPresetChatAutocompleteEnabled
			and props.autocompleteDropdownReducer.autocompleteType == "presets"
		then
			v = if FFlagExpChatAutocompleteDropdownRedesign
				then result3
				else PresetEntryText.undecorate(gui.TextLabel.Text, props.chatInputBarSettings.TextSize)
		end

		if FFlagExpChatPresetChatAutocompleteAnalyticsEnabled and recordPresetChosen ~= nil and v ~= nil then
			recordPresetChosen(v)
		end

		if
			FFlagExpChatEmojiDropdownDismissAnalytics
			and ref8
			and props.autocompleteDropdownReducer.autocompleteType == "emojis"
		then
			ref8.current = if FFlagExpChatAutocompleteDropdownRedesign then result3 else gui.TextLabel.Text
		end

		props.autocompleteDropdownActivated(false)
		props.autocompleteDropdownResultsChanged({})

		local current = if ref5.current then ref5.current else ref4.current

		if current then
			local text = current.Text

			local text2 = string.sub(text, 1, state - 1)
			local text3 = string.sub(text, state, #text)

			if FFlagExpChatPresetChatAutocompleteEnabled and v ~= nil then
				text3 = ""
			end

			local text4 = ""
			if props.autocompleteDropdownReducer.autocompleteType == "emojis" then
				local emojiLabelText = gui.EmojiLabel.Text

				text4 = string.gsub(text2, ":[^:]*$", emojiLabelText)
			elseif props.autocompleteDropdownReducer.autocompleteType == "commands" then
				local replacement = if FFlagExpChatAutocompleteDropdownRedesign then result3 else gui.TextLabel.Text

				text4 = string.gsub(text2, "(/.*)", replacement)
			end

			if text3 ~= "" then
				text4 ..= text3
			end
			current.Text = text4
			setInputText(text4)

			if ref3.current then
				if defineFastFlag5 and ref2 and not current:IsFocused() then
					ref2.current = true
				end
				current:CaptureFocus()
				if signalState then
					focusGuiObject(current)
				end

				if text3 ~= "" and not defineFastFlag7 then
					current.CursorPosition = #text4 - #text3 + 1
				end
			end

			props.autocompleteDropdownDeactivated()

			if FFlagExpChatPresetChatAutocompleteEnabled and v ~= nil then
				sendSelectedPreset(v)
			end
		else
			result:error("Could not find textBox")
		end
	end, {
		signalState,
		focusGuiObject,
		result2,
		state,
		props.autocompleteDropdownActivated,
		props.autocompleteDropdownDeactivated,
		props.autocompleteDropdownReducer and props.autocompleteDropdownReducer.autocompleteType,
		props.autocompleteDropdownResultsChanged,

		if FFlagExpChatPresetChatAutocompleteEnabled then props.targetTextChannel or false else nil,
		if FFlagExpChatPresetChatAutocompleteEnabled then props.chatInputBarSettings.TextSize else nil,
		if FFlagExpChatPresetChatAutocompleteAnalyticsEnabled then recordPresetChosen else nil,
		if FFlagExpChatEmojiDropdownDismissAnalytics then ref8 else nil,
		if FFlagExpChatAutocompleteDropdownRedesign then props.autocompleteDropdownReducer and props.autocompleteDropdownReducer.results else nil,
	})

	React.useEffect(
		function()
			if ref3.current then
				local current = if ref5.current then ref5.current else ref4.current
				if current then
					current:CaptureFocus()
				else
					result:error("Could not focus chat input bar because textBox not found")
				end
			end
		end,
		if FFlagExpChatFixDevTextBoxReset then { props.shouldFocusChatInputBar } else {
			props.shouldFocusChatInputBar,
			ref5.current,
		}
	)

	if FFlagExpChatPresetChatEnabled then
		React.useEffect(function()
			if not signalState2 then
				return
			end
			local current = if ref5.current then ref5.current else ref4.current
			if current and current:IsFocused() then
				current:ReleaseFocus()
			end
		end, { signalState2 })
	end

	React.useEffect(function()
		result:trace("Mounted")
		ref3.current = true

		if defineFastFlag then
			IXPServiceWrapper:LogUserLayerExposure(defineFastString)
		end

		return function()
			result:trace("Unmounting")
			ref3.current = false
		end
	end, {})

	React.useEffect(function()
		local cursorPositionChangedConnection
		if props.autocompleteEnabled then
			local current = if ref5.current then ref5.current else ref4.current
			if current then
				cursorPositionChangedConnection = current:GetPropertyChangedSignal("CursorPosition"):Connect(function()
					local cursorPosition = current.CursorPosition
					if cursorPosition and cursorPosition ~= -1 then
						setState(cursorPosition)
					end
				end)
			end
		end

		return function()
			if cursorPositionChangedConnection then
				cursorPositionChangedConnection:Disconnect()
			end
		end
	end, { ref5.current })

	React.useEffect(function()
		if props.autocompleteEnabled then
			ref10.current = props.userInputService.InputBegan:connect(function(input, _)
				if props.autocompleteDropdownReducer.activated and (Enum.KeyCode.Up or Enum.KeyCode.Down) then
					if
						input
						and input.KeyCode == Enum.KeyCode.Up
						and props.autocompleteDropdownReducer.selectedIndex > 1
					then
						props.autocompleteDropdownSelectionChanged(props.autocompleteDropdownReducer.selectedIndex - 1)
					end
					if
						input
						and input.KeyCode == Enum.KeyCode.Down
						and props.autocompleteDropdownReducer.selectedIndex < #props.autocompleteDropdownReducer.results
					then
						props.autocompleteDropdownSelectionChanged(props.autocompleteDropdownReducer.selectedIndex + 1)
					end
				end
			end)

			return function()
				local current = ref10.current
				if current and current.Connected then
					current:Disconnect()
				end
				ref10.current = nil
			end
		end
		return function() end
	end, { props.userInputService, props.autocompleteDropdownReducer })

	React.useEffect(function()
		local v = GetFFlagTextChatEnableUniverseChatTabs() and not props.developerChannelTabsEnabled

		local v2 = if FFlagExpChatBackspaceExitsTargetChannelInGlobalTabs
			then not props.isChannelBarVisible or v
			else not props.isChannelBarVisible

		ref9.current = props.userInputService.InputEnded:connect(function(input, _)
			local isBackspace
			if ref5.current then
				isBackspace = ref5.current
					and ref5.current:IsFocused()
					and input
					and input.KeyCode == Enum.KeyCode.Backspace
			else
				isBackspace = ref4.current
					and ref4.current:IsFocused()
					and input
					and input.KeyCode == Enum.KeyCode.Backspace
			end

			if isBackspace then
				local flag = (props.targetTextChannelDisplayName or "") ~= ""

				if ref11.current and v2 and (not FFlagExpChatFixBackspaceNilTargetChannel or flag) then
					props.resetTargetChannel(
						if FFlagExpChatFixBackspaceNilTargetChannel then props.isGlobalChatTabActive else nil
					)
					result:debug("ChatInputBar ChatInputBarResetTargetChannel()")
					ref11.current = false
				elseif
					inputText == ""
					and (if FFlagExpChatFixBackspaceNilTargetChannel then flag else props.targetTextChannelDisplayName ~= "")
				then
					ref11.current = true
				end
			end
		end)

		return function()
			local current = ref9.current
			if current and current.Connected then
				current:Disconnect()
			end
			ref9.current = nil
		end
	end, {
		props.userInputService,
		ref5.current,
		props.isChannelBarVisible,
		props.targetTextChannelDisplayName,
		props.resetTargetChannel,
		if FFlagExpChatBackspaceExitsTargetChannelInGlobalTabs then props.developerChannelTabsEnabled else nil,
		if FFlagExpChatFixBackspaceNilTargetChannel then props.isGlobalChatTabActive else nil,
	})

	React.useEffect(
		function()
			local function handleAction(_: string, userInputState, input)
				if
					props.isChatHotkeyEnabled
					and input
					and (
						input.KeyCode == Config.ChatInputBarDefaultFocusKeyCode
						or input.KeyCode == props.devDefinedFocusKeyCode
					)
				then
					local current = if ref5.current then ref5.current else ref4.current
					if
						current
						and userInputState == Enum.UserInputState.Begin
						and current
						and not current:IsFocused()
					then
						task.delay(0, function()
							current:CaptureFocus()
						end)

						props.focusChatHotKeyActivated()

						ref12.current = true

						return Enum.ContextActionResult.Sink
					end
				end

				return Enum.ContextActionResult.Pass
			end

			props.contextActionService:BindCoreAction(
				"FocusChat",
				handleAction,
				false,
				Enum.UserInputType.Keyboard
			)

			return function()
				props.contextActionService:UnbindCoreAction("FocusChat")
			end
		end,
		{ props.isChatHotkeyEnabled, props.devDefinedFocusKeyCode, ref12.current, ref5.current }
	)

	local function fn(isFocusedWrite: boolean) -- 2 equivalent calls inferred from this helper
		local chatInputBarConfiguration = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
		if chatInputBarConfiguration then
			chatInputBarConfiguration.IsFocusedWrite = isFocusedWrite
		end
	end

	local onFocused = React.useCallback(function()
		setIsFocused(true)
		props.onFocus()
		fn(true) -- inferred equivalent call

		if defineFastFlag5 and ref2 then
			if ref2.current then
				ref2.current = false
			else
				ExpChatShared.Analytics:TelemetryLogEvent(ExpChatShared.Analytics.ExpChatPresetActionConfig, {
					event_type = Constants.Analytics.EventTypes.Click,
					component = Constants.Analytics.Components.MainInputBar,
				}, Constants.Analytics.ExtendedStandardizedFields)
			end
		end
	end, { props.onFocus })

	local onFocusLost = React.useCallback(function(_, flag: boolean, input)
		result:debug("Focus lost with enter: {}", tostring(flag))

		local current = ref7.current

		if flag or input and (input.KeyCode == Enum.KeyCode.Return or input.KeyCode == Enum.KeyCode.KeypadEnter) then
			if
				props.autocompleteEnabled
				and current
				and props.autocompleteDropdownReducer.activated
				and #props.autocompleteDropdownReducer.results > 0
				and (
					not FFlagExpChatPresetChatAutocompleteEnabled
					or props.autocompleteDropdownReducer.selectedIndex > 0
				)
			then
				local offsetFrame = current.ScrollBarFrame.ScrollViewFrame.ScrollView.OffsetFrame

				for _, child in ipairs(offsetFrame:GetChildren()) do
					if
						child.ClassName == "Frame"
						and child.LayoutOrder == props.autocompleteDropdownReducer.selectedIndex
					then
						onAutocompleteSelected(child.TextLabelButton)
						return
					end
				end
			else
				onSendActivated()

				if
					FFlagExpChatPresetChatAutocompleteEnabled
					and props.autocompleteEnabled
					and props.autocompleteDropdownReducer.autocompleteType == "presets"
				then
					props.autocompleteDropdownDeactivated()
				end
			end
		end

		if ref3.current then
			if props.autocompleteEnabled and current and props.autocompleteDropdownReducer.activated then
				if input then
					if input.KeyCode == Enum.KeyCode.Escape then
						props.autocompleteDropdownActivated(false)
						local current2 = if ref5.current then ref5.current else ref4.current
						if current2 then
							local cursorPosition = state

							if defineFastFlag5 and ref2 and not current2:IsFocused() then
								ref2.current = true
							end
							current2:CaptureFocus()
							if not defineFastFlag7 then
								current2.CursorPosition = cursorPosition
							end

							return
						end
						result:error("Could not focus chat input bar because textBox not found")
					else
						local x = input.Position.X
						local y = input.Position.Y
						local x2 = current.AbsolutePosition.X

						local x3 = x2 + current.AbsoluteSize.X
						local y2 = current.AbsolutePosition.Y

						local y3 = y2 + current.AbsoluteSize.Y
						if x < x2 or x > x3 or y < y2 or y > y3 then
							props.autocompleteDropdownActivated(false)
						end
					end
				elseif FFlagExpChatReleaseFocusClosesAutocomplete then
					props.autocompleteDropdownActivated(false)
					setIsFocused(false)
				end
			else
				setIsFocused(false)
			end
		end

		props.onUnfocus()
		fn(false) -- inferred equivalent call

		if ref12.current then
			local localPlayer = Players.LocalPlayer
			if localPlayer then
				local textBox = Instance.new("TextBox")
				textBox.Visible = false
				textBox.Parent = localPlayer:FindFirstChildOfClass("PlayerGui")
				textBox:CaptureFocus()
				textBox:ReleaseFocus()
				textBox:Destroy()
			end

			ref12.current = false
		end
	end)

	React.useEffect(function()
		local connection
		local thread

		local function onEvent(data)
			local current
			if FFlagEnableConsoleExpControls then
				current = if ref5.current then ref5.current else ref4.current
			end

			if data.type == "ChatTopBarFocusActivated" then
				if not FFlagEnableConsoleExpControls then
					current = if ref5.current then ref5.current else ref4.current
				end
				if current then
					task.delay(0, function()
						current:CaptureFocus()
					end)
				end
			elseif
				not FFlagChromeChatGamepadSupportFix
				and FFlagEnableConsoleExpControls
				and data.type == "ChatTopBarFocusSelect"
				and current
			then
				GuiService:SetMenuIsOpen(true, "ExperienceChat")
				onFocused()
				GuiService.SelectedCoreObject = current

				thread = task.delay(0, function()
					thread = nil
					if connection then
						connection:Disconnect()
					end
					connection = onChatInputBarFocusLost(data.onSelectionLost, data.keybinds, onFocusLost)
				end)
			end
		end

		local eventConnection = ActionBindableEvent.Event:Connect(onEvent)

		return function()
			eventConnection:disconnect()

			if thread then
				task.cancel(thread)
				thread = nil
			end
			if connection then
				connection:Disconnect()
				connection = nil
			end
		end
	end, { ref4.current, ref5.current })

	useEffectChatInputBarFocus(ref4, ref5, ref6, onFocused, onFocusLost)

	local function handlePresetAutocomplete(text: string, cursorPosition: number)
		if cursorPosition < 1 then
			return
		end

		local text2 = string.sub(text, 1, cursorPosition - 1)
		local matchingPresets = {}
		if props.targetTextChannel ~= nil or FFlagExpChatUniverseChatPresetEnabled then
			matchingPresets = PresetSearch.findMatchingPresets(
				GetPresetChatStore(false),
				text2,
				if defineFastFlag4 then ExpChatPresetChatAutocompleteExperimentation.getSearchVariant() else nil
			)
		end

		if #matchingPresets == 0 then
			if props.autocompleteDropdownReducer.autocompleteType == "presets" then
				props.autocompleteDropdownDeactivated()
			end
			return
		end

		props.autocompleteDropdownTypeChanged("presets")
		props.autocompleteDropdownActivated(true)
		props.autocompleteDropdownResultsChanged(
			matchingPresets,
			if FFlagExpChatAutocompleteDropdownRedesign then text2 else nil
		)

		props.autocompleteDropdownSelectionChanged(0)
	end

	local function handleAutocomplete(state, text, text2)
		if
			text2 == "/" and state.CursorPosition == 2
			or props.autocompleteDropdownReducer.autocompleteType == "commands" and text2 ~= ":"
		then
			props.autocompleteDropdownTypeChanged("commands")
			props.autocompleteDropdownActivated(true)
			if text2 ~= "" and text2 ~= " " then
				local text3 = string.sub(text, 1, state.CursorPosition - 1):lower()
				local autocompleteText4
				if props.isGlobalChatTabActive and autocompleteText3 then
					autocompleteText4 = autocompleteText3
				else
					autocompleteText4 = autocompleteText2
				end

				local results = autocompleteText4:getResults(text3, sortCommandResultsCallback)
				props.autocompleteDropdownResultsChanged(
					results,
					if FFlagExpChatAutocompleteDropdownRedesign then text3 else nil
				)

				if text3 == results[1] then
					props.autocompleteDropdownActivated(false)
					props.autocompleteDropdownResultsChanged({})
				end
			else
				props.autocompleteDropdownDeactivated()
			end
			return
		end

		if
			(props.autocompleteDropdownReducer.activated or #props.autocompleteDropdownReducer.results > 0)
			and props.autocompleteDropdownReducer.autocompleteType == "emojis"
		then
			props.autocompleteDropdownActivated(true)
			local text3 = string.sub(text, 1, state.CursorPosition - 1)
			local start = string.find(text3, ":[^:]*$")

			if text2 ~= "" and text2 ~= ":" and text2 ~= " " and start then
				local text4 = string.sub(text, start + 1, state.CursorPosition - 1):lower()
				local results = {}
				if text4 and string.len(text4) > 1 then
					results = autocompleteText:getResults(text4, sortEmojiResultsCallback)
				end
				props.autocompleteDropdownResultsChanged(
					results,
					if FFlagExpChatAutocompleteDropdownRedesign then text4 else nil
				)
				return
			end

			if text2 == ":" then
				if start ~= state2 then
					local text4 = string.sub(text, state2 + 1, state.CursorPosition - 2):lower()
					if List.includes(props.autocompleteDropdownReducer.results, text4) then
						local text5 = string.sub(text, state.CursorPosition, #text)
						local text6 = string.sub(text, 1, state.CursorPosition - 2)
						local text7 = text6 .. text5
						state.Text = text7
						setInputText(text7)

						if not defineFastFlag7 then
							state.CursorPosition -= 1
						end

						local current = ref7.current
						if current then
							local offsetFrame = current.ScrollBarFrame.ScrollViewFrame.ScrollView.OffsetFrame

							for _, child in ipairs(offsetFrame:GetChildren()) do
								if FFlagExpChatAutocompleteDropdownRedesign then
									if
										child.ClassName == "Frame"
										and props.autocompleteDropdownReducer.results[child.LayoutOrder] == text4
									then
										local textLabelButton = child:FindFirstChild("TextLabelButton")
										if textLabelButton then
											onAutocompleteSelected(textLabelButton)
											return
										end
									end
								elseif child.ClassName == "Frame" then
									local textLabelButton = child:FindFirstChild("TextLabelButton")
									if textLabelButton then
										local textLabel = textLabelButton:FindFirstChild("TextLabel")
										if textLabel and textLabel.Text and textLabel.Text == text4 then
											onAutocompleteSelected(textLabelButton)
											return
										end
									end
								end
							end
						end
					else
						props.autocompleteDropdownActivated(false)
						props.autocompleteDropdownResultsChanged({})
					end
					return
				end

				props.autocompleteDropdownResultsChanged({})
			elseif text2 == " " then
				props.autocompleteDropdownActivated(false)
				props.autocompleteDropdownResultsChanged({})
			else
				props.autocompleteDropdownDeactivated()
				setState2(0)
			end
		else
			local start = string.find(text, ":[^:]*$")

			if text2 == ":" then
				props.autocompleteDropdownTypeChanged("emojis")
				props.autocompleteDropdownActivated(true)
				props.autocompleteDropdownResultsChanged({})
				setState2(start)
			elseif FFlagExpChatPresetChatAutocompleteEnabled then
				handlePresetAutocomplete(text, state.CursorPosition)
			end
		end
	end
	React.useEffect(function()
		if TextChatService.CreateDefaultCommands then
			child = TextChatService:FindFirstChild(RBXTeamCommand.name, true)
			textChatServiceChild = TextChatService:FindFirstChild(RBXWhisperCommand.name, true)
		end
	end, {})

	local onTextChanged = React.useCallback(function(state)
		local text = state.Text

		if props.autocompleteEnabled then
			local start = string.find(text, "\r")
			local flag = state.CursorPosition < #text + 1
			if start then
				local text2 = string.gsub(text, "\r", "")
				state.Text = text2
				setInputText(text2)
				if flag then
					state.CursorPosition -= 1
				end
				return
			end
		end

		local text2 = string.sub(text, state.CursorPosition - 1, state.CursorPosition - 1)
		result:trace("Input: {}", text)

		local v = if utf8.len(text) then utf8.len(utf8.nfcnormalize(text)) else string.len(text)

		if v and v > props.messageCharacterLimit then
			result:debug("Message is over the character limit of {}", tostring(props.messageCharacterLimit))
			state.Text = inputText
			return
		end
		setInputText(text)

		if getEnableChatInputBarConfigurationAutocompleteEnabled() and props.autocompleteEnabled then
			handleAutocomplete(state, text, text2)
		end

		ref11.current = #text == 0 and ref11.current

		if defineFastFlag6 then
			if string.sub(text, 1, 1) == "/" and props.localPlayer and text ~= ref.current then
				ref.current = text

				local userId = props.localPlayer.UserId
				local list = {}
				if child and child.Enabled then
					table.insert(list, autoCastCommand(RBXTeamCommand, userId, text))
				end
				if textChatServiceChild and textChatServiceChild.Enabled then
					table.insert(list, autoCastCommand(RBXWhisperCommand, userId, text))
				end
				if #list == 0 then
					list = { Promise.reject() }
				end

				Promise.any(list)
					:andThen(function()
						state.Text = ""
						setInputText("")

						ref11.current = true
					end)
					:catch(function(err)
						result:trace("Could not send autoCastCommand. Error: {}", err)
					end)
			elseif string.sub(text, 1, 1) ~= "/" then
				ref.current = ""
			end
		elseif props.localPlayer then
			local userId = props.localPlayer.UserId

			local list = {}
			if child and child.Enabled then
				table.insert(list, autoCastCommand(RBXTeamCommand, userId, text))
			end
			if textChatServiceChild and textChatServiceChild.Enabled then
				table.insert(list, autoCastCommand(RBXWhisperCommand, userId, text))
			end
			if #list == 0 then
				list = { Promise.reject() }
			end

			Promise.any(list)
				:andThen(function()
					state.Text = ""
					setInputText("")

					ref11.current = true
				end)
				:catch(function(err)
					result:trace("Could not send autoCastCommand. Error: {}", err)
				end)
		end
	end)

	local onReturnPressedFromOnScreenKeyboard = React.useCallback(function()
		local current = if ref5.current then ref5.current else ref4.current
		if current then
			current:ReleaseFocus(true)
		end
	end, { ref4.current, ref5.current })

	local callback = React.useCallback(function(guiObject)
		setTargetChannelWidth(guiObject.Visible and guiObject.AbsoluteSize.X or 0)
	end)

	local cursor = useCursor()

	local onAutocompleteDropdownHover = React.useCallback(function(guiObject)
		props.autocompleteDropdownSelectionChanged(guiObject.LayoutOrder)
	end)

	local hasEmptyInputText = inputText == ""
	local showPlaceholderText = hasEmptyInputText and not isFocused
	local chatInputBarSettings = props.chatInputBarSettings
	local chatWindowSettings = props.chatWindowSettings
	local canLocalUserChat = if canLocalUserChatDerived ~= nil then canLocalUserChatDerived else props.canLocalUserChat

	React.useEffect(function()
		if defineFastFlag2 and canLocalUserChat then
			IXPServiceWrapper:LogUserLayerExposure(defineFastString2)
		end
	end, { canLocalUserChat })

	React.useEffect(function()
		if not defineFastFlag3 or not isFocused then
			return
		end

		if not getEnableChatInputBarConfigurationAutocompleteEnabled() or not props.autocompleteEnabled then
			return
		end

		local presetChatStore = GetPresetChatStore(false)

		if
			not presetChatStore.getIsEnabled(false)
			or presetChatStore.getAccessLevel(false) ~= Constants.AccessLevel.Enabled
		then
			return
		end

		IXPServiceWrapper:LogFlagLinkedUserLayerExposure(defineFastString3)
	end, { isFocused, props.autocompleteEnabled, signalState3 })

	React.useEffect(function()
		if not fFlagExpChatPresetChatSendEnabled or not isFocused then
			return
		end

		if not getEnableChatInputBarConfigurationAutocompleteEnabled() or not props.autocompleteEnabled then
			return
		end

		local presetChatStore = GetPresetChatStore(false)

		if
			not presetChatStore.getIsEnabled(false)
			or presetChatStore.getAccessLevel(false) ~= Constants.AccessLevel.Enabled
		then
			return
		end

		ExpChatPresetChatAutocompleteExperimentation.logExposure()
	end, { isFocused, props.autocompleteEnabled, signalState3 })

	local backgroundTransparency = useInterpolatedClientSettings(chatInputBarSettings).BackgroundTransparency
	local backgroundTransparency2 = useInterpolatedClientSettings(chatWindowSettings).BackgroundTransparency
	local backgroundColor3 = useInterpolatedClientSettings(chatWindowSettings).BackgroundColor3

	local isSpatialUIEnabled = props.isSpatialUIEnabled

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = backgroundColor3,
		BackgroundTransparency =
			if FFlagExpChatNewInputBar then 1 else setTransparency(backgroundTransparency2, props.transparencyValue), -- inferred equivalent call
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
		Size = props.size,
		Visible = props.visible,
		ZIndex = 2,
		[React.Event.MouseEnter] = props.onHovered,
		[React.Event.MouseLeave] = props.onUnhovered,
		[React.Change.AbsoluteSize] = React.useCallback(function(p)
			local chatInputBarConfiguration = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
			if chatInputBarConfiguration and props.onAbsoluteSizeChanged then
				props.onAbsoluteSizeChanged(p, chatInputBarConfiguration)
			end
		end),
		[React.Change.AbsolutePosition] = React.useCallback(function(p)
			local chatInputBarConfiguration = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
			if chatInputBarConfiguration and props.onAbsolutePositionChanged then
				props.onAbsolutePositionChanged(p, chatInputBarConfiguration)
			end
		end),
	}, {
		AutocompleteDropdown = getEnableChatInputBarConfigurationAutocompleteEnabled()
			and props.autocompleteEnabled
			and React.createElement(AutocompleteDropdown, {
				chatInputBarSettings = chatInputBarSettings,
				chatWindowSettings = chatWindowSettings,
				setTransparency = setTransparency,
				transparencyValue = props.transparencyValue,
				activated = props.autocompleteDropdownReducer.activated and isFocused,
				isChatInputBarVisible = if FFlagExpChatEmojiDropdownShowAnalytics then props.visible else nil,
				chosenEmojiForAnalyticsRef = if FFlagExpChatEmojiDropdownDismissAnalytics then ref8 else nil,

				results = props.autocompleteDropdownReducer.results,
				query =
					if FFlagExpChatAutocompleteDropdownRedesign then props.autocompleteDropdownReducer.query else nil,

				selectedIndex = props.autocompleteDropdownReducer.selectedIndex,
				autocompleteType = props.autocompleteDropdownReducer.autocompleteType,
				onAutocompleteDropdownHover = onAutocompleteDropdownHover,
				onAutocompleteSelected = onAutocompleteSelected,
				autocompleteDropdownRef = ref7,
				textBoxRef = if chatInputBarSettings.TextBox then ref5 else ref4,
			})
			or nil,

		UISizeConstraint = React.createElement("UISizeConstraint", {
			MaxSize = Vector2.new(Config.ChatWindowMaxWidth, math.huge),
		}),
		UIPadding = React.createElement("UIPadding", {
			PaddingLeft = if FFlagExpChatNewInputBar then nil else UDim.new(0, 8),
			PaddingRight = if FFlagExpChatNewInputBar then nil else UDim.new(0, 8),
			PaddingTop = props.addTopPadding and UDim.new(0, 8) or UDim.new(0, 0),
			PaddingBottom = UDim.new(0, 1),
		}),

		ChatInputBarV2 = if FFlagExpChatNewInputBar
			then (if FFlagExpChatNewInputBarDictation and enabled and canLocalUserChat then React.createElement(ChatInputBarV2Dictation, {
				transparencyValue = props.transparencyValue,
				sendButtonContainerWidth = props.sendButtonContainerWidth,
				resetTargetChannel = props.resetTargetChannel,
				targetTextChannel = props.targetTextChannel,
				targetTextChannelDisplayName = props.targetTextChannelDisplayName,
				isChannelBarVisible = props.isChannelBarVisible,
				developerChannelTabsEnabled = props.developerChannelTabsEnabled,
				canLocalUserChat = props.canLocalUserChat,
				disabledChatPlaceholderText = props.disabledChatPlaceholderText,
				placeholderText = props.placeholderText,
				setTransparency = setTransparency,
				chatInputBarSettings = chatInputBarSettings,
				chatInputBarBackgroundTransparency = backgroundTransparency,
				isSpatialUIEnabled = isSpatialUIEnabled,
				canLocalUserChatDerived = canLocalUserChatDerived,
				targetChannelWidth = targetChannelWidth,
				showPlaceholderText = showPlaceholderText,
				hasEmptyInputText = hasEmptyInputText,
				shouldTruncatePlaceholder = if FFlagExpChatPresetChatEnabled then signalState3 else nil,
				cursor = cursor,
				placeholderRef = ref6,
				textBoxRef = ref4,
				customTextBoxRef = ref5,
				onAbsoluteSizeChanged = callback,
				onFocused = onFocused,
				onFocusLost = onFocusLost,
				onTextChanged = onTextChanged,
				onReturnPressedFromOnScreenKeyboard = onReturnPressedFromOnScreenKeyboard,
				onSendActivated = onSendActivated,
				onSendRecordingTap = onSendRecordingTap,
				onTranscriptionStaged = if sendTelemetry then sendTelemetry.stageTranscription else nil,
				inputText = inputText,
				setInputText = setInputText,
				isGlobalChatTabActive = props.isGlobalChatTabActive,
				onDictationActivityChanged = props.onDictationActivityChanged,
				onDictationStateChanged = props.onDictationStateChanged,
			}) else React.createElement(ChatInputBarV2, {
				transparencyValue = props.transparencyValue,
				sendButtonContainerWidth = props.sendButtonContainerWidth,
				resetTargetChannel = props.resetTargetChannel,
				targetTextChannel = props.targetTextChannel,
				targetTextChannelDisplayName = props.targetTextChannelDisplayName,
				isChannelBarVisible = props.isChannelBarVisible,
				developerChannelTabsEnabled = props.developerChannelTabsEnabled,
				canLocalUserChat = props.canLocalUserChat,
				disabledChatPlaceholderText = props.disabledChatPlaceholderText,
				placeholderText = props.placeholderText,
				setTransparency = setTransparency,
				chatInputBarSettings = chatInputBarSettings,
				chatInputBarBackgroundTransparency = backgroundTransparency,
				isSpatialUIEnabled = isSpatialUIEnabled,
				canLocalUserChatDerived = canLocalUserChatDerived,
				targetChannelWidth = targetChannelWidth,
				showPlaceholderText = showPlaceholderText,
				hasEmptyInputText = hasEmptyInputText,
				shouldTruncatePlaceholder = if FFlagExpChatPresetChatEnabled then signalState3 else nil,
				cursor = cursor,
				placeholderRef = ref6,
				textBoxRef = ref4,
				customTextBoxRef = ref5,
				onAbsoluteSizeChanged = callback,
				onFocused = onFocused,
				onFocusLost = onFocusLost,
				onTextChanged = onTextChanged,
				onReturnPressedFromOnScreenKeyboard = onReturnPressedFromOnScreenKeyboard,
				onSendActivated = onSendActivated,
				isGlobalChatTabActive =
					if FFlagExpChatFixBackspaceNilTargetChannel then props.isGlobalChatTabActive else nil,
			}))
			else nil,

		Background = if FFlagExpChatNewInputBar then nil
			elseif enabled and canLocalUserChat then React.createElement(DictationInputBar, {
				chatInputBarSettings = chatInputBarSettings,
				transparencyValue = props.transparencyValue,
				chatInputBarBackgroundTransparency = backgroundTransparency,
				inputText = inputText,
				setInputText = setInputText,
				canLocalUserChat = canLocalUserChat,
				disabledChatPlaceholderText = props.disabledChatPlaceholderText,
				targetChannelWidth = targetChannelWidth,
				showPlaceholderText = showPlaceholderText,
				placeholderText = props.placeholderText,
				cursor = cursor,
				placeholderRef = ref6,
				textBoxRef = ref4,
				customTextBoxRef = ref5,
				onFocused = onFocused,
				onFocusLost = onFocusLost,
				onTextChanged = onTextChanged,
				onReturnPressedFromOnScreenKeyboard = onReturnPressedFromOnScreenKeyboard,
				onChannelChipAbsoluteSizeChanged = callback,
				onChannelChipActivated = if FFlagExpChatFixBackspaceNilTargetChannel
					then function()
						props.resetTargetChannel(props.isGlobalChatTabActive)
					end
					else props.resetTargetChannel,
				targetTextChannel = props.targetTextChannel,
				targetTextChannelDisplayName = props.targetTextChannelDisplayName or "",
				isChannelBarVisible = props.isChannelBarVisible,
				isGlobalChatTabActive = props.isGlobalChatTabActive,
				developerChannelTabsEnabled = props.developerChannelTabsEnabled,
				onDictationActivityChanged = props.onDictationActivityChanged,
				onDictationStateChanged = props.onDictationStateChanged,
				onSendActivated = onSendActivated,
				onSendRecordingTap = onSendRecordingTap,
				onTranscriptionStaged = if sendTelemetry then sendTelemetry.stageTranscription else nil,
				isSpatialUIEnabled = isSpatialUIEnabled,
				isTextBoxSelectable = if FFlagEnableConsoleExpControls then true else nil,
				isPlaceholderSelectable = true,
				placeholderSelectionImageObject = cursor,
			})
			else React.createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundColor3 = chatInputBarSettings.BackgroundColor3,
				BackgroundTransparency = if FFlagExpChatNewInputBar
					then 1
					else setTransparency(backgroundTransparency, props.transparencyValue), -- inferred equivalent call
				Size = UDim2.new(1, 0, 0, 0),
			}, {
				Border = React.createElement("UIStroke", {
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Color = Config.ChatInputBarBorderColor3,
					Transparency = setTransparency(Config.ChatInputBarBorderTransparency, props.transparencyValue), -- inferred equivalent call
				}),
				Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 3) }),
				Container = React.createElement("Frame", {
					AutomaticSize = Enum.AutomaticSize.Y,
					Size = UDim2.fromScale(1, 0),
					BackgroundTransparency = 1,
				}, {
					TextContainer = React.createElement("Frame", {
						AutomaticSize = Enum.AutomaticSize.Y,
						BackgroundTransparency = 1,
						Size = UDim2.new(1, -props.sendButtonContainerWidth, 0, 0),
					}, {
						TargetChannelChip = React.createElement(ChannelChip, {
							transparency = setTransparency(0, props.transparencyValue), -- inferred equivalent call
							onAbsoluteSizeChanged = callback,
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
							TextTransparency = setTransparency( -- inferred equivalent call
								if showPlaceholderText then 0.5 else 0,
								props.transparencyValue
							),
							Selectable = true,

							SelectionImageObject = cursor,
							TextWrapped = true,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextYAlignment = Enum.TextYAlignment.Top,
							ref = ref6,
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
								PlaceholderColor3 = chatInputBarSettings.PlaceholderColor3,
								TextColor3 = chatInputBarSettings.TextColor3,
								TextSize = if isSpatialUIEnabled
									then chatInputBarSettings.SpatialPanelTextSize
									else chatInputBarSettings.TextSize,
								TextTransparency = setTransparency( -- inferred equivalent call
									if showPlaceholderText then 0.5 else 0,
									props.transparencyValue
								),

								TextStrokeTransparency = setTransparency( -- inferred equivalent call
									chatInputBarSettings.TextStrokeTransparency,
									props.transparencyValue
								),

								TextStrokeColor3 = chatInputBarSettings.TextStrokeColor3,
								TextTruncate = if FFlagExpChatChannelChipMaxWidth and showPlaceholderText
									then Enum.TextTruncate.AtEnd
									else nil,

								TextWrapped = not FFlagExpChatChannelChipMaxWidth or not showPlaceholderText,

								TextXAlignment = Enum.TextXAlignment.Left,
								TextYAlignment = Enum.TextYAlignment.Top,
								ZIndex = 2,

								[React.Event.Focused] = onFocused,
								[React.Event.FocusLost] = onFocusLost,
								[React.Change.Text] = onTextChanged,
								[React.Event.ReturnPressedFromOnScreenKeyboard] = onReturnPressedFromOnScreenKeyboard,
								ref = if chatInputBarSettings.TextBox then ref5 else ref4,
							}),
						}),
						UIPadding = React.createElement("UIPadding", {
							PaddingBottom = UDim.new(0, 10),
							PaddingLeft = UDim.new(0, 10),
							PaddingRight = UDim.new(0, 10),
							PaddingTop = UDim.new(0, 10),
						}),
					}),
					SendButton = React.createElement("TextButton", {
						AnchorPoint = Vector2.new(1, 0),
						BackgroundTransparency = 1,
						LayoutOrder = 2,
						Position = UDim2.fromScale(1, 0),

						Selectable = false,
						Size = UDim2.new(0, props.sendButtonContainerWidth, 1, 0),
						Text = "",

						[React.Event.Activated] = onSendActivated,
					}, {
						Layout = React.createElement("UIListLayout", {
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							VerticalAlignment = Enum.VerticalAlignment.Center,
						}),
						SendIcon = React.createElement(ImageSetLabel, {
							BackgroundTransparency = 1,
							ImageColor3 = hasEmptyInputText and chatInputBarSettings.PlaceholderColor3
								or chatInputBarSettings.TextColor3,
							ImageTransparency = setTransparency( -- inferred equivalent call
								if hasEmptyInputText then 0.5 else 0,
								props.transparencyValue
							),

							Image = Images["icons/actions/send"],
							Size = UDim2.new(0, 30, 0, 30),
							ZIndex = 2,
						}),
					}),
				}),
			}),
	})
end

local result2 = Localization.connect(function(p)
	local targetTextChannelDisplayName
	if p.targetTextChannel then
		local v = {
			RBXTeam = "CoreScripts.TextChat.TeamChat.PrefixText",
			RBXWhisper = "CoreScripts.TextChat.WhisperChat.PrefixText.Outgoing",
		}

		for pattern, v2 in pairs(v) do
			if string.match(p.targetTextChannel.Name, pattern) then
				if pattern == "RBXWhisper" then
					local otherDisplayNameInWhisperChannel = getOtherDisplayNameInWhisperChannel(
						p.targetTextChannel,
						p.localPlayer
					)
					if otherDisplayNameInWhisperChannel then
						targetTextChannelDisplayName = { v2, { RBX_NAME = otherDisplayNameInWhisperChannel } }
					end
				else
					targetTextChannelDisplayName = v2
				end
			end
		end
	end

	return { targetTextChannelDisplayName = targetTextChannelDisplayName }
end)(ChatInputBar)

return React.memo(result2)