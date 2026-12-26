local Home = script:FindFirstAncestor("Home")
local parent = Home.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local LoggingProtocol = require(parent.LoggingProtocol)
local Navigation = require(parent.Navigation)
local React = require(parent.React)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local sortDeeplinkFailureCounter = require(parent.DiscoveryAnalytics).Events.sortDeeplinkFailureCounter

local buildHomeSortDetailPageEntry = require(Home.HomeSortDetailPage.buildHomeSortDetailPageEntry)
local fetchHomeSortDetail = require(Home.HomeSortDetailPage.fetchHomeSortDetail)
local getHomeSortDetailPageKey = require(Home.HomeSortDetailPage.getHomeSortDetailPageKey)
local HomeConstants = require(Home.HomeConstants)
local HomeSortDetailConstants = require(Home.HomeSortDetailPage.HomeSortDetailConstants)
local HomeSortDetailScopeFields = require(Home.HomeSortDetailPage.HomeSortDetailScopeFields)
local fetchHomePage = require(Home.fetchHomePage)
local refreshHomePage = require(Home.refreshHomePage)

local SduiPageWrapperEntryPoint = SduiSharedUtilities.SduiPageWrapperEntryPoint
local SduiSurfaceLoadTimeTracker = SduiSharedUtilities.SduiSurfaceLoadTimeTracker
local UiStatus = SduiSharedUtilities.UiStatus
local useInputData = SduiSharedUtilities.useInputData
local usePageScopeRef = SduiSharedUtilities.usePageScopeRef
local useUiStatus = SduiSharedUtilities.useUiStatus

local FFlagLuaAppSduiHomeSortDetailPageContext = require(parent.SharedFlags).FFlagLuaAppSduiHomeSortDetailPageContext

local _ = {
	InvalidSort = "InvalidSort",
	SortTokenFetchFailed = "SortTokenFetchFailed",
}

local function getFromPropsOrNavigationParams(props, key: string) -- 3 equivalent calls inferred from this helper
	return props[key] or props.navigation and props.navigation.getParam(key)
end

