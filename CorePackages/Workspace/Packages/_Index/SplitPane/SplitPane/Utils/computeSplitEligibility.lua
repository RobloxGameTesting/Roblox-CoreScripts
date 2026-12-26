local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local Navigation = require(parent.Navigation)
local RoactNavigation = require(parent.RoactNavigation)
local Constants = require(parent.NavigationRodux).Constants
local splitPaneSlot = require(parent.AppSplitView).Enums.SplitPaneSlot
local FFlagAXFixSplitPaneHomeTryOnReset = require(parent.SharedFlags).FFlagAXFixSplitPaneHomeTryOnReset

local ViewState = Navigation.ViewState
local TempRnSwitchNavigatorName = Constants.TempRnSwitchNavigatorName

local function getUpdatedNavigation(navigation) -- 1 equivalent call inferred from this helper
	local dangerouslyGetParent = if navigation._dangerouslyGetParent then navigation._dangerouslyGetParent() else nil
	local key = if navigation.state ~= nil then navigation.state.key else nil
	if dangerouslyGetParent and key then
		return dangerouslyGetParent.getChildNavigation(key) or navigation
	end
	return navigation
end

local function resolveOptions(item)
	local descriptor = item.descriptor
	local state = descriptor.state
	if state ~= nil and state.routeName == TempRnSwitchNavigatorName and descriptor.navigation ~= nil then
		local updatedNavigation = getUpdatedNavigation(descriptor.navigation) -- inferred equivalent call
		return RoactNavigation.getActiveChildNavigationOptions(updatedNavigation) or {}
	end
	return descriptor.options
end

local function computeSplitEligibility(list): boolean
	for i = #list, 1, -1 do
		local item = list[i]
		if item.viewState == ViewState.Closing then
			if FFlagAXFixSplitPaneHomeTryOnReset then
				local options = resolveOptions(item)
				if options.splitPaneEligibility == nil and not options.transparent and not options.overlayEnabled then
					return false
				end
			end
		else
			local options = resolveOptions(item)
			local splitPaneEligibility = options.splitPaneEligibility
			if splitPaneEligibility ~= nil or not options.transparent and not options.overlayEnabled then
				if splitPaneEligibility == splitPaneSlot.Content then
					return true
				elseif splitPaneEligibility == nil then
					return false
				end
			end
		end
	end

	return false
end

return computeSplitEligibility