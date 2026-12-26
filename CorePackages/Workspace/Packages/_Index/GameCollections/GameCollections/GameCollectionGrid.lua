local GameCollections = script:FindFirstAncestor("GameCollections")

local useControllerBarFocusNavigationBindings = require(GameCollections.GameCollectionNavigationBindings).useControllerBarFocusNavigationBindings
local useGetGameTileHeight = require(GameCollections.useGetGameTileHeight)
local useIsHoldToPlayEnabledForGames = require(GameCollections.useIsHoldToPlayEnabledForGames)
local useRenderGameCollectionItem = require(GameCollections.useRenderGameCollectionItem)
local useGameCollectionLayoutParams = require(GameCollections.useGameCollectionLayoutParams)
local useGameSortAnalytics = require(GameCollections.useGameSortAnalytics)
local GameSortImpressionsDetector = require(GameCollections.Impressions.GameSortImpressionsDetector)
local useGameSortData = require(GameCollections.useGameSortData)
local useGameSortImpressionsParams = require(GameCollections.Impressions.useGameSortImpressionsParams)
local useGameSortTooltipParams = require(GameCollections.useGameSortTooltipParams)
local WaitForPropWrapper = require(GameCollections.Impressions.WaitForPropWrapper)
local useSizeAdjustedEntries = require(GameCollections.useSizeAdjustedEntries)
local usePersonalizedRecommendationsMenuItems = require(GameCollections.usePersonalizedRecommendationsMenuItems)

local parent = GameCollections.Parent
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local t = require(parent.t)
local DiscoveryUtils = require(parent.DiscoveryUtils)
local validateProps = DiscoveryUtils.validateProps
local composeRefs = DiscoveryUtils.composeRefs
local GameTile = require(parent.GameTile)
local getGameTileCollectionItemSize = GameTile.getGameTileCollectionItemSize
local getGameTileHiddenStore = GameTile.getGameTileHiddenStore
local GameTileConstants = GameTile.GameTileConstants
local VideoUtils = require(parent.VideoUtils)
local AppCommonLib = require(parent.AppCommonLib)
local Responsive = require(parent.Responsive)
local usePreferredInput = Responsive.usePreferredInput
local useBreakpointXOrSmaller = Responsive.useBreakpointXOrSmaller
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local Foundation = require(parent.Foundation)
local CollectionGrid = require(parent.CollectionViews).CollectionGrid
local useCollectionLayout = require(parent.CollectionViews).useCollectionLayout
local AppPage = require(parent.RobloxAppEnums).AppPage
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local UIBlox = require(parent.UIBlox)
local useTextSizeOffset = UIBlox.Core.Style.useTextSizeOffset
local HoldToPlay = require(parent.HoldToPlay)
local HoldToPlayLauncher = HoldToPlay.HoldToPlayLauncher
local useHoldToPlayStateAndCallbacks = HoldToPlay.useHoldToPlayStateAndCallbacks
local DiscoveryTypes = require(parent.DiscoveryTypes)
local Cryo = require(parent.Cryo)
local CollectionViews = require(parent.CollectionViews)
local FFlagLuaAppEnableReportExperience = require(parent.SharedFlags).FFlagLuaAppEnableReportExperience
local FFlagLuaAppCompositionAlways = require(parent.SharedFlags).FFlagLuaAppCompositionAlways
local FFlagLuaAppNarrowTileHideRating = require(parent.SharedFlags).FFlagLuaAppNarrowTileHideRating
local FFlagLuaAppNarrowTileHidePlayerCount = require(parent.SharedFlags).FFlagLuaAppNarrowTileHidePlayerCount
local FFlagLuaAppRfyRevealRows = require(parent.SharedFlags).FFlagLuaAppRfyRevealRows
local FFlagLuaAppSortHeaderAnchorTag = require(parent.SharedFlags).FFlagLuaAppSortHeaderAnchorTag

local FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint = require(parent.SharedFlags).FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint

local defineFastInt = game:DefineFastInt("LuaAppGameGridBufferRowsBelowScreen", 2)
local defineFastInt2 = game:DefineFastInt("LuaAppGameGridBufferRowsAboveScreen", 1)

