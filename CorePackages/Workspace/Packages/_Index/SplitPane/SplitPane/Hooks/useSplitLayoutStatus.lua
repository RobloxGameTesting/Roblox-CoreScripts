local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local React = require(parent.React)
local FFlagEnableSplitPaneTelemetry = require(parent.SharedFlags).FFlagEnableSplitPaneTelemetry
local FFlagEnableSplitPaneStackFallbackFix = require(parent.SharedFlags).FFlagEnableSplitPaneStackFallbackFix
local RoactNavigation = require(parent.RoactNavigation)
local SignalsReact = require(parent.SignalsReact)
local AppSplitView = require(parent.AppSplitView)
local Navigation = require(parent.Navigation)
local ViewState = Navigation.ViewState
local Constants = require(parent.NavigationRodux).Constants
local SplitPaneContext = require(script.Parent.Parent.Context.SplitPaneContext)

local SplitPaneStore = require(script.Parent.Parent.Stores.SplitPaneStore)
local useInitializeSplitPaneTelemetrySession = require(script.Parent.useInitializeSplitPaneTelemetrySession)
local computeSplitEligibility = require(script.Parent.Parent.Utils.computeSplitEligibility)
local SplitPaneVariant = require(script.Parent.Parent.Utils.SplitPaneVariant)
local SupportPaneMode = AppSplitView.Enums.SupportPaneMode

local SplitPaneSlot = AppSplitView.Enums.SplitPaneSlot
local TempRnSwitchNavigatorName = Constants.TempRnSwitchNavigatorName

local function useSplitLayoutStatus(list, p: number)
	local store = SplitPaneStore.getStore()
	local isBreakpointEnabled = SignalsReact.useSignalState(store.getIsBreakpointEnabled)

	local wasSplitPaneAvailable = if FFlagEnableSplitPaneStackFallbackFix
		then SignalsReact.useSignalState(store.getWasSplitPaneAvailable)
		else false

	local supportPaneMode = SignalsReact.useSignalState(store.getSupportPaneMode)

	local isSplitEligible = computeSplitEligibility(list)
	local isSplitEnabled = isBreakpointEnabled and isSplitEligible

	local splitPane = React.useContext(SplitPaneContext)
	local hasRenderSupportContent = splitPane.renderSupportContent ~= nil

	local isRootAppStack = list[1] ~= nil
		and list[1].descriptor ~= nil
		and list[1].descriptor.state ~= nil
		and list[1].descriptor.state.routeName == TempRnSwitchNavigatorName

	local paneIndices = {}
	local splitPrimaryIndex
	local found = false

	local isCollapsed = SplitPaneVariant.isPaneCollapsedByDefault()
		and not SplitPaneVariant.shouldAutoExpandOnSupportOpen()
		and supportPaneMode == SupportPaneMode.Collapsed
	if isSplitEnabled then
		for i = #list, 1, -1 do
			local options = list[i].descriptor.options
			local splitPaneEligibility = options.splitPaneEligibility
			if isCollapsed and splitPaneEligibility == SplitPaneSlot.Support then
				splitPaneEligibility = nil
			end
			if splitPaneEligibility == SplitPaneSlot.Support then
				table.insert(paneIndices, 1, i)
			elseif
				(not options.transparent and not options.overlayEnabled or splitPaneEligibility ~= nil)
				and #paneIndices > 0
			then
				splitPrimaryIndex = i
				break
			end
		end
	elseif not isBreakpointEnabled and (not FFlagEnableSplitPaneStackFallbackFix or wasSplitPaneAvailable) then
		for _, item in list do
			local splitPaneEligibility = item.descriptor.options.splitPaneEligibility
			if splitPaneEligibility == SplitPaneSlot.Support and item.viewState ~= ViewState.Closing then
				found = true
				break
			end
		end
	end

	local len = #paneIndices
	local isRouteActiveOnPane = splitPrimaryIndex ~= nil and len > 0

	local flag = p >= 1
	local isSplitLayoutEnabled = found or isRouteActiveOnPane or isSplitEnabled and hasRenderSupportContent and flag
	local contentTopCandidate
	if isSplitEnabled then
		for i = #list, 1, -1 do
			local options = list[i].descriptor.options
			local splitPaneEligibility = options.splitPaneEligibility
			if isCollapsed and splitPaneEligibility == SplitPaneSlot.Support then
				splitPaneEligibility = nil
			end
			if
				splitPaneEligibility ~= SplitPaneSlot.Support
				and (not options.transparent and not options.overlayEnabled or splitPaneEligibility ~= nil)
			then
				contentTopCandidate = i
				break
			end
		end
	end

	React.useEffect(function()
		if not isRootAppStack then
			return
		end

		local isSplitEligible2 = store.getIsSplitEligible(false)
		store.setIsSplitEligible(isSplitEligible)
		if not isSplitEligible2 or isSplitEligible then
			return
		end

		local descriptor = list[1].descriptor
		if descriptor == nil or descriptor.navigation == nil then
			return
		end
		local navigation = descriptor.navigation
		for i = #list, 2, -1 do
			local descriptor2 = list[i].descriptor
			if descriptor2 == nil then
				continue
			end
			local splitPaneEligibility = descriptor2.options.splitPaneEligibility
			if splitPaneEligibility == nil or splitPaneEligibility == SplitPaneSlot.Content then
				continue
			end
			local key = descriptor2.state ~= nil and descriptor2.state.key or nil
			if key ~= nil then
				navigation.dispatch(RoactNavigation.StackActions.pop({
					key = key,
					prune = false,
					immediate = true,
				}))
			end
		end
	end, { isRootAppStack, isSplitEligible, list, store })

	React.useEffect(function()
		if isSplitLayoutEnabled then
			return
		end
		if isRootAppStack then
			store.setTemporarySupportPaneMode(nil)
		end

		for _, item in list do
			if
				item.viewState == ViewState.Closing
				and (not FFlagEnableSplitPaneStackFallbackFix or wasSplitPaneAvailable)
				and item.descriptor.options.splitPaneEligibility == SplitPaneSlot.Support
			then
				item.setClosed()
			end
		end
	end, { isRootAppStack, isSplitLayoutEnabled, list, store, wasSplitPaneAvailable })

	if FFlagEnableSplitPaneTelemetry then
		useInitializeSplitPaneTelemetrySession(isRootAppStack)
	end

	return {
		isSplitLayoutEnabled = isSplitLayoutEnabled,
		isRouteActiveOnPane = isRouteActiveOnPane,
		paneIndices = paneIndices,
		contentTopCandidate = contentTopCandidate,
		splitPrimaryIndex = splitPrimaryIndex,
		supportPaneMode = supportPaneMode,
		isRootAppStack = isRootAppStack,
		isSplitEnabled = isSplitEnabled,
		isBreakpointEnabled = isBreakpointEnabled,
		wasSplitPaneAvailable = wasSplitPaneAvailable,
	}
end

return useSplitLayoutStatus