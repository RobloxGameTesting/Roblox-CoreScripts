local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local SharedFlags = require(parent.SharedFlags)
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch

local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown

local RobloxAppNavigation = require(parent.RobloxAppNavigation)
local NavigationCommands = RobloxAppNavigation.NavigationCommands
local AppNavigationRegistry = RobloxAppNavigation.AppNavigationRegistry

local createNavigationHandle = require(script.Parent.Parent.Utils.createNavigationHandle)
local routeIdentity = require(script.Parent.Parent.Utils.routeIdentity)

return function(p, p2)
	return function(object)
		local deduplicate = p2 ~= nil and p2.deduplicate == true
		local bypassNavigationLock = if p2 ~= nil then p2.bypassNavigationLock else nil

		local function matchesIdentity(p3): boolean -- 1 equivalent call inferred from this helper
			if p3.routeName ~= p.name then
				return false
			end
			local params = p3.params
			return tostring(if params ~= nil then params.detail else nil) == tostring(p.detail)
		end

		if deduplicate then
			local openRouteIdentity = routeIdentity.findOpenRouteIdentity(object, p)
			if openRouteIdentity ~= nil then
				local v
				if FFlagSignalsNavP3Dispatch then
					v = createNavigationHandle.new(AppNavigationRegistry.get().getState, openRouteIdentity.key)
				else
					v = createNavigationHandle.fromRoduxStore(object, openRouteIdentity.key)
				end

				v.deduplicated = true
				return v
			end
		end

		local snapshotRouteKeys = routeIdentity.snapshotRouteKeys(object)
		local function matchesNewPush(p)
			return matchesIdentity(p) and snapshotRouteKeys[p.key] == nil -- inferred equivalent call
		end

		if FFlagSignalsNavP3Dispatch then
			NavigationCommands.down(NavigationCommands.fromLegacyPage(p), bypassNavigationLock)
			if not AppNavigationRegistry.isRegistered() then
				return nil
			end

			return createNavigationHandle.new(AppNavigationRegistry.get().getState, matchesNewPush)
		end

		object:dispatch(navigateDown(p, bypassNavigationLock))

		return createNavigationHandle.fromRoduxStore(object, matchesNewPush)
	end
end