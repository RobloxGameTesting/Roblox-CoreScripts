local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local AppSplitView = require(parent.AppSplitView)
local Navigation = require(parent.Navigation)
local Constants = require(parent.NavigationRodux).Constants

local useSplitLayoutStatus = require(script.Parent.Parent.Hooks.useSplitLayoutStatus)

local getCurrentNavigationState = Navigation.getCurrentNavigationState

local SupportPaneMode = AppSplitView.Enums.SupportPaneMode
local TempRnSwitchNavigatorName = Constants.TempRnSwitchNavigatorName

local v = { isOnScreen = false }

local function onScreenRouteKeyForScreen(p) -- 1 equivalent call inferred from this helper
	local descriptor = p.descriptor
	local state = descriptor.state
	if state == nil or state.routeName ~= TempRnSwitchNavigatorName then
		return descriptor.key
	end
	local currentNavigationState = getCurrentNavigationState(state)
	if currentNavigationState ~= nil and currentNavigationState.key ~= nil then
		return currentNavigationState.key
	end
	return descriptor.key
end

local function getOnScreenContextValue(data, p: number, p2)
	local flag = false
	local contentTopCandidate
	local paneIndex
	local supportPaneMode
	if data ~= nil then
		supportPaneMode = data.supportPaneMode
		if data.isRootAppStack and data.isSplitEnabled then
			contentTopCandidate = data.contentTopCandidate or data.splitPrimaryIndex
			if data.isRouteActiveOnPane then
				paneIndex = data.paneIndices[#data.paneIndices]
			end
			flag = contentTopCandidate ~= nil or paneIndex ~= nil
		end
	end

	if not flag then
		return nil
	end

	local flag2 = p == paneIndex or p == contentTopCandidate and supportPaneMode ~= SupportPaneMode.Expanded
	if not flag2 then
		return v
	end
	return { isOnScreen = true, currentRouteKey = onScreenRouteKeyForScreen(p2) } -- inferred equivalent call
end

return getOnScreenContextValue