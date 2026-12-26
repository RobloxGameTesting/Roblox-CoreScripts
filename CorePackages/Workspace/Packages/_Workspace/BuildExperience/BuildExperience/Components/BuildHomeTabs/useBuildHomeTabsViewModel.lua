local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)

local createBuildHomeTabStore = require(BuildExperience.Stores.GetBuildHomeTabStore.createBuildHomeTabStore)
local GetBuildHomeTabStore = require(BuildExperience.Stores.GetBuildHomeTabStore)
local GetSearchQueryStore = require(BuildExperience.Stores.GetSearchQueryStore)
local createSearchQueryStore = require(BuildExperience.Stores.GetSearchQueryStore.createSearchQueryStore)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local useBuildHomeTabsPageLayout = require(script.Parent.useBuildHomeTabsPageLayout)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local FFlagBuildExperienceHomeTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceHomeTelemetry)
local FFlagBuildUpdatedSearchUXForGA = require(BuildExperience.Flags.FFlagBuildUpdatedSearchUXForGA)
local FFlagBuildExperienceUnreadService = require(BuildExperience.Flags.FFlagBuildExperienceUnreadService)

local FFlagBuildInspirationTab = require(BuildExperience.Flags.FFlagBuildInspirationTab)

local BUILD_HOME_TAB = createBuildHomeTabStore.BUILD_HOME_TAB
local useLocalization = Localization.Hooks.useLocalization
local StatusIndicatorVariant = Foundation.Enums.StatusIndicatorVariant

local function useBuildHomeTabsViewModel(data)
	local tabStore = data.tabStore or GetBuildHomeTabStore()
	local tab = tabStore.useTab()

	local isSearchActive
	if FFlagBuildUpdatedSearchUXForGA then
		isSearchActive = nil
	else
		isSearchActive = (data.searchQueryStore or GetSearchQueryStore()).useIsSearchActive()
	end

	local localization = useLocalization({
		games = LocalizationStrings.BUILD_HOME_TAB_GAMES,
		previews = LocalizationStrings.BUILD_HOME_TAB_PREVIEWS,
		inspiration = if FFlagBuildInspirationTab then LocalizationStrings.BUILD_HOME_TAB_INSPIRATION else nil,
	})

	local list = {
		localization.games,
		localization.previews,
		localization.inspiration or false,
		if FFlagBuildExperienceUnreadService then data.unreadSummary or false else nil,
	}
	local tabs = React.useMemo(function()
		local inspirations = {
			{ id = BUILD_HOME_TAB.Games, text = localization.games },
			{ id = BUILD_HOME_TAB.Previews, text = localization.previews },
		}
		if FFlagBuildExperienceUnreadService and data.unreadSummary ~= nil then
			if data.unreadSummary.hasUnreadGames then
				inspirations[1].indicator = { variant = StatusIndicatorVariant.Emphasis }
			end
			if data.unreadSummary.hasUnreadPlaytests then
				inspirations[2].indicator = { variant = StatusIndicatorVariant.Emphasis }
			end
		end
		if FFlagBuildInspirationTab then
			local inspiration = { id = BUILD_HOME_TAB.Inspiration, text = localization.inspiration }
			table.insert(inspirations, inspiration)
		end
		return inspirations
	end, list)

	local onTabActivated = React.useCallback(function(tab)
		if tab ~= BUILD_HOME_TAB.Games and tab ~= BUILD_HOME_TAB.Previews and tab ~= BUILD_HOME_TAB.Inspiration then
			return
		end
		if tab == BUILD_HOME_TAB.Inspiration and not FFlagBuildInspirationTab then
			return
		end
		if FFlagBuildExperienceHomeTelemetry then
			sendBuildExperienceEvent("TAB_CLICK", {}, {
				tab = tostring(tab),
				context = "build_home",
			})
		end
		tabStore.setTab(tab)
	end, { tabStore })

	local v = if FFlagBuildUpdatedSearchUXForGA then nil else not isSearchActive

	local v2 = if FFlagBuildUpdatedSearchUXForGA or v then tab else BUILD_HOME_TAB.Games
	local buildHomeTabsPageLayout = useBuildHomeTabsPageLayout({
		tabs = tabs,
		activeTab = v2,
		showTabs = if FFlagBuildUpdatedSearchUXForGA then nil else v,
	})

	if FFlagBuildExperienceHomeTelemetry then
		local isFocused =
			if FFlagBuildUpdatedSearchUXForGA then data.isFocused ~= false else v and data.isFocused ~= false
		React.useEffect(function()
			if not isFocused then
				return
			end
			local v = {
				tab = v2,
				context = "build_home",
			}
			sendBuildExperienceEvent("TAB_IMPRESSION", {}, v)
		end, { v2, isFocused })
	end

	return {
		showTabs = if FFlagBuildUpdatedSearchUXForGA then nil else v,
		activeTab = v2,
		tabs = tabs,
		onTabActivated = onTabActivated,
		pageOffset = buildHomeTabsPageLayout.pageOffset,
		tabOrder = buildHomeTabsPageLayout.tabOrder,
	}
end

return useBuildHomeTabsViewModel