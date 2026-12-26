local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local SharedFlags = require(parent.SharedFlags)
local ExpChatShared = require(parent.ExpChatShared)
local chatTabNavigationSignal = require(parent.ChatUIPrimitives).chatTabNavigationSignal

local Config = require(ExpChat.Config)
local FocusChatHotKeyActivated = require(ExpChat.Actions.FocusChatHotKeyActivated)
local getTabShortcutBehavior = require(script.Parent.getTabShortcutBehavior)
local chatFocusRequestSignal = require(script.Parent.chatFocusRequestSignal)
local FocusNavigationExperiment = require(script.Parent.FocusNavigationExperiment)
local FFlagExpChatGenericChatFocus = require(ExpChat.Flags.FFlagExpChatGenericChatFocus)
local useSelectedTabType = require(ExpChat.useSelectedTabType)
local GetChannelTabsStore = require(ExpChat.Stores.GetChannelTabsStore)
local GetFocusNavigationStore = require(ExpChat.Stores.GetFocusNavigationStore)
local getAdjacentTabName = require(ExpChat.TabNavigation.getAdjacentTabName)
local selectTabByType = require(ExpChat.TabNavigation.selectTabByType)
local shouldNavigateTabs = require(ExpChat.TabNavigation.shouldNavigateTabs)
local logStickyTabsExposure = require(ExpChat.StickyTabs.logStickyTabsExposure)

local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useStore = RoactUtils.Hooks.RoactRodux.useStore

local FFlagExpChatTabShortcutNav = SharedFlags.FFlagExpChatTabShortcutNav
local FFlagExpChatUseChannelTabsStore = SharedFlags.FFlagExpChatUseChannelTabsStore
local FFlagExpChatStickyTabs = SharedFlags.FFlagExpChatStickyTabs
local FFlagExpChatStickyTabsLogExposure = require(ExpChat.Flags.FFlagExpChatStickyTabsLogExposure)

local function getActiveTabState(store)
	if FFlagExpChatUseChannelTabsStore then
		local channelTabsState = GetChannelTabsStore(false).getChannelTabsState(false)
		return channelTabsState.selectedTabName, channelTabsState.allChannelTabs
	end
	local channelTabs = store:getState().ChannelTabs
	if channelTabs == nil or channelTabs.allChannelTabs == nil then
		return nil, {}
	end
	local result = {}
	for name, allChannelTab in channelTabs.allChannelTabs do
		result[name] = { name = name, tabIndex = allChannelTab.TabIndex, type = allChannelTab.Type }
	end
	return channelTabs.selectedTabName, result
end

local Tab = Enum.KeyCode.Tab
local byKeyCode = {
	[Enum.KeyCode.ButtonR1] = 1,
	[Enum.KeyCode.ButtonL1] = -1,
}

local high = Enum.ContextActionPriority.High.Value

local function selectIsChatHotkeyEnabled(p)
	return p.ChatVisibility.isChatHotkeyEnabled.value
end

local function selectDevDefinedFocusKeyCode(p)
	return p.ChatLayout.ChatInputBarSettings.KeyboardKeyCode
end

