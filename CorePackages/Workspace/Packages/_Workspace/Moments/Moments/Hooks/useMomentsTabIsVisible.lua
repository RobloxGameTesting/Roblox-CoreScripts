local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local NavigationRodux = require(parent.NavigationRodux)
local Selectors = NavigationRodux.Selectors
local SharedFlags = require(parent.SharedFlags)
local FFlagUseNavigationSelectors = SharedFlags.FFlagUseNavigationSelectors
local FFlagSignalsNavP3hMisc = SharedFlags.FFlagSignalsNavP3hMisc
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useSignalState = require(parent.SignalsReact).useSignalState
local React = require(parent.React)

local getLegacyNavigationStore = if FFlagSignalsNavP3hMisc then NavigationRodux.GetLegacyNavigationStore else nil

local isNavigationAvailable =
	if FFlagSignalsNavP3hMisc then require(parent.RobloxAppNavigation).isNavigationAvailable else nil

local function routeContainsMoments(items): boolean
	if type(items) ~= "table" then
		return false
	end
	for _, item in items do
		if type(item) == "table" and item.name == AppPage.Moments then
			return true
		end
	end
	return false
end

local function useMomentsTabIsVisible()
	if FFlagSignalsNavP3hMisc then
		local legacyNavigationStore = getLegacyNavigationStore(false)
		local routeContainsPageSignal = React.useMemo(function()
			return legacyNavigationStore.getRouteContainsPageSignal(AppPage.Moments)
		end, {})
		local signalState = useSignalState(routeContainsPageSignal)

		if not isNavigationAvailable() then
			return true
		end
		return signalState
	end
	return useSelector(function(p)
		if not p.Navigation then
			return true
		end
		if FFlagUseNavigationSelectors then
			return routeContainsMoments(Selectors.selectCurrentLegacyRoute(p))
		end
		local history = p.Navigation.history
		if not history then
			return false
		end
		local items = history[#history]
		return routeContainsMoments(items)
	end)
end

return useMomentsTabIsVisible