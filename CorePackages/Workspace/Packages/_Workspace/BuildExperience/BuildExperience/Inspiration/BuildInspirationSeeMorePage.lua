local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local AppPage = require(parent.RobloxAppEnums).AppPage
local CompositionTags = require(parent.AppComposition).CompositionTags
local SduiSharedUtilities = require(parent.SduiSharedUtilities)

local BuildInspirationConstants = require(script.Parent.BuildInspirationConstants)
local createBuildInspirationPageTimer = require(script.Parent.createBuildInspirationPageTimer)
local fetchBuildInspirationSeeMorePage = require(script.Parent.fetchBuildInspirationSeeMorePage)
local getBuildInspirationSeeMorePageKey = require(script.Parent.getBuildInspirationSeeMorePageKey)
local useBuildInspirationPageScope = require(script.Parent.useBuildInspirationPageScope)

local SduiPageEntryPoint = SduiSharedUtilities.SduiPageEntryPoint

local function BuildInspirationSeeMorePage(props)
	local sort = props.sort
	local buildInspirationSeeMorePageKey = getBuildInspirationSeeMorePageKey(sort)

	useBuildInspirationPageScope(buildInspirationSeeMorePageKey, { onOpenChat = props.onOpenChat })

	local buildInspirationPageTimer = React.useMemo(function()
		return createBuildInspirationPageTimer(
			buildInspirationSeeMorePageKey,
			BuildInspirationConstants.SeeMoreSurfaceLoadTimeEventName,
			"mount"
		)
	end, { buildInspirationSeeMorePageKey })

	React.useEffect(function()
		fetchBuildInspirationSeeMorePage(sort, buildInspirationPageTimer)
	end, { sort, buildInspirationPageTimer })

	local refresh = React.useCallback(function()
		local buildInspirationPageTimer = createBuildInspirationPageTimer(
			buildInspirationSeeMorePageKey,
			BuildInspirationConstants.SeeMoreSurfaceLoadTimeEventName,
			"refresh"
		)
		return fetchBuildInspirationSeeMorePage(sort, buildInspirationPageTimer, true):finally(buildInspirationPageTimer.logRefreshComplete)
	end, { buildInspirationSeeMorePageKey, sort })

	return React.createElement(SduiPageEntryPoint, {
		appPage = AppPage.Build,

		routeName = BuildInspirationConstants.SeeMoreScreen,
		configKey = buildInspirationSeeMorePageKey,
		pageTimer = buildInspirationPageTimer,
		refresh = refresh,
		includeNavigationHeaderBar = true,

		onCloseActivated = props.onClose,
		layoutTag = CompositionTags.Layout.Detail,
		contentTag = CompositionTags.ContentRegion.Body,
		scrollPerformanceIntervalName = BuildInspirationConstants.SeeMoreScrollPerformanceIntervalName,
	})
end

return React.memo(BuildInspirationSeeMorePage)