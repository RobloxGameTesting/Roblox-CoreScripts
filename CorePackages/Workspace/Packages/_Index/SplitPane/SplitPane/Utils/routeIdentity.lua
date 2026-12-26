local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local SharedFlags = require(parent.SharedFlags)
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch

local Navigation = require(parent.Navigation)
local RobloxAppNavigation = require(parent.RobloxAppNavigation)
local AppNavigationRegistry = RobloxAppNavigation.AppNavigationRegistry

local function readNavState(object) -- 2 equivalent calls inferred from this helper
	if FFlagSignalsNavP3Dispatch then
		if AppNavigationRegistry.isRegistered() then
			return AppNavigationRegistry.get().getState(false)
		end
		return nil
	end
	local navigation = object:getState().Navigation
	return if navigation ~= nil then navigation.roactNavigationState else nil
end

local function matchesIdentity(p, p2): boolean -- 1 equivalent call inferred from this helper
	if p.routeName ~= p2.name then
		return false
	end
	local params = p.params
	return tostring(if params ~= nil then params.detail else nil) == tostring(p2.detail)
end

local function findOnFocusedPath(navState, callback)
	local currentNavState = navState
	while currentNavState ~= nil do
		if callback(currentNavState) then
			return currentNavState
		end
		local routes = currentNavState.routes
		if routes == nil then
			return nil
		end
		currentNavState = routes[currentNavState.index]
	end
	return nil
end

local function findOpenRouteIdentity(object, p)
	return findOnFocusedPath(readNavState(object), function(p2) -- inferred equivalent call
		return matchesIdentity(p2, p) -- inferred equivalent call
	end)
end

local function snapshotRouteKeys(object)
	local set = {}
	local function visit(navState) -- 1 equivalent call inferred from this helper
		if navState == nil then
			return
		end
		if navState.key ~= nil then
			set[navState.key] = true
		end
		if navState.routes ~= nil then
			for _, route in navState.routes do
				visit(route)
			end
		end
	end

	visit(readNavState(object)) -- inferred equivalent call

	return set
end

return {
	findOnFocusedPath = findOnFocusedPath,
	findOpenRouteIdentity = findOpenRouteIdentity,
	snapshotRouteKeys = snapshotRouteKeys,
}