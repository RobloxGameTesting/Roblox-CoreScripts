local Leaderboards = script:FindFirstAncestor("Leaderboards")
local parent = Leaderboards.Parent

local Navigation = require(parent.Navigation)
local React = require(parent.React)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local SduiLoadTimer = SduiSharedUtilities.SduiLoadTimer
local SduiPageEntryPoint = SduiSharedUtilities.SduiPageEntryPoint
local usePageScopeRef = SduiSharedUtilities.usePageScopeRef
local AppComposition = require(parent.AppComposition)
local CompositionTags = AppComposition.CompositionTags

local FFlagSplitPaneLeaderboardSeeAllSupportRegion = require(parent.SharedFlags).FFlagSplitPaneLeaderboardSeeAllSupportRegion

local paneHostContext =
	if FFlagSplitPaneLeaderboardSeeAllSupportRegion then require(parent.SplitPane).PaneHostContext else nil

local fetchExperienceLeaderboardSeeAllPageIfNeeded = require(Leaderboards.ExperienceLeaderboardSeeAllPage.fetchExperienceLeaderboardSeeAllPageIfNeeded)

local getExperienceLeaderboardSeeAllPageKey = require(Leaderboards.ExperienceLeaderboardSeeAllPage.getExperienceLeaderboardSeeAllPageKey)

local function getFromPropsOrNavigationParams(props, key: string) -- 3 equivalent calls inferred from this helper
	return props[key] or props.navigation and props.navigation.getParam(key)
end

local function ExperienceLeaderboardSeeAllPage(p)
	local universeId = getFromPropsOrNavigationParams(p, "universeId") -- inferred equivalent call
	local initialTab = getFromPropsOrNavigationParams(p, "initialTab") -- inferred equivalent call
	local experienceLeaderboardSeeAllPageKey = getExperienceLeaderboardSeeAllPageKey(universeId)
	usePageScopeRef(experienceLeaderboardSeeAllPageKey)
	local localization = useLocalization({ pageTitle = "Feature.Leaderboards.Heading.Leaderboard" })
	local paneHost = if FFlagSplitPaneLeaderboardSeeAllSupportRegion then React.useContext(paneHostContext) else nil

	local pageTimer = React.useMemo(function()
		return getFromPropsOrNavigationParams(p, "pageTimer") -- inferred equivalent call
			or SduiLoadTimer.createLoadTimer("ExperienceLeaderboardSeeAll")
	end, { experienceLeaderboardSeeAllPageKey })

	React.useEffect(function()
		if universeId then
			fetchExperienceLeaderboardSeeAllPageIfNeeded(universeId, initialTab, pageTimer)
		end
	end, { universeId, initialTab, pageTimer })

	local refresh = React.useCallback(function()
		if universeId then
			local loadTimer = SduiLoadTimer.createLoadTimer("ExperienceLeaderboardSeeAll")
			loadTimer.start("refresh")
			fetchExperienceLeaderboardSeeAllPageIfNeeded(universeId, initialTab, loadTimer, true)
		end
	end, { universeId, initialTab })

	if universeId == nil then
		return nil
	end

	return React.createElement(SduiPageEntryPoint, {
		appPage = "ExperienceLeaderboardSeeAll",
		configKey = experienceLeaderboardSeeAllPageKey,
		pageTimer = pageTimer,
		includeNavigationHeaderBar = true,
		navButtonType = FFlagSplitPaneLeaderboardSeeAllSupportRegion
			and paneHost ~= nil
			and paneHost.isHostCloseVisible
			and "none"
			or nil,

		pageTitle = localization.pageTitle,
		refresh = refresh,
		layoutTag = CompositionTags.Layout.Detail,
		contentTag = CompositionTags.ContentRegion.Body,
	})
end

return React.memo(ExperienceLeaderboardSeeAllPage)