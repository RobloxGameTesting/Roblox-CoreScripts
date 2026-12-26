local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)

local FFlagBuildExperienceFoundationTabs = require(BuildExperience.Flags.FFlagBuildExperienceFoundationTabs)
local FFlagBuildExperienceUnreadDotPolish = require(BuildExperience.Flags.FFlagBuildExperienceUnreadDotPolish)
local FFlagBuildExperienceUnreadService = require(BuildExperience.Flags.FFlagBuildExperienceUnreadService)
local FFlagBuildExperienceUnreadMetrics = require(BuildExperience.Flags.FFlagBuildExperienceUnreadMetrics)
local FFlagBuildExperienceHomeTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceHomeTelemetry)
local FFlagBuildExperienceSuggestedContentRating = require(BuildExperience.Flags.FFlagBuildExperienceSuggestedContentRating)
local FFlagBuildInspirationTab = require(BuildExperience.Flags.FFlagBuildInspirationTab)
local FFlagBuildUpdatedSearchUXForGA = require(BuildExperience.Flags.FFlagBuildUpdatedSearchUXForGA)

local BuildHomeTabsView = require(script.Parent.BuildHomeTabsView)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local createBuildHomeTabStore = require(BuildExperience.Stores.GetBuildHomeTabStore.createBuildHomeTabStore)
local createSearchQueryStore = require(BuildExperience.Stores.GetSearchQueryStore.createSearchQueryStore)
local GamesFilter = require(BuildExperience.Stores.GetMyCreationsFilterStore.GamesFilter)
local GetPreviewsFilterStore = require(BuildExperience.Stores.GetPreviewsFilterStore)
local MyCreationsFilterContainer = require(BuildExperience.Components.MyCreationsFilter.MyCreationsFilterContainer)
local PreviewsTabView = require(BuildExperience.Components.PreviewsTab.PreviewsTabView)
local useBuildHomeTabsFillBehavior = require(script.Parent.useBuildHomeTabsFillBehavior)
local useBuildHomeTabsViewModel = require(script.Parent.useBuildHomeTabsViewModel)
local usePreviewResults = require(BuildExperience.Components.PreviewsTab.usePreviewResults)
local usePreviewsTabViewModel = require(BuildExperience.Components.PreviewsTab.usePreviewsTabViewModel)

local unreadDotTelemetry =
	if FFlagBuildExperienceUnreadMetrics then require(BuildExperience.Telemetry.unreadDotTelemetry) else nil

local BuildInspirationTab =
	if FFlagBuildInspirationTab then require(BuildExperience.Inspiration.BuildInspirationTab) else nil

local BUILD_HOME_TAB = createBuildHomeTabStore.BUILD_HOME_TAB
local options = { GamesFilter.All, GamesFilter.GroupGames, GamesFilter.SharedGames }
local defaultFilter = { games = GamesFilter.SharedGames }

