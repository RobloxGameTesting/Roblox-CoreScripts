local DiscoveryAvailability = script:FindFirstAncestor("DiscoveryAvailability")
local parent = DiscoveryAvailability.Parent
local React = require(parent.React)

local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local NavigationRodux = require(parent.NavigationRodux)
local selectCurrentRoactNavigationRoute = NavigationRodux.Selectors.selectCurrentRoactNavigationRoute
local GetLegacyNavigationStore = NavigationRodux.GetLegacyNavigationStore
local SharedFlags = require(parent.SharedFlags)
local FFlagSignalsNavP3fGameDetails = SharedFlags.FFlagSignalsNavP3fGameDetails
local FFlagUseSignalsForStartup = SharedFlags.FFlagUseSignalsForStartup
local FFlagLuaAppEnableSduiHomePage = SharedFlags.FFlagLuaAppEnableSduiHomePage

local getStartupStore = if FFlagUseSignalsForStartup then require(parent.StartupStore).GetStartupStore else nil

local AppPage = require(parent.RobloxAppEnums).AppPage
local retrievalStatus = require(parent.Http).Enum.RetrievalStatus
local RobloxAppHooks = require(parent.RobloxAppHooks)
local LuauPolyfill = require(parent.LuauPolyfill)
local Promise = require(parent.Promise)
local SignalsReact = require(parent.SignalsReact)
local Signals = require(parent.Signals)
local Signals2 = require(DiscoveryAvailability.Signals)
local useRoactService = RobloxAppHooks.useRoactService
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local AppOmniRecommendationsRequest = require(parent.RoactServiceTags).AppOmniRecommendationsRequest
local AppLogging = require(parent.RoactServiceTags).AppLogging
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local DiscoveryTypes = require(parent.DiscoveryTypes)
local OmniFeedConstants = DiscoveryTypes.OmniFeedConstants

local function useClientCacheFallbackBannerConfig(callback, callback2)
	local dispatch = useDispatch()
	local v
	local signalState
	if FFlagSignalsNavP3fGameDetails then
		local computed = React.useMemo(function()
			return Signals.createComputed(function(p): boolean
				local currentRoute = GetLegacyNavigationStore(false).getCurrentRoute(p)
				local v = if currentRoute then currentRoute.routeName else AppPage.Home
				local homePageDataSource = Signals2.getCacheStore().getHomePageDataSource(p)
				return v == AppPage.Home and homePageDataSource == "Cache"
			end)
		end, {})
		signalState = SignalsReact.useSignalState(computed)
	else
		local result = useSelector(selectCurrentRoactNavigationRoute)
		v = if result then result.routeName else AppPage.Home
	end

	local roactService = useRoactService(RoactNetworking)
	local roactService2 = useRoactService(AppOmniRecommendationsRequest)
	local roactService3 = useRoactService(AppLogging)

	local done = if FFlagUseSignalsForStartup
		then SignalsReact.useSignalState(getStartupStore(false).getHomePageDataStatus)
		else useSelector(function(p)
			return p.Startup.HomePageDataStatus
		end)

	local signalState2 = SignalsReact.useSignalState(Signals2.getCacheStore().getHomePageDataSource)

	local shouldShowBanner
	if FFlagSignalsNavP3fGameDetails then
		shouldShowBanner = signalState and done == retrievalStatus.Done
	else
		shouldShowBanner = v == AppPage.Home and done == retrievalStatus.Done and signalState2 == "Cache"
	end

	local onRefreshButtonClick = React.useCallback(
		function()
			local isHome

			if FFlagSignalsNavP3fGameDetails then
				local currentRoute = GetLegacyNavigationStore(false).getCurrentRoute(false)
				isHome = (if currentRoute then currentRoute.routeName else AppPage.Home) == AppPage.Home
			else
				isHome = v == AppPage.Home
			end
			if isHome then
				if FFlagLuaAppEnableSduiHomePage then
					local result = callback2()
					if result then
						return result:catch(function(err)
							DiscoveryEventErrorLogger.reportError(
								"ClientCacheFallbackBannerRefreshError",
								"Error refreshing SDUI home page"
							)
							return Promise.reject(err)
						end)
					end
					return Promise.resolve()
				end
				return dispatch(
					callback(
						roactService,
						roactService2,
						AppPage.Home,
						nil,
						nil,
						OmniFeedConstants.OmniRecommendationsRequestIntent.ManualRefresh,
						roactService3
					)
				):catch(function(err)
					DiscoveryEventErrorLogger.reportError(
						"ClientCacheFallbackBannerRefreshError",
						"Error refreshing omni recommendations"
					)
					return Promise.reject(err)
				end)
			end

			DiscoveryEventErrorLogger.reportError(
				"ClientCacheFallbackBannerRefreshError",
				"Current page is not the home page"
			)
			return Promise.reject()
		end,
		{
			dispatch,
			roactService,
			roactService2,
			roactService3,
			v,
			if FFlagLuaAppEnableSduiHomePage then callback else nil,
			if FFlagLuaAppEnableSduiHomePage then callback2 else nil,
		}
	)

	return {
		shouldShowBanner = shouldShowBanner,
		onRefreshButtonClick = onRefreshButtonClick,
	}
end

return useClientCacheFallbackBannerConfig