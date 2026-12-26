local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Responsive = require(parent.Responsive)
local AppSplitView = require(parent.AppSplitView)
local Constants = require(parent.NavigationRodux).Constants
local SplitPaneContext = require(script.Parent.Parent.Context.SplitPaneContext)

local SplitPaneStore = require(script.Parent.Parent.Stores.SplitPaneStore)
local isSupportPaneScreen = require(script.Parent.Parent.Utils.isSupportPaneScreen)
local stackScreenRules = require(script.Parent.Parent.Utils.stackScreenRules)
local SplitPaneVariant = require(script.Parent.Parent.Utils.SplitPaneVariant)
local SplitPaneTelemetry = require(script.Parent.Parent.Telemetry.SplitPaneTelemetry)
local FFlagEnableSplitPaneTelemetry = require(parent.SharedFlags).FFlagEnableSplitPaneTelemetry
local FFlagAXPauseSceneWhenSplitPaneCollapsed = require(parent.SharedFlags).FFlagAXPauseSceneWhenSplitPaneCollapsed
local FFlagFixSplitPaneGamepadLayoutJitter = require(parent.SharedFlags).FFlagFixSplitPaneGamepadLayoutJitter
local FFlagSplitPaneAvatarOnlyAlwaysExpanded = require(parent.SharedFlags).FFlagSplitPaneAvatarOnlyAlwaysExpanded
local FFlagSplitPaneEnableStackVisibilityRules = require(parent.SharedFlags).FFlagSplitPaneEnableStackVisibilityRules

local supportPaneInputRules = require(script.Parent.Parent.Utils.supportPaneInputRules)

local usePreferredInput = Responsive.usePreferredInput

local SupportPaneMode = AppSplitView.Enums.SupportPaneMode

local TempRnSwitchNavigatorName = Constants.TempRnSwitchNavigatorName

local function resolveTemporarySupportPaneMode(current: number, len: number, preferredInput, flag: boolean) -- 1 equivalent call inferred from this helper
	local flag2 = current > 0 and len == 0
	local flag3 = current == 0 and len > 0
	local flag4 = not flag3 and len > 0
	if flag3 then
		if FFlagSplitPaneAvatarOnlyAlwaysExpanded and SplitPaneVariant.isSupportPaneAlwaysExpanded() then
			return SupportPaneMode.Expanded, true
		end
		local mode
		if SplitPaneVariant.shouldAutoExpandOnSupportOpen() then
			mode = supportPaneInputRules.resolveOpenedMode(preferredInput)
		else
			mode = supportPaneInputRules.resolveInputChangedMode(preferredInput)
		end
		return mode, true
	elseif flag2 then
		return nil, true
	elseif flag and flag4 then
		if FFlagSplitPaneAvatarOnlyAlwaysExpanded and SplitPaneVariant.isSupportPaneAlwaysExpanded() then
			return SupportPaneMode.Expanded, true
		end
		return supportPaneInputRules.resolveInputChangedMode(preferredInput), true
	end
	return nil, false
end

