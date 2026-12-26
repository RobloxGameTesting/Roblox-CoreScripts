local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local Foundation = require(parent.Foundation)
local Coachmark = Foundation.Coachmark
local PopoverSide = Foundation.Enums.PopoverSide
local PopoverAlign = Foundation.Enums.PopoverAlign

local ExpChatShared = require(parent.ExpChatShared)
local FFlagExpChatUseUnifiedTooltipStore = ExpChatShared.Flags.FFlagExpChatUseUnifiedTooltipStore
local FFlagExpChatUseChannelTabsStore = require(parent.SharedFlags).FFlagExpChatUseChannelTabsStore

local Localization = require(ExpChat.Localization)
local Config = require(ExpChat.Config)
local isUserChatEnabled = require(ExpChat.isUserChatEnabled)
local GetTransparencyStore = require(ExpChat.Stores.GetTransparencyStore)
local GetGlobalChatTooltipStore = require(ExpChat.Stores.GetGlobalChatTooltipStore)
local GetChatTooltipStore = require(ExpChat.Stores.GetChatTooltipStore)

local GetChannelTabsStore = if FFlagExpChatUseChannelTabsStore then require(ExpChat.Stores.GetChannelTabsStore) else nil

local useChatTooltipLifecycle = require(script.Parent.Parent.useChatTooltipLifecycle)
local FFlagExpChatGlobalTabDefault = require(ExpChat.Flags.FFlagExpChatGlobalTabDefault)

local MinTabWidth = Config.ChannelTabsSettings.MinTabWidth
local DropdownIconContainerWidth = Config.ChannelTabsSettings.DropdownIconContainerWidth

local function useGlobalTabIndex()
	if FFlagExpChatUseChannelTabsStore then
		local computed = React.useMemo(function()
			return Signals.createComputed(function(p)
				local rbxGlobal = GetChannelTabsStore(false).getChannelTabsState(p).allChannelTabs.RBXGlobal
				return if rbxGlobal then rbxGlobal.tabIndex else 2
			end)
		end, {})
		return SignalsReact.useSignalState(computed)
	end

	return useSelector(function(p)
		local allChannelTabs = p.ChannelTabs and p.ChannelTabs.allChannelTabs
		local rbxGlobal = allChannelTabs and allChannelTabs.RBXGlobal
		return if rbxGlobal then rbxGlobal.TabIndex else 2
	end)
end

local function useTabCount()
	if FFlagExpChatUseChannelTabsStore then
		local computed = React.useMemo(function()
			return Signals.createComputed(function(p)
				local count = 0
				local channelTabsState = GetChannelTabsStore(false).getChannelTabsState(p)
				for _ in channelTabsState.allChannelTabs do
					count += 1
				end
				return count
			end)
		end, {})
		return SignalsReact.useSignalState(computed)
	end

	return useSelector(function(p)
		local allChannelTabs = p.ChannelTabs and p.ChannelTabs.allChannelTabs
		if allChannelTabs == nil then
			return 0
		end
		local count = 0
		for _ in allChannelTabs do
			count += 1
		end
		return count
	end)
end

local function GlobalChatTooltipNew(props)
	local chatTooltipStore = GetChatTooltipStore(false)
	local signalState = SignalsReact.useSignalState(chatTooltipStore.getShouldShow("GlobalChatTooltip"))

	local tabCount = useTabCount()

	local state, setState = React.useState(0)
	local globalTabIndex = if FFlagExpChatGlobalTabDefault then useGlobalTabIndex() else 2
	local flag = state > 0 and state < tabCount * MinTabWidth

	local xScale

	if tabCount < globalTabIndex then
		xScale = 1
	elseif flag then
		local difference = state - DropdownIconContainerWidth
		local rounded = math.floor(difference / MinTabWidth)
		if rounded >= globalTabIndex then
			xScale = globalTabIndex * difference / (rounded * state)
		else
			xScale = 1
		end
	else
		xScale = globalTabIndex / tabCount
	end

	local result = useSelector(function(p): boolean
		local alignment = p.ChatLayout and p.ChatLayout.Alignment
		return alignment ~= nil and alignment.AnchorPoint.X == 0 and alignment.AnchorPoint.Y == 0
	end)

	local chatTooltipLifecycle = useChatTooltipLifecycle({
		tooltipKey = "GlobalChatTooltip",
		targetTextChannel = props.targetTextChannel,
	})

	local localization = Localization.useLocalization({
		headerText = "CoreScripts.TextChat.Tooltip.Global.Header",
		bodyText = "CoreScripts.TextChat.Tooltip.Global.Body",
	})

	if not props.visible or not signalState or not result then
		return nil
	end

	local function onAnchorChanged(p)
		local parent = p.Parent
		if parent and parent:IsA("GuiObject") then
			setState(parent.AbsoluteSize.X)
		end
	end

	return React.createElement(Coachmark, {
		title = localization.headerText,
		text = localization.bodyText,
		isOpen = chatTooltipLifecycle.isActive,
		onClose = chatTooltipLifecycle.onDismiss,
		side = PopoverSide.Right,
		align = PopoverAlign.Start,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(xScale, -13, 0, -48),
		onAbsoluteSizeChanged = onAnchorChanged,
		onAbsolutePositionChanged = onAnchorChanged,
	}, {
		AnchorSizer = React.createElement("Frame", {
			Size = UDim2.new(0, 1, 0, Config.ChannelTabsSettings.HorizontalBarHeight),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}),
	})