local strictInterface = t.strictInterface({
	entries = t.optional(t.table),
	title = t.optional(t.string),
	headerComponent = t.optional(t.table),
	headerTag = if FFlagLuaAppSortHeaderAnchorTag then t.optional(t.string) else nil,
	personalizedRecommendationsSurfaceKey =
		if FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint then t.optional(t.string) else nil,

	verticalScrollingFrameRef = t.table,
	gridContainerRef = t.optional(t.union(t.table, t.callback)),
	LayoutOrder = if FFlagLuaAppRfyRevealRows then t.optional(t.number) else nil,
	ZIndex = if FFlagLuaAppRfyRevealRows then t.optional(t.number) else nil,
	maxNumRows = t.optional(t.number),
	useGridTiles = t.optional(t.boolean),
	gameSortId = t.string,
	sortIndex = t.number,
	pageContext = t.string,
	scrollViewPositionChangedSignal = t.optional(t.table),
	friendFooterEnabled = t.optional(t.boolean),
	playerCountStyle = t.optional(t.string),
	isSponsoredFooterAllowed = t.optional(t.boolean),
	componentType = t.optional(t.string),
	gameTileLayoutType = t.optional(t.string),
	infoText = t.optional(t.string),
	linkPath = t.optional(t.string),
	gridSupportAllowed = t.optional(t.boolean),
	isHoverSupportEnabled = t.optional(t.boolean),
	onItemsPerRowChanged = t.optional(t.callback),
	startRow = t.optional(t.number),
	playButtonStyle = t.optional(t.string),

	sideMargin = if not FFlagLuaAppCompositionAlways then t.optional(t.number) else nil,

	shouldHideTileMetadata = t.optional(t.boolean),
	shouldHideTileTitle = t.optional(t.boolean),
	containedTile = t.optional(t.boolean),

	numUpdatesToDelayImpressions = t.optional(t.number),
	selectionOrderBase = t.optional(t.number),
	enableExplicitFeedback = t.optional(t.boolean),
	sponsoredUserCohort = t.optional(t.string),
	enableSponsoredFeedback = t.optional(t.boolean),
	enableReportAd = t.optional(t.boolean),
	enableReportExperience = if FFlagLuaAppEnableReportExperience then t.optional(t.boolean) else nil,

	searchParams = t.optional(t.table),
	layoutOverrides = t.optional(t.table),
	isSponsoredRatingFooterAllowed = t.optional(t.boolean),
	launchExperienceEventContextOverride = t.optional(t.string),
	appCompositionEnabled = t.optional(t.boolean),

	videoPlaybackContext = t.optional(t.table),
})

