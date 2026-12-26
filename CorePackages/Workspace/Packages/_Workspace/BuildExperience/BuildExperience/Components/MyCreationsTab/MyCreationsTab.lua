local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local AppLifecycleObserverService = game:GetService("AppLifecycleObserverService")
local Players = game:GetService("Players")

local FFlagBuildExperienceMyCreationsCreateGameButton = require(BuildExperience.Flags.FFlagBuildExperienceMyCreationsCreateGameButton)
local FFlagBuildExperienceMyCreationsLongPressMenu = require(BuildExperience.Flags.FFlagBuildExperienceMyCreationsLongPressMenu)
local FFlagBuildWithGroups = require(BuildExperience.Flags.FFlagBuildWithGroups)
local FFlagBuildExperienceEventContextTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceEventContextTelemetry)
local FFlagBuildUpdatedSearchUXForGA = require(BuildExperience.Flags.FFlagBuildUpdatedSearchUXForGA)
local FFlagBuildExperienceStepList = require(BuildExperience.Flags.FFlagBuildExperienceStepList)

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local React = require(parent.React)
local useLocalization = Localization.Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local UniverseConfiguration = require(parent.DataHydration.UniverseConfiguration)
local UniverseSearch = require(parent.DataHydration.UniverseSearch)

local v = CreatorAgentChat.FFlagBuildExperienceGameListLiveHeader and FFlagBuildExperienceStepList

local Button = Foundation.Button
local List = Foundation.List
local View = Foundation.View
local refreshScrollingFrame = LuaSocialLibrariesDeps.SocialLibraries.config({}).Components.RefreshScrollingFrame

local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize
local ListItemInputType = Foundation.Enums.ListItemInputType
local testId = FFlagBuildExperienceMyCreationsLongPressMenu and "MyCreationsTab.NewGameRow" or nil
local BuildEmptyState = require(BuildExperience.Components.BuildEmptyState.BuildEmptyState)
local SearchEmptyState = require(BuildExperience.Components.SearchEmptyState.SearchEmptyState)

local chatConstants = require(script.Parent.Parent.Parent.Chat.chatConstants)
local chatTypes = require(script.Parent.Parent.Parent.Chat.chatTypes)

local GetMyCreationsFilterStore = require(script.Parent.Parent.Parent.Stores.GetMyCreationsFilterStore)
local GetSearchQueryStore = require(script.Parent.Parent.Parent.Stores.GetSearchQueryStore)
local createSearchQueryStore = require(script.Parent.Parent.Parent.Stores.GetSearchQueryStore.createSearchQueryStore)
local useScrollPerformanceTracker = require(script.Parent.Parent.Parent.Telemetry.useScrollPerformanceTracker)
local ExperienceResultsList = require(script.Parent.ExperienceResultsList)
local ExperienceResultsLoadingSkeleton = require(script.Parent.ExperienceResultsLoadingSkeleton)
local MyCreationsFilterContainer = require(BuildExperience.Components.MyCreationsFilter.MyCreationsFilterContainer)
local useMyCreationsResults = require(script.Parent.useMyCreationsResults)

