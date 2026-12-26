local NavigationRodux = script:FindFirstAncestor("NavigationRodux")
local parent = NavigationRodux.Parent

local Cryo = require(parent.Cryo)
local tutils = require(parent.tutils)
local Navigation = require(parent.Navigation)
local getCurrentRouteState = Navigation.getCurrentRouteState
local getCurrentNavigationState = Navigation.getCurrentNavigationState
local Signals = require(parent.Signals)

local SharedFlags = require(parent.SharedFlags)
local FFlagAppIaHomeSubTab = SharedFlags.FFlagAppIaHomeSubTab
local FFlagSignalsNavProjected = SharedFlags.FFlagSignalsNavProjected
local FFlagSignalsNavP3Final = SharedFlags.FFlagSignalsNavP3Final
local FFlagSignalsNavP2NavigationPrimitives = SharedFlags.FFlagSignalsNavP2NavigationPrimitives

local Constants = require(NavigationRodux.Constants)
local types = require(NavigationRodux.types)

local Utils = require(script.Parent.Utils)
local getLegacyPageFromRoactNavigationRoute = Utils.getLegacyPageFromRoactNavigationRoute
local getLegacyRouteFromRoactNavigationState = Utils.getLegacyRouteFromRoactNavigationState

local function legacyPageEqual(item, item2) -- 1 equivalent call inferred from this helper
	return tutils.shallowEqual(item, item2)
end

local function legacyRouteEqual(list, list2): boolean
	if list == list2 then
		return true
	end
	if list == nil or list2 == nil or #list ~= #list2 then
		return false
	end
	for i = 1, #list do
		if not legacyPageEqual(list[i], list2[i]) then -- inferred equivalent call
			return false
		end
	end
	return true
end

local function legacyHistoryEqual(list, list2): boolean
	if list == list2 then
		return true
	end
	if list == nil or list2 == nil or #list ~= #list2 then
		return false
	end
	for i = 1, #list do
		if not legacyRouteEqual(list[i], list2[i]) then
			return false
		end
	end
	return true
end

local function routeStateEqual(a, b)
	if a == b then
		return true
	end
	if type(a) ~= "table" or type(b) ~= "table" then
		return false
	end

	return a.routeName == b.routeName and a.key == b.key and tutils.shallowEqual(a.params or {}, b.params or {})
end

local function createLegacyNavigationStore(p)
	local computed = Signals.createComputed(function(p2)
		local result = {}

		local state = p.getState(p2)

		for i = 1, state.index do
			local route = state.routes[i]
			if route.routes and route.routeName == Constants.TempRnSwitchNavigatorName then
				route = route.routes[route.index]
			end

			if FFlagAppIaHomeSubTab and route.routes and route.routeName == Constants.HomeContainerName then
				route = route.routes[route.index]
			end

			local legacyPage = getLegacyPageFromRoactNavigationRoute(route)
			table.insert(result, Cryo.List.join(result[i - 1] or {}, { legacyPage }))
		end

		return result
	end, if FFlagSignalsNavP3Final then legacyHistoryEqual else nil)

	local computed2 = Signals.createComputed(function(p2)
		local state = p.getState(p2)
		return getLegacyRouteFromRoactNavigationState(state)
	end, if FFlagSignalsNavP3Final then legacyRouteEqual else nil)

	local computed3 = Signals.createComputed(function(p2)
		if FFlagSignalsNavProjected then
			local state = p.getState(p2)
			return (getCurrentNavigationState(state))
		end
		local navigation = p.getNavigation(p2)
		return (getCurrentRouteState(navigation))
	end, if FFlagSignalsNavP3Final then routeStateEqual else nil)

	local computed4 = Signals.createComputed(function(p)
		local result = computed(p)
		return result[#result]
	end, if FFlagSignalsNavP3Final then legacyRouteEqual else nil)

	local computed5 = Signals.createComputed(function(p)
		local result = computed(p)
		local entry = result[#result]
		return entry[#entry]
	end, if FFlagSignalsNavP3Final then legacyPageEqual else nil)

	local computed6 = if FFlagSignalsNavP2NavigationPrimitives
		then Signals.createComputed(function(p)
			local result = computed(p)
			local entry = result[#result]
			return entry[#entry].name
		end)
		else nil

	local dict = {}
	local function getIsCurrentPageSignal(key: string)
		local entry = dict[key]
		if entry then
			return entry
		end
		local computed = Signals.createComputed(function(p)
			return computed6(p) == key
		end)
		dict[key] = computed
		return computed
	end

	local byName = {}
	local function getRouteContainsPageSignal(name: string)
		local entry = byName[name]
		if entry then
			return entry
		end
		local computed = Signals.createComputed(function(p): boolean
			local result = computed2(p)
			if result then
				for _, v in result do
					if v.name == name then
						return true
					end
				end
			end
			return false
		end)
		byName[name] = computed
		return computed
	end

	local computed7 = if FFlagSignalsNavP2NavigationPrimitives
		then Signals.createComputed(function(p)
			local result = computed(p)
			local entry = result[#result]
			return entry[1].name
		end)
		else nil

	local computed8 = if FFlagSignalsNavP2NavigationPrimitives
		then Signals.createComputed(function(p): boolean
			local result = computed(p)
			local entry = result[#result]
			return #entry > 1
		end)
		else nil

	local computed9 = if FFlagSignalsNavP2NavigationPrimitives
		then Signals.createComputed(function(p)
			local result = computed(p)
			local entry = result[#result]
			return #entry
		end)
		else nil

	local computed10 = if FFlagSignalsNavP2NavigationPrimitives
		then Signals.createComputed(function(p)
			local result = computed3(p)
			return result.key or ""
		end)
		else nil

	return {
		getHistory = computed,
		getCurrentRoute = computed3,
		getCurrentLegacyRoute = computed4,
		getCurrentPage = computed5,
		getCurrentPageName = computed6,
		getIsCurrentPageSignal = getIsCurrentPageSignal,
		getRouteContainsPageSignal = getRouteContainsPageSignal,
		getCurrentTabName = computed7,
		getCanGoBack = computed8,
		getRouteDepth = computed9,
		getCurrentRouteKey = computed10,
	}
end

return createLegacyNavigationStore