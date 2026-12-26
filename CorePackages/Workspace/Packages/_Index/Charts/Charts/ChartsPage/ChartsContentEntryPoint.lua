local Charts = script:FindFirstAncestor("Charts")
local parent = Charts.Parent

local Navigation = require(parent.Navigation)
local React = require(parent.React)
local AppPage = require(parent.RobloxAppEnums).AppPage
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local CompositionTags = require(parent.AppComposition).CompositionTags

local SduiPageEntryPoint = SduiSharedUtilities.SduiPageEntryPoint
local SduiSurfaceLoadTimeTracker = SduiSharedUtilities.SduiSurfaceLoadTimeTracker
local getSduiClientPageScope = SduiSharedUtilities.getSduiClientPageScope
local usePageScopeRef = SduiSharedUtilities.usePageScopeRef
local fetchChartsPage = require(Charts.ChartsPage.fetchChartsPage)
local ChartsConstants = require(Charts.ChartsPage.ChartsConstants)

local function getFromPropsOrNavigationParams(props, key: string) -- 1 equivalent call inferred from this helper
	return props[key] or props.navigation and props.navigation.getParam(key)
end

local function ChartsContentEntryPoint(props)
	local configKey = ChartsConstants.ConfigKey
	local pageTimer = getFromPropsOrNavigationParams(props, "pageTimer") -- inferred equivalent call
	usePageScopeRef(configKey)
	local pageTimer2 = React.useMemo(function()
		if pageTimer then
			getSduiClientPageScope(configKey).set(
				SduiSurfaceLoadTimeTracker.SURFACE_LOAD_TIME_PAGE_SCOPE_KEY,
				pageTimer
			)
			return pageTimer
		end
		local loadTimerWithSurfaceLoadTime = SduiSurfaceLoadTimeTracker.createLoadTimerWithSurfaceLoadTime(configKey, {
			eventName = ChartsConstants.SurfaceLoadTimeEventName,
			metadata = { page = "mount" },
		})

		loadTimerWithSurfaceLoadTime.start("mount")
		getSduiClientPageScope(configKey).set(
			SduiSurfaceLoadTimeTracker.SURFACE_LOAD_TIME_PAGE_SCOPE_KEY,
			loadTimerWithSurfaceLoadTime
		)
		return loadTimerWithSurfaceLoadTime
	end, { configKey, pageTimer })

	React.useEffect(function()
		fetchChartsPage(pageTimer2)
	end, { configKey, pageTimer2 })

	local refresh = React.useCallback(function()
		local loadTimerWithSurfaceLoadTime = SduiSurfaceLoadTimeTracker.createLoadTimerWithSurfaceLoadTime(configKey, {
			eventName = ChartsConstants.SurfaceLoadTimeEventName,
			metadata = { page = "refresh" },
		})

		loadTimerWithSurfaceLoadTime.start("refresh")
		return fetchChartsPage(loadTimerWithSurfaceLoadTime, true)
	end, { configKey })

	return React.createElement(SduiPageEntryPoint, {
		appPage = AppPage.Games,
		configKey = configKey,
		pageTimer = pageTimer2,
		refresh = refresh,
		includeNavigationHeaderBar = false,
		contentTag = CompositionTags.ContentRegion.Body,
		stickyContentTag = CompositionTags.ContentRegion.Header,
		scrollPerformanceIntervalName = ChartsConstants.ScrollPerformanceIntervalName,
		pageTopPadding = props.pageTopPadding,
		feedTopMargin = props.feedTopMargin,
		scrollAway = props.scrollAway,
		backgroundStyle = props.backgroundStyle,
		feedBackgroundStyle = props.backgroundStyle,
	})
end

return React.memo(ChartsContentEntryPoint)