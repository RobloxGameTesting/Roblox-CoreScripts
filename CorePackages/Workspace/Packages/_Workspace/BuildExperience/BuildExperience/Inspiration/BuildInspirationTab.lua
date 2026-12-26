local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local AppPage = require(parent.RobloxAppEnums).AppPage
local CompositionTags = require(parent.AppComposition).CompositionTags
local Foundation = require(parent.Foundation)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)

local BuildNavigationParams = require(BuildExperience.utils.BuildNavigationParams)
local BuildInspirationConstants = require(script.Parent.BuildInspirationConstants)
local fetchBuildInspirationPage = require(script.Parent.fetchBuildInspirationPage)
local createBuildInspirationPageTimer = require(script.Parent.createBuildInspirationPageTimer)
local useBuildInspirationPageScope = require(script.Parent.useBuildInspirationPageScope)

local SduiPageEntryPoint = SduiSharedUtilities.SduiPageEntryPoint
local useTokens = Foundation.Hooks.useTokens

local function BuildInspirationTab(props)
	local configKey = BuildInspirationConstants.ConfigKey
	local tokens = useTokens()
	local state, setState = React.useState(props.isActive)

	useBuildInspirationPageScope(configKey, {
		onOpenChat = props.onOpenChat,
		onOpenSeeMore = props.onOpenSeeMore,
	})

	React.useEffect(function()
		if props.isActive and not state then
			setState(true)
		end
	end, { props.isActive, state })

	local buildInspirationPageTimer = React.useMemo(function()
		if not state then
			return nil
		end
		return createBuildInspirationPageTimer(configKey, BuildInspirationConstants.SurfaceLoadTimeEventName, "mount")
	end, { configKey, state })

	React.useEffect(function()
		if buildInspirationPageTimer then
			fetchBuildInspirationPage(buildInspirationPageTimer)
		end
	end, { buildInspirationPageTimer })

	local refresh = React.useCallback(function()
		local buildInspirationPageTimer = createBuildInspirationPageTimer(
			configKey,
			BuildInspirationConstants.SurfaceLoadTimeEventName,
			"refresh"
		)
		return fetchBuildInspirationPage(buildInspirationPageTimer, true):finally(buildInspirationPageTimer.logRefreshComplete)
	end, { configKey })

	if buildInspirationPageTimer == nil then
		return nil
	end

	return React.createElement(SduiPageEntryPoint, {
		appPage = AppPage.Build,

		routeName = BuildNavigationParams.BUILD_HOME_SCREEN,
		configKey = configKey,
		pageTimer = buildInspirationPageTimer,
		refresh = refresh,
		includeNavigationHeaderBar = false,
		feedTopMargin = tokens.Gap.XLarge,
		layoutTag = CompositionTags.Layout.Detail,
		contentTag = CompositionTags.ContentRegion.Body,
		scrollPerformanceIntervalName = BuildInspirationConstants.ScrollPerformanceIntervalName,
	})
end

return React.memo(BuildInspirationTab)