local function useSplitPaneRender(list, p, list2, flag: boolean)
	local store = SplitPaneStore.getStore()

	local len = if flag then #list2 else 0
	local isRootAppStack = list[1] ~= nil
		and list[1].descriptor ~= nil
		and list[1].descriptor.state ~= nil
		and list[1].descriptor.state.routeName == TempRnSwitchNavigatorName
	local ref = React.useRef(0)
	local preferredInput = usePreferredInput()

	if FFlagFixSplitPaneGamepadLayoutJitter and isRootAppStack then
		local temporarySupportPaneMode, v = resolveTemporarySupportPaneMode(ref.current, len, preferredInput) -- inferred equivalent call
		if v then
			store.setTemporarySupportPaneMode(temporarySupportPaneMode)
		end
	end

	local supportPaneMode = SignalsReact.useSignalState(store.getSupportPaneMode)
	local supportWidth = SignalsReact.useSignalState(store.getSupportWidth)
	local isBreakpointEnabled = SignalsReact.useSignalState(store.getIsBreakpointEnabled)

	local splitPane = React.useContext(SplitPaneContext)

	local clone = table.clone(p)
	local supportSlotChildren = {}
	local overlaySlotChildren = {}
	if flag then
		for _, item in list2 do
			local key = list[item].descriptor.key
			local entry = clone[key]
			if entry ~= nil then
				clone[key] = nil
				supportSlotChildren[key] = entry
			end
		end
	end

	if isBreakpointEnabled then
		local v = 0
		if FFlagSplitPaneEnableStackVisibilityRules then
			v = stackScreenRules.getTopEligibleIndex(list)
		else
			for k, item in list do
				local options = item.descriptor.options
				if options ~= nil and options.splitPaneEligibility ~= nil then
					v = k
				end
			end
		end

		for i, item in list do
			if FFlagSplitPaneEnableStackVisibilityRules then
				if not stackScreenRules.isLiftableOverlayScreen(item) then
					continue
				end
			else
				local options = item.descriptor.options

				if
					options == nil
					or not options.transparent
					or options.overlayEnabled
					or options.splitPaneEligibility ~= nil
				then
					continue
				end
			end

			local key = item.descriptor.key
			local entry = clone[key]
			if entry == nil then
				continue
			end
			clone[key] = nil
			if i > v then
				overlaySlotChildren[key] = entry
			end
		end
	end

	if FFlagAXPauseSceneWhenSplitPaneCollapsed then
		React.useEffect(function()
			if isRootAppStack then
				store.setHasSupportRoute(len > 0)
			end
		end, { isRootAppStack, len, store })
		React.useEffect(function()
			return function()
				if isRootAppStack then
					store.setHasSupportRoute(false)
				end
			end
		end, { isRootAppStack, store })
	end

	React.useEffect(function()
		local current = ref.current
		ref.current = len
		if not isRootAppStack then
			return
		end
		if current == 0 and len > 0 and FFlagEnableSplitPaneTelemetry then
			SplitPaneTelemetry.logSupportRouteOpened()
		end

		local temporarySupportPaneMode, v = resolveTemporarySupportPaneMode(current, len, preferredInput, true)
		if v then
			store.setTemporarySupportPaneMode(temporarySupportPaneMode)
		end
	end, { isRootAppStack, len, store, supportPaneMode, preferredInput })

	local item = if len > 0 then list2[len] else nil
	local options = if item ~= nil then list[item].descriptor.options else {}
	local navigation = if item ~= nil then list[item].descriptor.navigation else nil

	local hasDetailOnTop = item ~= nil

	local supportRouteKeys = {}
	if flag then
		for _, item2 in list do
			if isSupportPaneScreen(item2) then
				local state = item2.descriptor.state
				if state ~= nil and state.key ~= nil then
					table.insert(supportRouteKeys, state.key)
				end
			end
		end
	end
	local supportContentProps = {
		hostNavigation = navigation,
		hasDetailOnTop = hasDetailOnTop,
		paneCount = len,
		splitPaneExpandable = options.splitPaneExpandable,
		splitPaneCollapsible = options.splitPaneCollapsible,
		supportRouteKeys = supportRouteKeys,
	}

	local flag2 = (options.splitPaneCollapsible == true or not hasDetailOnTop) and not (hasDetailOnTop and len > 1)

	return {
		primarySlotChildren = clone,
		supportSlotChildren = supportSlotChildren,
		overlaySlotChildren = overlaySlotChildren,
		supportContentProps = supportContentProps,
		supportWidth = supportWidth,
		supportMinWidth = store.getMinSupportWidth(),
		supportMaxWidth = store.getMaxSupportWidth(),
		onSupportPaneWidthChanged = store.setSupportWidth,
		supportPaneMode = supportPaneMode,
		supportPaneResizable = splitPane.supportPaneResizable == true,
		supportResizerAbovePane = not flag2,
		isBreakpointEnabled = isBreakpointEnabled,
		isRootAppStack = isRootAppStack,
		renderSupportContent = splitPane.renderSupportContent,
		onContentRegionRectChanged = splitPane.onContentRegionRectChanged,
	}
end

return useSplitPaneRender