local function MyCreationsTab(props)
	local localization = useLocalization({
		building = LocalizationStrings.MY_CREATIONS_BUILDING,
		buildWithAI = LocalizationStrings.MY_CREATIONS_BUILD_WITH_AI,
		createNewGame = if FFlagBuildExperienceMyCreationsCreateGameButton
			then LocalizationStrings.MY_CREATIONS_CREATE_NEW_GAME
			else nil,

		inputNeeded = LocalizationStrings.MY_CREATIONS_INPUT_NEEDED,
		loadError = LocalizationStrings.MY_CREATIONS_LOAD_ERROR,
		newGame = LocalizationStrings.MY_CREATIONS_NEW_GAME,
		noGames = LocalizationStrings.MY_CREATIONS_NO_GAMES,
		noSearchResults = if FFlagBuildUpdatedSearchUXForGA then LocalizationStrings.LIBRARY_SEARCH_EMPTY else nil,
		private = LocalizationStrings.MY_CREATIONS_PRIVATE,
		public = LocalizationStrings.MY_CREATIONS_PUBLIC,
		publiclyUnavailable = LocalizationStrings.MY_CREATIONS_PUBLICLY_UNAVAILABLE,
		ready = LocalizationStrings.MY_CREATIONS_READY,
		restricted = LocalizationStrings.MY_CREATIONS_RESTRICTED,
	})
	local buildWithAI = localization.buildWithAI
	local createNewGame = localization.createNewGame
	local loadError = localization.loadError
	local newGame = localization.newGame
	local noGames = localization.noGames
	local searchQueryStore = props.searchQueryStore or GetSearchQueryStore()
	local isFocused = props.isFocused ~= false
	local ref = React.useRef(nil)
	local ref2 = React.useRef(false)
	useScrollPerformanceTracker("LuaApp_Build_Home_Scroll", ref)

	local showEmptyState = if FFlagBuildUpdatedSearchUXForGA then nil else searchQueryStore.useShowEmptyState()

	local isSearchActive
	if FFlagBuildUpdatedSearchUXForGA or FFlagBuildWithGroups or FFlagBuildExperienceMyCreationsCreateGameButton then
		isSearchActive = searchQueryStore.useIsSearchActive()
	else
		isSearchActive = false
	end

	local draftQuery = searchQueryStore.useDraftQuery()
	local filterStore = if FFlagBuildWithGroups then props.filterStore or GetMyCreationsFilterStore() else nil
	local filter
	if FFlagBuildWithGroups then
		filter = filterStore.useFilter()
	end
	local myCreationsResults = useMyCreationsResults({
		creatorAgentChatStore = props.creatorAgentChatStore,
		unreadStore = props.unreadStore,
		creatorGroupsStore = props.creatorGroupsStore,
		configurationStore = props.configurationStore,
		searchStore = props.searchStore,
		searchQueryStore = searchQueryStore,
		appLifecycleObserverService = props.appLifecycleObserverService,
		isActiveTab = if FFlagBuildUpdatedSearchUXForGA or v then props.isActiveTab else nil,
		isFocused = isFocused,
		pollingIntervalSeconds = props.pollingIntervalSeconds,
		userId = props.userId,

		filter = if not FFlagBuildUpdatedSearchUXForGA and isSearchActive then nil else filter,
	})
	local displayedItems = myCreationsResults.displayedItems
	local items = myCreationsResults.items
	local hasPendingSummary = myCreationsResults.hasPendingSummary
	local listStatus = myCreationsResults.listStatus
	local hasDisplayedResult = myCreationsResults.hasDisplayedResult
	local failedLoadMore = myCreationsResults.failedLoadMore
	local retryLoadMore = myCreationsResults.retryLoadMore
	local refresh = myCreationsResults.refresh
	local loadMoreIfNeeded = myCreationsResults.loadMoreIfNeeded

	local onActivated = React.useCallback(function(kind)
		ref2.current = true
		props.onOpenChat(
			{
				experienceName = chatConstants.BUILD_CHAT_PAGE_TITLE,
				isNewGameTarget = true,
				creatorName = if Players.LocalPlayer then Players.LocalPlayer.Name else nil,
			},
			if FFlagBuildExperienceEventContextTelemetry then kind == "auto_new_game" and "auto_new_game" or "new_game" else nil
		)
	end, { props.onOpenChat })

	local v2 = if FFlagBuildUpdatedSearchUXForGA and FFlagBuildExperienceEventContextTelemetry
		then React.useCallback(function(p)
			props.onOpenChat(p, myCreationsResults.query ~= "" and "search_results" or nil)
		end, { props.onOpenChat, myCreationsResults.query })
		else nil

	local v3 = myCreationsResults.hasCompletedFocusedRefresh
		and myCreationsResults.sessionListStatus == "Ready"
		and myCreationsResults.sessionCount == 0
		and draftQuery == ""

	React.useEffect(
		function()
			if props.autoOpenNewGame ~= false and isFocused and v3 and not ref2.current then
				onActivated(FFlagBuildExperienceEventContextTelemetry and "auto_new_game" or nil)
			end
		end,
		{
			v3,
			onActivated,
			isFocused,
			props.autoOpenNewGame,
		}
	)

	local none = if FFlagBuildExperienceMyCreationsLongPressMenu and props.onOpenConfigurationPage ~= nil
		then ListItemInputType.None
		else nil

	local createFooter = React.useCallback(function()
		if not myCreationsResults.isLoadingMore then
			return nil
		end
		return React.createElement(ExperienceResultsLoadingSkeleton, {
			LayoutOrder = 1,
			index = 1,
			testIdPrefix = "MyCreationsTab",
		})
	end, { myCreationsResults.isLoadingMore })

	local leadingItems = if FFlagBuildExperienceMyCreationsCreateGameButton
		then nil
		else React.useMemo(function()
			return {
				CreateRow = React.createElement(List.Item, {
					LayoutOrder = 1,
					leading = IconName.PlusLarge,
					title = newGame,
					description = buildWithAI,
					testId = testId,
					onActivated = onActivated,
					input = none,
				}),
			}
		end, { buildWithAI, onActivated, newGame, none })

	local children
	if not FFlagBuildUpdatedSearchUXForGA and showEmptyState then
		children = {
			SearchEmptyState = React.createElement(SearchEmptyState, {
				testId = "MyCreationsTab.SearchEmptyState",
			}),
		}
	elseif hasDisplayedResult and not hasPendingSummary and #displayedItems == 0 then
		children = {
			EmptyContent = React.createElement(
				View,
				{ tag = "col size-full" },
				{
					CreateList = if FFlagBuildExperienceMyCreationsCreateGameButton or FFlagBuildUpdatedSearchUXForGA and isSearchActive
						then nil
						else React.createElement(List.Root, {
							LayoutOrder = 1,
							hasDivider = false,
							isContained = {
								isContained = false,
								hasMargin = false,
							},
							size = InputSize.Large,
						}, {
							CreateRow = React.createElement(List.Item, {
								LayoutOrder = 1,
								leading = IconName.PlusLarge,
								title = newGame,
								description = buildWithAI,
								testId = testId,
								onActivated = onActivated,
								input = none,
							}),
						}),
					EmptyState = React.createElement(
						View,
						{
							LayoutOrder = 2,
							tag = "col align-x-center align-y-center fill size-full-0 padding-large",
							testId = "MyCreationsTab.Empty",
						},
						{
							Content = React.createElement(BuildEmptyState, {
								message = if FFlagBuildUpdatedSearchUXForGA and myCreationsResults.query ~= ""
									then localization.noSearchResults
									elseif FFlagBuildWithGroups then noGames
									else nil,
							}),
						}
					),
				}
			),
		}
	else
		children = {
			ExperienceList = React.createElement(ExperienceResultsList, {
				items = items,
				hasDisplayedItems = #displayedItems > 0,
				hasDisplayedResult = hasDisplayedResult,
				hasPendingSummary = hasPendingSummary,
				listStatus = listStatus,
				failedLoadMore = failedLoadMore,
				retryLoadMore = retryLoadMore,
				loadError = loadError,
				onOpenChat = if FFlagBuildUpdatedSearchUXForGA and FFlagBuildExperienceEventContextTelemetry
					then v2
					else props.onOpenChat,
				onRowOpened = myCreationsResults.acknowledgeGame,
				onOpenConfigurationPage = props.onOpenConfigurationPage,
				leadingItems = leadingItems,
				firstResultLayoutOrder = 2,
				testIdPrefix = "MyCreationsTab",
			}),
		}
	end

	local contentBody = React.createElement(
		View,
		{
			tag = "composition-content-body col size-full-0 auto-y",
			testId = "MyCreationsTab.ContentBody",
		},
		children
	)

	local results = React.createElement(refreshScrollingFrame, {
		refresh = refresh,
		ref = ref,
		onCanvasPositionChangedCallback = loadMoreIfNeeded,
		onCanvasSizeChangedCallback = loadMoreIfNeeded,
		createFooter = createFooter,
		usesBuilderIcon = true,
		scrollingElementProps = {
			LayoutOrder =
				if FFlagBuildExperienceMyCreationsCreateGameButton or FFlagBuildWithGroups then 1 else props.LayoutOrder,
			ZIndex = 1,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ScrollBarThickness = 0,
			CanvasSize = UDim2.new(1, 0, 1, 1),
			AutomaticCanvasSize = Enum.AutomaticSize.XY,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			[React.Tag] = "fill",
		},
	}, {
		ContentLayout = React.createElement(View, {
			tag = {
				["composition-layout-detail"] = true,
				["size-full-0 auto-y"] = true,
			},
			testId = "MyCreationsTab.ContentLayout",
		}, { ContentBody = contentBody }),
	})

	local element
	if FFlagBuildWithGroups then
		element = React.createElement(MyCreationsFilterContainer, {
			LayoutOrder = 0,
			filterStore = filterStore,
			creatorGroupsStore = props.creatorGroupsStore,
		})
	end

	if not FFlagBuildExperienceMyCreationsCreateGameButton then
		if element == nil then
			return results
		end
		return React.createElement(View, {
			LayoutOrder = props.LayoutOrder,
			tag = "col fill size-full",
		}, {
			Filter = if not FFlagBuildUpdatedSearchUXForGA and isSearchActive then nil else element,
			Results = results,
		})
	end

	local createGameBody = React.createElement(
		View,
		{ tag = "composition-content-body col size-full-0 auto-y padding-y-medium" },
		{
			CreateGameButton = React.createElement(Button, {
				text = createNewGame,
				onActivated = onActivated,
				variant = ButtonVariant.Emphasis,
				size = InputSize.Medium,
				width = UDim.new(1, 0),
				testId = "MyCreationsTab.CreateGameButton",
			}),
		}
	)

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col fill size-full",
	}, {
		Filter = if not FFlagBuildUpdatedSearchUXForGA and isSearchActive then nil else element,
		Results = results,
		CreateGameFooter = if isSearchActive
			then nil
			else React.createElement(View, {
				LayoutOrder = 2,
				tag = {
					["composition-layout-detail"] = true,
					["size-full-0 auto-y"] = true,
				},
				testId = "MyCreationsTab.CreateGameLayout",
			}, { CreateGameBody = createGameBody }),
	})
end

return MyCreationsTab