local function GameCollectionGrid(props)
	validateProps(strictInterface, props)

	local appPolicy = useAppPolicy(function(p)
		return p.useGridPageLayout()
	end)
	local preferredInput = usePreferredInput()
	local bufferRowsBelowScreen = defineFastInt
	local bufferRowsAboveScreen = defineFastInt2

	local isPointer = props.isHoverSupportEnabled and appPolicy and preferredInput == Responsive.Input.Pointer

	local gameTileLayoutType = props.gameTileLayoutType or "Narrow"
	local v = FFlagLuaAppCompositionAlways or props.appCompositionEnabled

	local breakpointXOrSmaller = useBreakpointXOrSmaller(Responsive.Keys.Small)
	local v2 = v and gameTileLayoutType == "Narrow" and breakpointXOrSmaller
	local v3 = if FFlagLuaAppNarrowTileHideRating then v2 else nil
	local v4 = if FFlagLuaAppNarrowTileHidePlayerCount then v2 else nil
	local gameTileCollectionItemSize = if v then getGameTileCollectionItemSize(gameTileLayoutType) else nil

	local current, setCurrent = React.useState(nil)

	local ref = React.useRef(current)
	ref.current = current

	local containerRef = React.useMemo(function()
		return (composeRefs(setCurrent, props.gridContainerRef))
	end, { props.gridContainerRef })

	local gameSortData = useGameSortData(
		props.gameSortId,
		props.pageContext,
		props.searchParams and props.searchParams.searchUuid
	)

	local result = React.useMemo(function()
		local sideMargin = if appPolicy then nil else props.sideMargin
		if not props.layoutOverrides and not sideMargin then
			return nil
		end

		return Cryo.Dictionary.join(props.layoutOverrides or {}, {
			sideMargin = if props.layoutOverrides and props.layoutOverrides.sideMargin
				then props.layoutOverrides.sideMargin
				else sideMargin,
		})
	end, { props.layoutOverrides, appPolicy, props.sideMargin })

	local gameCollectionLayoutParams = useGameCollectionLayoutParams(gameTileLayoutType, current, false, result)

	local collectionLayout = useCollectionLayout(gameTileCollectionItemSize)
	local itemsPerRow = collectionLayout.itemsPerRow

	local items = useSizeAdjustedEntries(
		props.entries,
		if v then collectionLayout.gutter else gameCollectionLayoutParams.columnGap,
		if v then collectionLayout.verticalGap else gameCollectionLayoutParams.verticalPadding
	)

	local v5 = if v then itemsPerRow or 0 else gameCollectionLayoutParams.numColumns or 0

	local gameSortAnalytics, reportExperienceLaunched = useGameSortAnalytics(
		gameSortData.sort,
		gameSortData.isOmni,
		props.sortIndex,
		props.pageContext,
		nil,
		items,
		v5,
		props.startRow
	)

	local videoAnalytics = GameTile.useVideoAnalytics(
		gameSortData.sort,
		gameSortData.isOmni,
		props.pageContext,
		props.sortIndex,
		items
	)

	local personalizedRecommendationsMenuItems

	local v6
	if FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint then
		personalizedRecommendationsMenuItems = usePersonalizedRecommendationsMenuItems(props.personalizedRecommendationsSurfaceKey)

		v6 = props.title ~= nil and props.title ~= ""
	end

	local onActivateInfoIcon, tooltipInfoText = useGameSortTooltipParams(
		gameSortData.sort,
		gameSortData.isOmni,
		props.infoText
	)

	local sendGameImpressions, scrollViewPositionChangedSignal, onViewableItemsChanged = useGameSortImpressionsParams(
		gameSortData.sort,
		gameSortData.isOmni,
		props.sortIndex,
		props.pageContext,
		props.useGridTiles,
		props.componentType,
		gameSortData.gamesApiSortPageId,
		props.gameSortId,
		props.scrollViewPositionChangedSignal,
		v5,
		props.startRow,
		items,
		props.searchParams
	)
	local searchUuid = if props.searchParams then props.searchParams.searchUuid else nil
	local impressionsTag = React.useMemo(
		function()
			local text = `GameGrid_{props.pageContext}`

			if searchUuid then
				text ..= `_{searchUuid}`
			end
			return text .. `_{props.gameSortId}_{props.sortIndex}`
		end,
		{
			props.pageContext,
			searchUuid,
			props.gameSortId,
			props.sortIndex,
		}
	)

	local isHoldToPlayEnabledForGames = useIsHoldToPlayEnabledForGames()
	local holdToPlayStateAndCallbacks = useHoldToPlayStateAndCallbacks()

	local controllerBarFocusNavigationBindings = useControllerBarFocusNavigationBindings(
		nil,
		if isHoldToPlayEnabledForGames then holdToPlayStateAndCallbacks.holdToPlayEventHandler else nil
	)
	React.useEffect(function()
		if controllerBarFocusNavigationBindings then
			controllerBarFocusNavigationBindings(current)
		end
	end, { controllerBarFocusNavigationBindings, current })

	local shouldHideTileTitle = props.shouldHideTileTitle or false
	local shouldHideTileMetadata = props.shouldHideTileMetadata or false
	local containedTile = props.containedTile or false

	local textSizeOffset = useTextSizeOffset()
	local titleTextLines = GameTileConstants.TileTextLines[gameTileLayoutType]
		and GameTileConstants.TileTextLines[gameTileLayoutType].titleTextLines
	local getItemHeight = useGetGameTileHeight(
		isPointer,
		gameTileLayoutType,
		containedTile,
		shouldHideTileMetadata,
		shouldHideTileTitle,
		textSizeOffset,
		nil,
		titleTextLines,
		if FFlagLuaAppNarrowTileHideRating or FFlagLuaAppNarrowTileHidePlayerCount then v3 or v4 else nil
	)

	local gameTileHiddenStore = getGameTileHiddenStore(props.gameSortId)
	local signalState = SignalsReact.useSignalState(gameTileHiddenStore.getHiddenGames)
	local setGameHidden = gameTileHiddenStore.setGameHidden

	local v7
	if gameTileLayoutType == "Narrow" and not props.playerCountStyle then
		v7 = GameTileConstants.PlayerCountStyleValues.Footer
	else
		v7 = props.playerCountStyle
	end

	local renderItem = useRenderGameCollectionItem(
		v7,
		props.isSponsoredFooterAllowed,
		gameTileLayoutType,
		props.friendFooterEnabled,
		props.pageContext == AppPage.Home,
		impressionsTag,
		isPointer,
		gameSortAnalytics,
		reportExperienceLaunched,
		if props.launchExperienceEventContextOverride then props.launchExperienceEventContextOverride else DiscoveryAnalytics.Constants.Context.ExperienceTile,
		nil,
		nil,
		nil,
		if gameSortData.isOmni then props.gameSortId else nil,
		nil,
		nil,
		props.playButtonStyle,
		containedTile,
		shouldHideTileTitle,
		shouldHideTileMetadata,
		if isHoldToPlayEnabledForGames then holdToPlayStateAndCallbacks.onHoldableFocused else nil,
		if isHoldToPlayEnabledForGames then holdToPlayStateAndCallbacks.onHoldableUnfocused else nil,
		if isHoldToPlayEnabledForGames then holdToPlayStateAndCallbacks.shouldDisableHoldable else nil,
		textSizeOffset,
		titleTextLines,
		nil,
		nil,
		videoAnalytics,
		nil,
		props.selectionOrderBase,
		props.enableExplicitFeedback,
		signalState,
		setGameHidden,
		props.pageContext,
		props.sponsoredUserCohort,
		props.enableSponsoredFeedback,
		props.enableReportAd,
		if FFlagLuaAppEnableReportExperience then props.enableReportExperience else nil,
		#items,
		props.isSponsoredRatingFooterAllowed,
		nil,
		nil,
		nil,
		v2,
		if FFlagLuaAppNarrowTileHideRating then v3 else nil,
		if FFlagLuaAppNarrowTileHidePlayerCount then v4 else nil,
		props.videoPlaybackContext
	)

	if not FFlagLuaAppCompositionAlways then
		local ref2 = React.useRef(0)
		React.useEffect(
			function()
				if not v and gameCollectionLayoutParams.numColumns ~= ref2.current then
					ref2.current = gameCollectionLayoutParams.numColumns
					if props.onItemsPerRowChanged then
						props.onItemsPerRowChanged(gameCollectionLayoutParams.numColumns)
					end
				end
			end,
			{
				gameCollectionLayoutParams.numColumns,
				props.onItemsPerRowChanged,
				ref2,
				v,
			}
		)
	end

	if not gameSortData.gameSortDataFound then
		return nil
	end

	local wrappedComponent = React.createElement(GameSortImpressionsDetector, {
		parentRef = ref,
		pageContext = props.pageContext,
		impressionsTag = impressionsTag,
		scrollViewPositionChangedSignal = scrollViewPositionChangedSignal,
		sendGameImpressions = sendGameImpressions,
		dataUpdatedTimestamp = gameSortData.gameSortContents and gameSortData.gameSortContents.updatedTimestamp or nil,
	})

	return React.createElement(React.Fragment, nil, {
		GameGrid = React.createElement(CollectionGrid, {
			collectionItemSize = if v then gameTileCollectionItemSize else nil,
			LayoutOrder = if FFlagLuaAppRfyRevealRows then props.LayoutOrder else nil,
			ZIndex = if FFlagLuaAppRfyRevealRows then props.ZIndex else nil,
			title = props.title,
			headerMenuItems = if FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint and v6
				then personalizedRecommendationsMenuItems
				else nil,

			subtitle = gameSortData.sort and gameSortData.sort.subtitle or nil,
			onViewableItemsChanged = onViewableItemsChanged,
			containerRef = containerRef,
			tooltipInfoText = tooltipInfoText,
			hideHeaderButton = true,
			items = items,
			onActivateInfoIcon = onActivateInfoIcon,
			verticalScrollingFrameRef = props.verticalScrollingFrameRef,
			renderItem = renderItem,
			getItemHeight = getItemHeight,
			numColumns = if v then nil else gameCollectionLayoutParams.numColumns,
			columnGap = if v then nil else gameCollectionLayoutParams.columnGap,
			sideMargin = if v then nil else gameCollectionLayoutParams.sideMargin,
			verticalPadding = if v then nil else gameCollectionLayoutParams.verticalPadding,
			maxNumRows = props.maxNumRows,
			bufferRowsBelowScreen = bufferRowsBelowScreen,
			bufferRowsAboveScreen = bufferRowsAboveScreen,
			headerComponent = props.headerComponent,
			headerTag = if FFlagLuaAppSortHeaderAnchorTag then props.headerTag else nil,
			testId = if props.gameSortId then `--{props.gameSortId}-game-collection-grid` else nil,
		}),
		GameSortImpressionsDetector = React.createElement(WaitForPropWrapper, {
			waitForProp = props.startRow,
			maxUpdatesToDelay = props.numUpdatesToDelayImpressions,
			wrappedComponent = wrappedComponent,
		}),
		HoldToPlayLauncher = if isHoldToPlayEnabledForGames and holdToPlayStateAndCallbacks.shouldRenderHoldToPlayLauncher
			then React.createElement(HoldToPlayLauncher, {
				selectedIndex = holdToPlayStateAndCallbacks.selectedIndex,
				selectedEntry = holdToPlayStateAndCallbacks.selectedEntry,
				selectedNavigationUniverseId = holdToPlayStateAndCallbacks.selectedNavigationUniverseId,
				holdState = holdToPlayStateAndCallbacks.holdState,
				holdProgress = holdToPlayStateAndCallbacks.holdProgress,
				cancelHold = holdToPlayStateAndCallbacks.cancelHold,
				launchContext = DiscoveryAnalytics.Constants.Context.HoldToPlayLauncher,
				referralSource = props.pageContext,
				reportExperienceLaunched = reportExperienceLaunched,
			})
			else nil,
	})
end

return React.memo(GameCollectionGrid)