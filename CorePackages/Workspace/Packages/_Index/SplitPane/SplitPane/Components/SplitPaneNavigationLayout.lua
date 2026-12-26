local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local React = require(parent.React)
local AppSplitView = require(parent.AppSplitView)
local Constants = require(parent.NavigationRodux).Constants
local RobloxAppEnums = require(parent.RobloxAppEnums)
local SharedFlags = require(parent.SharedFlags)

local SplitView = AppSplitView.SplitView
local Enums = AppSplitView.Enums

local useSplitPaneRender = require(script.Parent.Parent.Hooks.useSplitPaneRender)

local useSplitPaneFocusNavBridge = require(script.Parent.Parent.Hooks.useSplitPaneFocusNavBridge)
local FFlagSplitPaneEducationalTour = SharedFlags.FFlagSplitPaneEducationalTour
local FFlagNavigationCommandHandle = SharedFlags.FFlagNavigationCommandHandle
local FFlagSplitPaneKeepRootStackMounted = SharedFlags.FFlagSplitPaneKeepRootStackMounted
local SplitPaneStore = require(script.Parent.Parent.Stores.SplitPaneStore)

local SplitPaneEducationalTour =
	if FFlagSplitPaneEducationalTour then require(script.Parent.SplitPaneEducationalTour) else nil

local SupportPaneTopRoutePublisher =
	if FFlagNavigationCommandHandle then require(script.Parent.SupportPaneTopRoutePublisher) else nil

local homeContainerNameSet = { [Constants.TempRnSwitchNavigatorName] = true }
if Constants.HomeContainerName ~= nil then
	homeContainerNameSet[Constants.HomeContainerName] = true
end

local function getActiveRouteName(state)
	local currentState = state
	while
		currentState ~= nil
		and homeContainerNameSet[currentState.routeName]
		and currentState.routes ~= nil
		and currentState.index ~= nil
	do
		currentState = currentState.routes[currentState.index]
	end
	return if currentState ~= nil then currentState.routeName else nil
end

local function isHomeActive(screens): boolean
	local screen = screens[1]
	local state = if screen ~= nil and screen.descriptor ~= nil then screen.descriptor.state else nil
	if getActiveRouteName(state) ~= RobloxAppEnums.AppPage.Home then
		return false
	end

	for i = 2, #screens do
		local options = if screens[i].descriptor ~= nil then screens[i].descriptor.options else nil
		if options == nil or options.splitPaneEligibility ~= Enums.SplitPaneSlot.Support then
			return false
		end
	end
	return true
end

local function useSupportPaneAnchorRef()
	local ref = React.useRef(nil)

	local callback = React.useCallback(function(current)
		ref.current = current
	end, {})

	return ref, callback
end

local function SplitPaneNavigationLayout(props)
	local splitPaneRender = useSplitPaneRender(props.screens, props.cards, props.paneIndices, props.isRouteActiveOnPane)
	local ref = React.useRef(nil)

	useSplitPaneFocusNavBridge(ref)
	local isRootAppStack = FFlagSplitPaneEducationalTour and splitPaneRender.isRootAppStack

	local supportPaneRef
	local ref2
	if FFlagSplitPaneEducationalTour then
		supportPaneRef, ref2 = useSupportPaneAnchorRef()
	end

	local rootStackSizeProbe
	if FFlagSplitPaneKeepRootStackMounted then
		local ref3 = React.useCallback(function(guiObject)
			SplitPaneStore.getStore().setRootStackSize(if guiObject ~= nil then guiObject.AbsoluteSize else nil)
		end, {})
		if props.isSplitLayoutEnabled == false or props.keepsRootStackMounted == true then
			rootStackSizeProbe = React.createElement("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				ref = ref3,
				[React.Change.AbsoluteSize] = ref3,
			})
		end
	end

	if
		FFlagSplitPaneKeepRootStackMounted
		and (
			props.isSplitLayoutEnabled == false
			or props.keepsRootStackMounted == true and not splitPaneRender.isBreakpointEnabled
		)
	then
		return React.createElement(React.Fragment, nil, {
			RootStackSizeProbe = rootStackSizeProbe,
			SplitView = React.createElement(SplitView, {
				supportPaneMode = Enums.SupportPaneMode.Normal,
			}, {
				ContentPaneSurface = React.createElement("Frame", {
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.fromScale(1, 1),
					ref = ref,
				}, props.cards),
			}),
		})
	end

	if not splitPaneRender.isBreakpointEnabled then
		local clone = table.clone(splitPaneRender.primarySlotChildren)
		for k, overlaySlotChild in splitPaneRender.overlaySlotChildren do
			clone[k] = overlaySlotChild
		end
		return React.createElement(React.Fragment, nil, clone)
	end

	local state
	if FFlagNavigationCommandHandle and props.isRouteActiveOnPane and #props.paneIndices > 0 then
		local screen = props.screens[props.paneIndices[#props.paneIndices]]
		state = if screen ~= nil then screen.descriptor.state else nil
	end

	local supportPaneMode = splitPaneRender.supportPaneMode

	local homeActive = isRootAppStack
		and splitPaneRender.supportContentProps.paneCount == 0
		and not splitPaneRender.supportContentProps.hasDetailOnTop
		and isHomeActive(props.screens)

	local element
	if splitPaneRender.renderSupportContent ~= nil then
		element = splitPaneRender.renderSupportContent(
			splitPaneRender.supportContentProps,
			splitPaneRender.supportSlotChildren
		)
	else
		element = React.createElement("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
		}, splitPaneRender.supportSlotChildren)
	end

	if isRootAppStack and ref2 ~= nil then
		element = React.createElement("Frame", {
			ref = ref2,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, { SupportContent = element })
	end

	local supportPane = {
		width = splitPaneRender.supportWidth,
		minWidth = splitPaneRender.supportMinWidth,
		maxWidth = splitPaneRender.supportMaxWidth,
		resizable = if supportPaneMode == Enums.SupportPaneMode.Normal and splitPaneRender.supportPaneResizable
			then Enums.PaneResizable.Horizontal
			else Enums.PaneResizable.None,
		element = element,
	}

	local hasKey = next(splitPaneRender.overlaySlotChildren) ~= nil

	local children = {
		ContentPaneSurface = React.createElement("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			ref = ref,
		}, splitPaneRender.primarySlotChildren),
	}

	return React.createElement(React.Fragment, nil, {
		RootStackSizeProbe = rootStackSizeProbe,
		SplitView = React.createElement(SplitView, {
			supportPane = supportPane,
			supportPaneMode = supportPaneMode,
			supportResizerAbovePane = splitPaneRender.supportResizerAbovePane,
			onSupportPaneWidthChanged = splitPaneRender.onSupportPaneWidthChanged,
			onContentRegionRectChanged = splitPaneRender.onContentRegionRectChanged,
		}, children),
		TopRoutePublisher =
			if state ~= nil then React.createElement(SupportPaneTopRoutePublisher, { routeState = state }) else nil,

		EducationalTour = if isRootAppStack
			then React.createElement(SplitPaneEducationalTour, {
				supportPaneRef = supportPaneRef,
				supportPaneMode = supportPaneMode,
				isSupportSurfaceEligible = homeActive,
			})
			else nil,

		Overlay = if hasKey
			then React.createElement("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 10,
			}, splitPaneRender.overlaySlotChildren)
			else nil,
	})
end

return SplitPaneNavigationLayout