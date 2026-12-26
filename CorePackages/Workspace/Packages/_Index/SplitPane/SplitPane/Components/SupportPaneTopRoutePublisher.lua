local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local React = require(parent.React)

local SplitPaneStore = require(script.Parent.Parent.Stores.SplitPaneStore)
local routeIdentityMatches = require(script.Parent.Parent.Utils.routeIdentityMatches)

local function SupportPaneTopRoutePublisher(p)
	local routeState = p.routeState
	React.useEffect(function()
		if routeState == nil then
			return
		end
		local store = SplitPaneStore.getStore()
		local function supportPaneTopRouteMatcher(p: string, p2)
			return routeIdentityMatches(routeState, p, p2)
		end
		local supportPaneTopRouteKey = routeState.key
		store.setSupportPaneTopRouteMatcher(supportPaneTopRouteMatcher)
		store.setSupportPaneTopRouteKey(supportPaneTopRouteKey)
		return function()
			if store.getSupportPaneTopRouteMatcher(false) == supportPaneTopRouteMatcher then
				store.setSupportPaneTopRouteMatcher(nil)
			end
			if store.getSupportPaneTopRouteKey(false) == supportPaneTopRouteKey then
				store.setSupportPaneTopRouteKey(nil)
			end
		end
	end, { routeState })
	return nil
end

return SupportPaneTopRoutePublisher