local function ShortcutNavReceiver(p)
	local contextActionService = p.contextActionService or ContextActionService

	local result = useSelector(selectIsChatHotkeyEnabled)
	local selectedTabType = useSelectedTabType()
	local result2 = useSelector(selectDevDefinedFocusKeyCode)
	local dispatch = useDispatch()

	local store = useStore()
	local ref
	if FocusNavigationExperiment.isExposureLoggingEnabled then
		ref = React.useRef(false)
	end

	React.useEffect(function()
		local function handleAction(_: string, userInputState, input)
			if not result then
				return Enum.ContextActionResult.Pass
			end

			if userInputState ~= Enum.UserInputState.Begin or input == nil then
				return Enum.ContextActionResult.Pass
			end
			local keyCode = input.KeyCode
			if keyCode ~= Config.ChatInputBarDefaultFocusKeyCode and keyCode ~= result2 then
				return Enum.ContextActionResult.Pass
			end
			if selectedTabType == nil then
				return Enum.ContextActionResult.Pass
			end

			local tabShortcutBehavior = getTabShortcutBehavior(selectedTabType)
			if not tabShortcutBehavior.canOpenChat() then
				return Enum.ContextActionResult.Pass
			end

			dispatch(FocusChatHotKeyActivated())

			return tabShortcutBehavior.focus({ keyCode = keyCode }) or Enum.ContextActionResult.Sink
		end

		contextActionService:BindCoreAction("ExpChatFocusHotKey", handleAction, false, Enum.UserInputType.Keyboard)

		return function()
			contextActionService:UnbindCoreAction("ExpChatFocusHotKey")
		end
	end, { result, selectedTabType, result2, contextActionService, dispatch })

	React.useEffect(function()
		if not FFlagExpChatGenericChatFocus or selectedTabType == nil then
			return
		end
		local tabShortcutBehavior = getTabShortcutBehavior(selectedTabType)
		local connection = chatFocusRequestSignal:connect(function()
			if tabShortcutBehavior.focus ~= nil and tabShortcutBehavior.canOpenChat() then
				tabShortcutBehavior.focus({ keyCode = Enum.KeyCode.None })
			end
		end)
		return function()
			connection.disconnect()
		end
	end, { selectedTabType })

	React.useEffect(function()
		if not FFlagExpChatTabShortcutNav then
			return
		end

		local function tryNavigateTabs(p: number, flag: boolean?): boolean
			local activeTabState, v = getActiveTabState(store)
			if activeTabState == nil then
				return false
			end
			if v[activeTabState] == nil then
				return false
			end

			local focusNavigationStore = GetFocusNavigationStore(false)
			local list = {}
			for _, v2 in v do
				table.insert(list, { name = v2.name, tabIndex = v2.tabIndex })
			end

			local result = shouldNavigateTabs({
				isTabBarVisible = focusNavigationStore.getIsTabBarVisible(false),
				tabCount = #list,
				isChatFocused = flag == true or focusNavigationStore.getIsChatFocused(),
			})
			if not result then
				return false
			end

			local adjacentTabName = getAdjacentTabName(list, activeTabState, p)
			if adjacentTabName == nil then
				return false
			end
			local entry = v[adjacentTabName]

			if ref and not ref.current then
				ref.current = true
				FocusNavigationExperiment.logExposure()
			end
			if not FocusNavigationExperiment.isTabNavEnabled then
				return false
			end

			if FFlagExpChatStickyTabs and FFlagExpChatStickyTabsLogExposure then
				logStickyTabsExposure(adjacentTabName, activeTabState)
			end
			selectTabByType(dispatch, {
				channelName = adjacentTabName,
				tabType = entry.type,
				shouldReorderTabs = false,
			})

			focusNavigationStore.clearChatInputBarFocusRequest()
			getTabShortcutBehavior(entry.type).focus({ keyCode = Tab })
			focusNavigationStore.requestTabNavFocus(adjacentTabName)
			return true
		end

		local function handleTabNav(_: string, userInputState, input)
			if userInputState ~= Enum.UserInputState.Begin or input == nil then
				return Enum.ContextActionResult.Pass
			end
			local v = byKeyCode[input.KeyCode]
			if input.KeyCode == Tab then
				local isModifierKeyDown = input:IsModifierKeyDown(Enum.ModifierKey.Shift)
				v = if isModifierKeyDown then -1 else 1
			end
			if v == nil then
				return Enum.ContextActionResult.Pass
			end
			if tryNavigateTabs(v) then
				return Enum.ContextActionResult.Sink
			end
			return Enum.ContextActionResult.Pass
		end

		contextActionService:BindCoreActionAtPriority(
			"ExpChatTabShortcutNav",
			handleTabNav,
			false,
			high,
			Tab,
			Enum.KeyCode.ButtonR1,
			Enum.KeyCode.ButtonL1
		)

		local connection = chatTabNavigationSignal:connect(function(p: number)
			tryNavigateTabs(p, true)
		end)

		return function()
			contextActionService:UnbindCoreAction("ExpChatTabShortcutNav")
			connection.disconnect()
		end
	end, { contextActionService, dispatch, store })

	React.useEffect(function()
		if not FFlagExpChatTabShortcutNav then
			return
		end

		local function handleEscape(_: string, userInputState, _)
			if userInputState ~= Enum.UserInputState.Begin then
				return Enum.ContextActionResult.Pass
			end
			if not GetFocusNavigationStore(false).getIsChatFocused() then
				return Enum.ContextActionResult.Pass
			end
			GuiService.SelectedCoreObject = nil
			return Enum.ContextActionResult.Sink
		end

		contextActionService:BindCoreActionAtPriority(
			"ExpChatShortcutNavEscape",
			handleEscape,
			false,
			high,
			Enum.KeyCode.Escape
		)

		return function()
			contextActionService:UnbindCoreAction("ExpChatShortcutNavEscape")
		end
	end, { contextActionService })

	return nil
end

return ShortcutNavReceiver