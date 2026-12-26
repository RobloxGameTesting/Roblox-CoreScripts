local RobloxAppNavigation = script:FindFirstAncestor("RobloxAppNavigation")
local parent = RobloxAppNavigation.Parent

local RoactNavigation = require(parent.RoactNavigation)

local AppNavigationRegistry = require(script.Parent.AppNavigationRegistry)
local SharedFlags = require(parent.SharedFlags)
local FFlagSignalsNavPendingLock = SharedFlags.FFlagSignalsNavPendingLock
local FFlagSignalsNavHomeFlowBegin = SharedFlags.FFlagSignalsNavHomeFlowBegin

local homePageLoadTracker =
	if FFlagSignalsNavHomeFlowBegin then require(parent.HomePageLoadTracker).HomePageLoadTracker else nil

local home = require(parent.RobloxAppEnums).AppPage.Home

local trackStart = require(parent.TimeToInteractiveTracker).TimeToInteractiveTracker.trackStart

local function isNavigationLocked(flag: boolean?) -- 6 equivalent calls inferred from this helper
	if FFlagSignalsNavPendingLock then
		return not flag and AppNavigationRegistry.isNavigationLocked(false)
	end
	return not flag and AppNavigationRegistry.get().getIsNavigating(false)
end

local function beginHomeVisitIfHome(node) -- 5 equivalent calls inferred from this helper
	if node and node.routeName == home then
		homePageLoadTracker.beginVisit()
	end
end

local function fromLegacyPage(params)
	local params2
	for k, param in params do
		if k ~= "name" and k ~= "rnKey" and k ~= "key" then
			if params2 == nil then
				params2 = {}
			end
			params2[k] = param
		end
	end
	return {
		routeName = params.name,
		params = params2,
		key = params.rnKey or params.key,
	}
end

local function back(flag: boolean?)
	if isNavigationLocked(flag) then -- inferred equivalent call
		return
	end
	AppNavigationRegistry.get().dispatch(RoactNavigation.Actions.back())
end

local function down(p, flag: boolean?)
	if isNavigationLocked(flag) then -- inferred equivalent call
		return
	end
	if trackStart then
		trackStart("NavigateTo_" .. p.routeName, true)
	end
	if FFlagSignalsNavHomeFlowBegin then
		beginHomeVisitIfHome(p) -- inferred equivalent call
	end
	AppNavigationRegistry.get().dispatch(RoactNavigation.StackActions.push(p))
end

local function to(p, flag: boolean?)
	if isNavigationLocked(flag) then -- inferred equivalent call
		return
	end
	if trackStart then
		trackStart("NavigateTo_" .. p.routeName, true)
	end
	if FFlagSignalsNavHomeFlowBegin then
		beginHomeVisitIfHome(p) -- inferred equivalent call
	end
	AppNavigationRegistry.get().dispatch(RoactNavigation.Actions.navigate(p))
end

local function sideways(p, flag: boolean?)
	if isNavigationLocked(flag) then -- inferred equivalent call
		return
	end
	if trackStart then
		trackStart("NavigateTo_" .. p.routeName, true)
	end
	if FFlagSignalsNavHomeFlowBegin then
		beginHomeVisitIfHome(p) -- inferred equivalent call
	end
	AppNavigationRegistry.get().dispatch(RoactNavigation.Actions.navigate(p))
end

local function fromWebView(p, flag: boolean?)
	if isNavigationLocked(flag) then -- inferred equivalent call
		return
	end
	if trackStart then
		trackStart("NavigateTo_" .. p.routeName, true)
	end
	if FFlagSignalsNavHomeFlowBegin then
		beginHomeVisitIfHome(p) -- inferred equivalent call
	end
	AppNavigationRegistry.get().dispatch(RoactNavigation.StackActions.replace(p))
end

local function resetStack(list, p, flag: boolean?)
	if isNavigationLocked(flag) then -- inferred equivalent call
		return
	end
	local actions = {}
	local wrapAction = if p then p.wrapAction else nil

	for _, item in list do
		local action = RoactNavigation.Actions.navigate(item)
		if wrapAction then
			action = wrapAction(action, item) or action
		end
		table.insert(actions, action)
	end

	if trackStart then
		local item = list[#list]
		if item then
			trackStart("NavigateTo_" .. item.routeName, true)
		end
	end
	if FFlagSignalsNavHomeFlowBegin then
		beginHomeVisitIfHome(list[#list]) -- inferred equivalent call
	end

	AppNavigationRegistry.get().dispatch(RoactNavigation.StackActions.reset({
		index = #actions,
		actions = actions,
	}))
end

return {
	back = back,
	down = down,
	to = to,
	sideways = sideways,
	fromWebView = fromWebView,
	resetStack = resetStack,
	fromLegacyPage = fromLegacyPage,
}