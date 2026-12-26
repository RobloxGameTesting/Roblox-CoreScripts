local NavigationRodux = script:FindFirstAncestor("NavigationRodux")
local parent = NavigationRodux.Parent

local Cryo = require(parent.Cryo)
local Navigation = require(parent.Navigation)
local getActiveRoutes = Navigation.getActiveRoutes
local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage
local SharedFlags = require(parent.SharedFlags)
local FFlagAppIaHomeSubTab = SharedFlags.FFlagAppIaHomeSubTab

local types = require(NavigationRodux.types)
local Constants = require(NavigationRodux.Constants)

local function legacyRouteFilter(p): boolean
	return p.routeName ~= Constants.TempRnSwitchNavigatorName and p.key ~= "StackRouterRoot"
end

local function getLegacyPageFromRoactNavigationRoute(route)
	return Cryo.Dictionary.join(route.params or {}, {
		name = route.routeName,
		rnKey = route.key,
	})
end

local function getLegacyRouteFromRoactNavigationState(p)
	return Cryo.List.map(
		Cryo.List.filter(getActiveRoutes(p), legacyRouteFilter),
		getLegacyPageFromRoactNavigationRoute
	)
end

local function getLegacyHistoryFromRoactNavigationState(p)
	local legacyHistory = {}

	for i = 1, p.index do
		local route = p.routes[i]
		if route.routes and route.routeName == Constants.TempRnSwitchNavigatorName then
			route = route.routes[route.index]
		end

		if FFlagAppIaHomeSubTab and route.routes and route.routeName == Constants.HomeContainerName then
			route = route.routes[route.index]
		end

		local legacyPage = getLegacyPageFromRoactNavigationRoute(route)
		legacyHistory[i] = Cryo.List.join(legacyHistory[i - 1] or {}, { legacyPage })
	end

	return legacyHistory
end

local function getTabNavigatorState(data) -- 1 equivalent call inferred from this helper
	if data.routeName == Constants.TempRnSwitchNavigatorName then
		return data
	end

	local route = data.routes[data.index]
	if route.routes then
		return getTabNavigatorState(route)
	end

	return nil
end

local function getCurrentTabName(data)
	local tabNavigatorState = getTabNavigatorState(data) -- inferred equivalent call
	if tabNavigatorState ~= nil then
		return tabNavigatorState.routes[tabNavigatorState.index].routeName
	end
	return AppPage.None
end

return {
	getLegacyPageFromRoactNavigationRoute = getLegacyPageFromRoactNavigationRoute,
	getLegacyRouteFromRoactNavigationState = getLegacyRouteFromRoactNavigationState,
	getLegacyHistoryFromRoactNavigationState = getLegacyHistoryFromRoactNavigationState,
	getCurrentTabName = getCurrentTabName,
}