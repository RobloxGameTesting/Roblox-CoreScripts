local NavigationRodux = script:FindFirstAncestor("NavigationRodux")
local parent = NavigationRodux.Parent

local Navigation = require(parent.Navigation)
local getCurrentRouteState = Navigation.getCurrentRouteState
local RoactNavigation = require(parent.RoactNavigation)
local Actions = RoactNavigation.Actions
local StackActions = RoactNavigation.StackActions
local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage

local Constants = require(NavigationRodux.Constants)
local types = require(NavigationRodux.types)
local Utils = require(NavigationRodux.Utils)
local getLegacyRouteFromRoactNavigationState = Utils.getLegacyRouteFromRoactNavigationState

local createMockStackState = Navigation.TestUtils.createMockStackState
local createMockScreenState = Navigation.TestUtils.createMockScreenState

local function createMockReducerStateFromRouteState(mockRouteStateFromPages)
	local legacyRoute = getLegacyRouteFromRoactNavigationState(mockRouteStateFromPages)
	return {
		history = { legacyRoute },
		currentRoute = getCurrentRouteState({ state = mockRouteStateFromPages }),
		roactNavigationState = mockRouteStateFromPages,
		lockNavigationActions = false,
		backNavigationDisableCounter = 0,
	}
end

local function createMockRouteStateFromPages(items)
	local mockScreenStates = {}
	for _, item in items do
		table.insert(mockScreenStates, createMockScreenState(item.name, item))
	end
	return createMockStackState("StackRouterRoot", mockScreenStates)
end

local function createMockNavigationState(...)
	local list = {}
	for _, name in { ... } do
		table.insert(list, { name = name })
	end
	local mockRouteStateFromPages = createMockRouteStateFromPages(list)
	return createMockReducerStateFromRouteState(mockRouteStateFromPages)
end

local routeNameSet = {
	[AppPage.Home] = true,
	[AppPage.Games] = true,
	[AppPage.Moments] = true,
	[AppPage.AvatarExperienceRoot] = true,
	[AppPage.Chat] = true,
	[AppPage.More] = true,
}

local function navigateToRoute(p, routeNames)
	local actions = {}
	for _, routeName in routeNames do
		local routeName2 = if typeof(routeName) == "string" then { routeName = routeName } else routeName
		local action = Actions.navigate(routeName2)
		if routeNameSet[routeName2.routeName] then
			action = Actions.navigate({
				routeName = Constants.TempRnSwitchNavigatorName,
				action = action,
				key = Constants.TempRnSwitchNavigatorName,
			})
		end
		table.insert(actions, action)
	end
	p.dispatch(StackActions.reset({
		index = #actions,
		actions = actions,
	}))
end

local function resetNavigation(p, list)
	p.notifyEvents()
	if list == nil or #list == 0 then
		p.dispatch({ type = "RESET_NAVIGATION_FOR_TESTING_ONLY__DO_NOT_USE_IN_PRODUCTION" })
		return
	end

	navigateToRoute(p, list)
	p.notifyEvents()
end

return {
	createMockReducerStateFromRouteState = createMockReducerStateFromRouteState,
	createMockRouteStateFromPages = createMockRouteStateFromPages,
	createMockNavigationState = createMockNavigationState,
	resetNavigation = resetNavigation,
	createMockStackState = createMockStackState,
	createMockSwitchState = Navigation.TestUtils.createMockSwitchState,
	createMockScreenState = createMockScreenState,
}