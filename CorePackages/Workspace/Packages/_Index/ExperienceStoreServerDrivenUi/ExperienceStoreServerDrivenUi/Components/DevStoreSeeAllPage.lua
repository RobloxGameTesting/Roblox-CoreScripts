local ExperienceStoreServerDrivenUi = script:FindFirstAncestor("ExperienceStoreServerDrivenUi")
local parent = ExperienceStoreServerDrivenUi.Parent

local Navigation = require(parent.Navigation)
local React = require(parent.React)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local SduiLoadTimer = SduiSharedUtilities.SduiLoadTimer
local SduiPageEntryPoint = SduiSharedUtilities.SduiPageEntryPoint
local getSduiClientPageScope = SduiSharedUtilities.getSduiClientPageScope
local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths
local AppComposition = require(parent.AppComposition)
local CompositionTags = AppComposition.CompositionTags

local FFlagSplitPaneDevStoreSeeAllSupportRegion = require(parent.SharedFlags).FFlagSplitPaneDevStoreSeeAllSupportRegion

local paneHostContext =
	if FFlagSplitPaneDevStoreSeeAllSupportRegion then require(parent.SplitPane).PaneHostContext else nil

local fetchDevStoreSeeAllPageIfNeeded = require(ExperienceStoreServerDrivenUi.Api.fetchDevStoreSeeAllPageIfNeeded)

local FFlagDevStoreSeeAllPersonalizedRecommendationsEntryPoint = require(ExperienceStoreServerDrivenUi.Flags.FFlagDevStoreSeeAllPersonalizedRecommendationsEntryPoint)

local useAppPolicy = if FFlagDevStoreSeeAllPersonalizedRecommendationsEntryPoint
	then require(parent.UniversalAppPolicy).useAppPolicy
	else nil

local PersonalizedRecommendationsHeaderMenu = if FFlagDevStoreSeeAllPersonalizedRecommendationsEntryPoint
	then require(ExperienceStoreServerDrivenUi.Components.PersonalizedRecommendationsHeaderMenu)
	else nil

local getDevStoreSeeAllPageKey = require(ExperienceStoreServerDrivenUi.Utils.getDevStoreSeeAllPageKey)

local function getFromPropsOrNavigationParams(props, key: string) -- 2 equivalent calls inferred from this helper
	return props[key] or props.navigation and props.navigation.getParam(key)
end

local function DevStoreSeeAllPage(p)
	local universeId = getFromPropsOrNavigationParams(p, "universeId") -- inferred equivalent call
	local devStoreSeeAllPageKey = getDevStoreSeeAllPageKey(universeId)
	local localization = useLocalization({ pageTitle = "Feature.GameDetails.Label.Store" })

	local appPolicy = if FFlagDevStoreSeeAllPersonalizedRecommendationsEntryPoint
		then useAppPolicy(function(p)
			return p.getShowInContextPersonalizedRecommendationsExperienceDetailsStore()
		end)
		else false

	local paneHost = if FFlagSplitPaneDevStoreSeeAllSupportRegion then React.useContext(paneHostContext) else nil
	local pageTimer = getFromPropsOrNavigationParams(p, "pageTimer") -- inferred equivalent call
	local pageTimer2 = React.useMemo(function()
		return pageTimer or SduiLoadTimer.createLoadTimer("DevStoreSeeAll")
	end, { devStoreSeeAllPageKey, pageTimer })

	if FFlagSduiErrorPaths then
		React.useMemo(function()
			if universeId then
				local sduiClientPageScope = getSduiClientPageScope(devStoreSeeAllPageKey)
				sduiClientPageScope.set("devStoreSectionsFired", {})
				return sduiClientPageScope
			end
			return nil
		end, { devStoreSeeAllPageKey, pageTimer2, universeId })
	end

	React.useEffect(function()
		if universeId then
			fetchDevStoreSeeAllPageIfNeeded(universeId, pageTimer2)
		end
	end, { universeId, pageTimer2 })

	local refresh = React.useCallback(function()
		if universeId then
			local loadTimer = SduiLoadTimer.createLoadTimer("DevStoreSeeAll")
			loadTimer.start("refresh")
			fetchDevStoreSeeAllPageIfNeeded(universeId, loadTimer, true)
		end
	end, { universeId })

	if universeId == nil then
		return nil
	end

	return React.createElement(SduiPageEntryPoint, {
		appPage = "DevStoreSeeAll",
		configKey = devStoreSeeAllPageKey,
		pageTimer = pageTimer2,
		includeNavigationHeaderBar = true,
		navButtonType = FFlagSplitPaneDevStoreSeeAllSupportRegion
			and paneHost ~= nil
			and paneHost.isHostCloseVisible
			and "none"
			or nil,

		pageTitle = localization.pageTitle,
		refresh = refresh,
		renderUtilities = if FFlagDevStoreSeeAllPersonalizedRecommendationsEntryPoint and appPolicy
			then function()
				return React.createElement(PersonalizedRecommendationsHeaderMenu)
			end
			else nil,

		contentTag = CompositionTags.ContentRegion.Body,
		layoutTag = CompositionTags.Layout.Detail,
	})
end

return React.memo(DevStoreSeeAllPage)