end

local function GlobalChatTooltipLegacy(props)
	local globalChatTooltipStore = GetGlobalChatTooltipStore(false)
	local transparencyStore = GetTransparencyStore(false)

	local signalState = SignalsReact.useSignalState(globalChatTooltipStore.getShouldShowGlobalChatTooltip)
	local signalState2 = SignalsReact.useSignalState(globalChatTooltipStore.getIsScreenWideEnough)
	local getIsFocused = transparencyStore.getIsFocused or transparencyStore.getIsTextBoxFocused
	local signalState3 = SignalsReact.useSignalState(transparencyStore.getLastActivity)
	local signalState4 = SignalsReact.useSignalState(getIsFocused)

	local tabCount = useTabCount()

	local state, setState = React.useState(0)
	local globalTabIndex = if FFlagExpChatGlobalTabDefault then useGlobalTabIndex() else 2
	local flag = state > 0 and state < tabCount * MinTabWidth

	local xScale

	if tabCount < globalTabIndex then
		xScale = 1
	elseif flag then
		local difference = state - DropdownIconContainerWidth
		local rounded = math.floor(difference / MinTabWidth)
		if rounded >= globalTabIndex then
			xScale = globalTabIndex * difference / (rounded * state)
		else
			xScale = 1
		end
	else
		xScale = globalTabIndex / tabCount
	end

	local result = useSelector(function(p): boolean
		local alignment = p.ChatLayout and p.ChatLayout.Alignment
		return alignment ~= nil and alignment.AnchorPoint.X == 0 and alignment.AnchorPoint.Y == 0
	end)

	local v = props.chatStatus == nil or isUserChatEnabled(props.chatStatus)

	local state2, setState2 = React.useState(true)
	local state3, setState3 = React.useState(false)

	local ref = React.useRef(false)
	local ref2 = React.useRef(0)
	local ref3 = React.useRef(props.targetTextChannel)

	local onClose = React.useCallback(function()
		if not ref.current then
			ref.current = true
			globalChatTooltipStore.reportImpression()
		end
		globalChatTooltipStore.setIsGlobalChatTooltipDismissed(true)
	end, { globalChatTooltipStore.setIsGlobalChatTooltipDismissed, globalChatTooltipStore.reportImpression })

	React.useEffect(function()
		globalChatTooltipStore.setIsChatWindowOpen(props.visible)
		return function()
			globalChatTooltipStore.setIsChatWindowOpen(false)
		end
	end, { props.visible })

	React.useEffect(function()
		if signalState4 then
			setState2(true)
			return nil
		end

		local duration = Config.ChatWindowBackgroundFadeOutTime - (os.clock() - signalState3)
		if duration <= 0 then
			setState2(false)
			return nil
		end
		setState2(true)
		local thread = task.delay(duration, function()
			setState2(false)
		end)
		return function()
			task.cancel(thread)
		end
	end, { signalState3, signalState4 })

	React.useEffect(function()
		if not state2 or not signalState2 or state3 or not signalState or not v then
			return nil
		end
		local startTime = os.clock()
		local duration = math.max(0, 10 - ref2.current)
		local thread = task.delay(duration, function()
			setState3(true)
		end)
		return function()
			ref2.current += os.clock() - startTime
			task.cancel(thread)
		end
	end, { state2, signalState2, state3, signalState, v })

	React.useEffect(function()
		if not state3 then
			return nil
		end
		local thread = task.delay(1, function()
			onClose()
		end)
		return function()
			task.cancel(thread)
		end
	end, { state3, onClose })

	React.useEffect(function()
		local current = ref3.current
		ref3.current = props.targetTextChannel
		if current and current ~= props.targetTextChannel and signalState and v and not state3 then
			setState3(true)
		end
	end, { props.targetTextChannel, signalState, v, state3 })

	local localization = Localization.useLocalization({
		headerText = "CoreScripts.TextChat.Tooltip.Global.Header",
		bodyText = "CoreScripts.TextChat.Tooltip.Global.Body",
	})

	if not props.visible or not signalState or not result then
		return nil
	end

	local isOpen = state2 and signalState2 and not state3

	local function onAnchorChanged(p)
		local parent = p.Parent
		if parent and parent:IsA("GuiObject") then
			setState(parent.AbsoluteSize.X)
		end
	end

	return React.createElement(Coachmark, {
		title = localization.headerText,
		text = localization.bodyText,
		isOpen = isOpen,
		onClose = onClose,
		side = PopoverSide.Right,
		align = PopoverAlign.Start,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(xScale, -13, 0, -48),
		onAbsoluteSizeChanged = onAnchorChanged,
		onAbsolutePositionChanged = onAnchorChanged,
	}, {
		AnchorSizer = React.createElement("Frame", {
			Size = UDim2.new(0, 1, 0, Config.ChannelTabsSettings.HorizontalBarHeight),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}),
	})
end

local function GlobalChatTooltip(props)
	if FFlagExpChatUseUnifiedTooltipStore then
		return GlobalChatTooltipNew(props)
	end
	return GlobalChatTooltipLegacy(props)
end

return GlobalChatTooltip