local function HomeSortDetailPage(props)
	local sortName = getFromPropsOrNavigationParams(props, "sortId") -- inferred equivalent call
	local sortIndex = getFromPropsOrNavigationParams(props, "sortIndex") -- inferred equivalent call
	local homeSortDetailPageKey = getHomeSortDetailPageKey(sortName, sortIndex)
	local pageTimer = getFromPropsOrNavigationParams(props, "pageTimer") -- inferred equivalent call
	local inputData = useInputData(HomeConstants.ConfigKey, HomeConstants.ContentIdentifier)
	local uiStatus = useUiStatus(HomeConstants.ConfigKey)
	local uiStatus2 = useUiStatus(homeSortDetailPageKey)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(false)

	usePageScopeRef(homeSortDetailPageKey)

	React.useMemo(function()
		local sduiClientPageScope = SduiSharedUtilities.getSduiClientPageScope(homeSortDetailPageKey)
		sduiClientPageScope.set(HomeSortDetailScopeFields.SelectedSortId, sortName)
		sduiClientPageScope.set(HomeSortDetailScopeFields.SelectedSortIndex, sortIndex)
	end, { homeSortDetailPageKey, sortName, sortIndex })

	local pageTimer2 = React.useMemo(function()
		local v = pageTimer
			or SduiSurfaceLoadTimeTracker.createLoadTimerWithSurfaceLoadTime(HomeSortDetailConstants.SurfaceKey, {
				eventName = HomeSortDetailConstants.SurfaceLoadTimeEventName,
				metadata = { page = "mount" },
			})

		SduiSharedUtilities.getSduiClientPageScope(homeSortDetailPageKey).set(
			SduiSurfaceLoadTimeTracker.SURFACE_LOAD_TIME_PAGE_SCOPE_KEY,
			v
		)
		return v
	end, { homeSortDetailPageKey, pageTimer })

	local callback = React.useCallback(function(reason: string)
		if ref2.current then
			return
		end
		ref2.current = true
		LoggingProtocol.default:logRobloxTelemetryCounter(sortDeeplinkFailureCounter, 1, {
			reason = reason,
			sortName = sortName,
			isOmni = true,
		})
		if props.onSortUnavailable then
			props.onSortUnavailable()
		end
	end, { props.onSortUnavailable, sortName })

	React.useEffect(function()
		fetchHomePage(SduiSharedUtilities.SduiLoadTimer.createLoadTimer(HomeConstants.ConfigKey))
	end, {})

	React.useEffect(
		function()
			if sortName == nil then
				callback("InvalidSort")
				return
			end
			if uiStatus == UiStatus.Error then
				callback("SortTokenFetchFailed")
				return
			end
			if uiStatus ~= UiStatus.Resolved or inputData == nil then
				return
			end

			local homeSortDetailPageEntry = buildHomeSortDetailPageEntry(sortName, sortIndex)
			if homeSortDetailPageEntry == nil then
				callback("InvalidSort")
				return
			end
			if ref.current ~= homeSortDetailPageKey then
				ref.current = homeSortDetailPageKey
				local homeSortDetail = fetchHomeSortDetail(sortName, sortIndex, pageTimer2)
				if homeSortDetail == nil then
					callback("SortTokenFetchFailed")
				end
			end
		end,
		{
			homeSortDetailPageKey,
			inputData,
			uiStatus,
			pageTimer2,
			callback,
			sortName,
			sortIndex,
		}
	)

	React.useEffect(
		function()
			if uiStatus2 == UiStatus.Error then
				callback("SortTokenFetchFailed")
				return
			end

			if
				uiStatus2 ~= UiStatus.Resolved
				or uiStatus ~= UiStatus.Resolved
				or inputData == nil
				or sortName == nil
			then
				return
			end

			local homeSortDetailPageEntry = buildHomeSortDetailPageEntry(sortName, sortIndex)
			local sduiApiStore = SduiSharedUtilities.getSduiApiStore()
			local hasRootConfig = sduiApiStore.getRootConfig(homeSortDetailPageKey, false) ~= nil
			if homeSortDetailPageEntry == nil or not hasRootConfig then
				callback("InvalidSort")
			end
		end,
		{
			homeSortDetailPageKey,
			uiStatus2,
			inputData,
			uiStatus,
			callback,
			sortName,
			sortIndex,
		}
	)

	local refresh = React.useCallback(function()
		if sortName == nil then
			return nil
		end

		local loadTimerWithSurfaceLoadTime = SduiSurfaceLoadTimeTracker.createLoadTimerWithSurfaceLoadTime(
			HomeSortDetailConstants.SurfaceKey,
			{
				eventName = HomeSortDetailConstants.SurfaceLoadTimeEventName,
				metadata = { page = "refresh" },
			}
		)

		loadTimerWithSurfaceLoadTime.start("refresh")

		local result = refreshHomePage()
		if result then
			return result:finally(function()
				loadTimerWithSurfaceLoadTime.logRefreshComplete()
			end)
		end
		loadTimerWithSurfaceLoadTime.logRefreshComplete()
		return nil
	end, { sortName })

	if sortName == nil then
		return nil
	end

	return React.createElement(SduiPageWrapperEntryPoint, {
		appPage = if FFlagLuaAppSduiHomeSortDetailPageContext then props.pageContext or AppPage.Home else AppPage.Home,
		routeName = AppPage.GamesList,
		configKey = homeSortDetailPageKey,
		contentIdentifier = HomeSortDetailConstants.Identifier,
		pageTimer = pageTimer2,
		refresh = refresh,
		additionalAnalyticsData = {
			pageContext = props.pageContext or AppPage.Home,
		},
		pageTopPadding = props.pageTopPadding,
		backgroundStyle = props.backgroundStyle,
	})
end

return React.memo(HomeSortDetailPage)