local function BuildHomeTabsContainer(props)
	local creatorGroupsStore = props.creatorGroupsStore
	local previewsFilterStore = props.previewsFilterStore or GetPreviewsFilterStore()

	local filter = previewsFilterStore.useFilter()

	local unreadSummary
	local entries
	local refreshUnread
	local v

	local flag = false
	if FFlagBuildExperienceUnreadService then
		local unreadStore = props.unreadStore or CreatorAgentChat.getUnreadStore(false)
		v = unreadStore
		local summary = unreadStore.getSummary()
		local category = unreadStore.getCategory("playtest")
		local signalState = SignalsReact.useSignalState(summary.data)
		local signalState2 = SignalsReact.useSignalState(summary.status)
		local signalState3 = SignalsReact.useSignalState(category.data)
		local signalState4 = SignalsReact.useSignalState(category.status)

		unreadSummary = if signalState2 == "Ready" then signalState else nil
		entries = if signalState4 == "Ready" and signalState3 ~= nil then signalState3.entries else nil

		local category2 = unreadStore.getCategory("game")
		local signalState5 = SignalsReact.useSignalState(category2.data)
		local signalState6 = SignalsReact.useSignalState(category2.status)
		local reasons = unreadSummary ~= nil
			and unreadSummary.hasUnreadGames
			and not FFlagBuildExperienceSuggestedContentRating
			and CreatorAgentChat.unreadGameDots.hasReasons(unreadSummary)
		if unreadSummary ~= nil and reasons then
			unreadSummary = table.clone(unreadSummary)
			unreadSummary.hasUnreadGames = signalState6 == "Ready"
				and signalState5 ~= nil
				and CreatorAgentChat.unreadGameDots.anyShowsDot(signalState5.entries, nil, false)
		end
		if FFlagBuildExperienceUnreadMetrics then
			flag = signalState2 == "Ready" and (not reasons or signalState6 == "Ready")
		end
		refreshUnread = React.useCallback(function()
			unreadStore.refreshCategory("playtest", "PullToRefresh")
			unreadStore.refreshSummary("PullToRefresh")
		end, { unreadStore })
		local isFocused = props.isFocused ~= false
		React.useEffect(function()
			if isFocused then
				unreadStore.refreshCategory("playtest", "Focus")
				if reasons then
					unreadStore.refreshCategory("game", "Focus")
				end
			end
		end, { unreadStore, isFocused, reasons })
	end

	local buildHomeTabsViewModel = useBuildHomeTabsViewModel({
		tabStore = props.tabStore,
		searchQueryStore = if FFlagBuildUpdatedSearchUXForGA then nil else props.searchQueryStore,
		isFocused = if FFlagBuildExperienceHomeTelemetry then props.isFocused else nil,
		unreadSummary = unreadSummary,
	})

	local results = usePreviewResults({
		searchStore = props.searchStore,
		creatorGroupsStore = creatorGroupsStore,
		filter = filter,
		searchQueryStore = if FFlagBuildUpdatedSearchUXForGA then props.searchQueryStore else nil,
		isActiveTab =
			if FFlagBuildUpdatedSearchUXForGA then buildHomeTabsViewModel.activeTab == BUILD_HOME_TAB.Previews else nil,

		isFocused = props.isFocused,
	})

	local tabsFillBehavior = if FFlagBuildExperienceFoundationTabs then useBuildHomeTabsFillBehavior() else nil

	local previewsTabViewModel = usePreviewsTabViewModel({
		results = results,
		unreadEntries = entries,
		refreshUnread = refreshUnread,
		unreadStore = if FFlagBuildExperienceUnreadDotPolish then v else nil,
	})

	local fn
	if FFlagBuildExperienceUnreadMetrics then
		local activeTab = buildHomeTabsViewModel.activeTab
		local entries2 = entries
		local rows = previewsTabViewModel.rows
		local isFocused = props.isFocused ~= false

		local hasUnreadGames = unreadSummary ~= nil and unreadSummary.hasUnreadGames
		local hasUnreadPlaytests = unreadSummary ~= nil and unreadSummary.hasUnreadPlaytests
		local flag2 = unreadSummary ~= nil

		local onTabActivated = buildHomeTabsViewModel.onTabActivated
		fn = function(p)
			if p ~= activeTab then
				if p == BUILD_HOME_TAB.Games and hasUnreadGames then
					unreadDotTelemetry.reportUnreadDotOpened("GamesTab")
				elseif p == BUILD_HOME_TAB.Previews and hasUnreadPlaytests then
					unreadDotTelemetry.reportUnreadDotOpened("PlaytestsTab")
				end
			end
			onTabActivated(p)
		end
		React.useEffect(function()
			if not isFocused then
				return
			end
			if hasUnreadGames then
				unreadDotTelemetry.reportUnreadDotShown("GamesTab", "Game", nil, nil)
			elseif flag then
				unreadDotTelemetry.forgetDot("GamesTab")
			end
			if hasUnreadPlaytests then
				unreadDotTelemetry.reportUnreadDotShown("PlaytestsTab", "Playtest", nil, nil)
			elseif flag2 then
				unreadDotTelemetry.forgetDot("PlaytestsTab")
			end
		end, { isFocused, hasUnreadGames, hasUnreadPlaytests, flag, flag2 })

		local v2 = isFocused and entries2 ~= nil and activeTab == BUILD_HOME_TAB.Previews
		React.useEffect(function()
			if not v2 then
				return
			end
			local reasonsByUniverseId = unreadDotTelemetry.reasonsByUniverseId(entries2)
			for _, row in rows do
				local universeId = tostring(row.universeId)
				if row.hasUnseenAttention == true then
					unreadDotTelemetry.reportUnreadDotShown(
						"PlaytestRow",
						"Playtest",
						universeId,
						reasonsByUniverseId[universeId]
					)
				else
					unreadDotTelemetry.forgetDot("PlaytestRow", universeId)
				end
			end
		end, { entries2, rows, v2 })
	end

	local inspirationContent
	if FFlagBuildInspirationTab then
		inspirationContent = React.createElement(BuildInspirationTab, {
			isActive = buildHomeTabsViewModel.activeTab == BUILD_HOME_TAB.Inspiration,
			onOpenChat = props.onOpenChat,
			onOpenSeeMore = props.onOpenInspirationSeeMore,
		})
	end

	return React.createElement(BuildHomeTabsView, {
		LayoutOrder = props.LayoutOrder,

		showTabs = if FFlagBuildUpdatedSearchUXForGA then nil else buildHomeTabsViewModel.showTabs,
		activeTab = buildHomeTabsViewModel.activeTab,
		tabs = buildHomeTabsViewModel.tabs,
		onTabActivated = if FFlagBuildExperienceUnreadMetrics then fn else buildHomeTabsViewModel.onTabActivated,
		pageOffset = buildHomeTabsViewModel.pageOffset,
		tabOrder = buildHomeTabsViewModel.tabOrder,
		tabsFillBehavior = tabsFillBehavior,
		gamesContent = props.gamesContent,

		inspirationContent = inspirationContent,
		previewsContent = React.createElement(PreviewsTabView, {
			rows = previewsTabViewModel.rows,
			listStatus = previewsTabViewModel.listStatus,
			loadError = previewsTabViewModel.loadError,
			isLoadingMore = previewsTabViewModel.isLoadingMore,
			failedLoadMore = previewsTabViewModel.failedLoadMore,
			refresh = previewsTabViewModel.refresh,
			loadMoreIfNeeded = previewsTabViewModel.loadMoreIfNeeded,
			retryLoadMore = previewsTabViewModel.retryLoadMore,
			emptyText = previewsTabViewModel.emptyText,

			filterHeader = React.createElement(MyCreationsFilterContainer, {
				LayoutOrder = 0,
				filterStore = previewsFilterStore,
				creatorGroupsStore = creatorGroupsStore,
				groups = results.previewGroups,
				defaultFilter = defaultFilter,
				options = options,
				testId = "PreviewsFilterView",
			}),
		}),
	})
end

return BuildHomeTabsContainer