local Charts = script:FindFirstAncestor("Charts")
local parent = Charts.Parent

local Navigation = require(parent.Navigation)
local React = require(parent.React)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local CompositionTags = require(parent.AppComposition).CompositionTags

local AppPage = RobloxAppEnums.AppPage
local FFlagSduiChartsSeeAllLogExposure = require(Charts.Flags.FFlagSduiChartsSeeAllLogExposure)

local SduiPageEntryPoint = SduiSharedUtilities.SduiPageEntryPoint
local SduiSurfaceLoadTimeTracker = SduiSharedUtilities.SduiSurfaceLoadTimeTracker
local getSduiClientPageScope = SduiSharedUtilities.getSduiClientPageScope
local usePageScopeRef = SduiSharedUtilities.usePageScopeRef
local ChartsConstants = require(Charts.ChartsPage.ChartsConstants)
local ChartsPageScopeFields = require(Charts.ChartsPage.ChartsPageScopeFields)
local ChartsSortDetailConstants = require(Charts.ChartsSortDetailPage.ChartsSortDetailConstants)
local ChartsSortDetailScopeFields = require(Charts.ChartsSortDetailPage.ChartsSortDetailScopeFields)
local fetchChartsSortDetail = require(Charts.ChartsSortDetailPage.fetchChartsSortDetail)
local getChartsSortDetailPageKey = require(Charts.ChartsSortDetailPage.getChartsSortDetailPageKey)

local logChartsSeeAllExposure =
	if FFlagSduiChartsSeeAllLogExposure then require(Charts.ChartsSortDetailPage.logChartsSeeAllExposure) else nil

local function getFromPropsOrNavigationParams(props, key: string) -- 2 equivalent calls inferred from this helper
	return props[key] or props.navigation and props.navigation.getParam(key)
end

local function ChartsSortDetailPage(props)
	local sortId = getFromPropsOrNavigationParams(props, "sortId") -- inferred equivalent call
	local result = React.useMemo(function()
		return getSduiClientPageScope(ChartsConstants.ConfigKey).get(ChartsPageScopeFields.FilterSelections)
	end, {})
	local chartsSortDetailPageKey = getChartsSortDetailPageKey(sortId, nil, result)
	local pageTimer = getFromPropsOrNavigationParams(props, "pageTimer") -- inferred equivalent call
	usePageScopeRef(chartsSortDetailPageKey)
	React.useMemo(function()
		getSduiClientPageScope(chartsSortDetailPageKey).set(ChartsSortDetailScopeFields.SelectedSortId, sortId)
	end, { chartsSortDetailPageKey, sortId })

	local pageTimer2 = React.useMemo(function()
		local v = pageTimer or SduiSurfaceLoadTimeTracker.createLoadTimerWithSurfaceLoadTime(chartsSortDetailPageKey, {
			eventName = ChartsSortDetailConstants.SurfaceLoadTimeEventName,
			metadata = { page = "mount" },
		})

		getSduiClientPageScope(chartsSortDetailPageKey).set(
			SduiSurfaceLoadTimeTracker.SURFACE_LOAD_TIME_PAGE_SCOPE_KEY,
			v
		)
		return v
	end, { chartsSortDetailPageKey, pageTimer })

	React.useEffect(function()
		if sortId then
			fetchChartsSortDetail(sortId, pageTimer2)
		end
	end, { sortId, pageTimer2 })

	if FFlagSduiChartsSeeAllLogExposure then
		React.useEffect(function()
			if sortId then
				logChartsSeeAllExposure()
			end
		end, {})
	end

	local refresh = React.useCallback(function()
		if sortId then
			local loadTimerWithSurfaceLoadTime = SduiSurfaceLoadTimeTracker.createLoadTimerWithSurfaceLoadTime(
				chartsSortDetailPageKey,
				{
					eventName = ChartsSortDetailConstants.SurfaceLoadTimeEventName,
					metadata = { page = "refresh" },
				}
			)

			loadTimerWithSurfaceLoadTime.start("refresh")
			fetchChartsSortDetail(sortId, loadTimerWithSurfaceLoadTime)
		end
	end, { sortId, chartsSortDetailPageKey })

	local additionalAnalyticsData = React.useMemo(function()
		if props.pageContext then
			return { pageContext = props.pageContext }
		end
		return nil
	end, { props.pageContext })

	if sortId == nil then
		return nil
	end

	return React.createElement(SduiPageEntryPoint, {
		appPage = props.pageContext or AppPage.Games,
		routeName = AppPage.GamesList,
		configKey = chartsSortDetailPageKey,
		pageTimer = pageTimer2,
		includeNavigationHeaderBar = false,
		refresh = refresh,
		contentTag = CompositionTags.ContentRegion.Body,
		stickyContentTag = CompositionTags.ContentRegion.Header,
		additionalAnalyticsData = additionalAnalyticsData,
		pageTopPadding = props.pageTopPadding,
		backgroundStyle = props.backgroundStyle,
		feedBackgroundStyle = props.backgroundStyle,
	})
end

return React.memo(ChartsSortDetailPage)