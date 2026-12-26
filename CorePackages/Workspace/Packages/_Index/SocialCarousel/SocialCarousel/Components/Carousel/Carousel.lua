local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local React = require(parent.React)
local CollectionViews = require(parent.CollectionViews)
local Localization = require(parent.Localization)
local Foundation = require(parent.Foundation)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local RobloxAppEnums = require(parent.RobloxAppEnums)

local CollectionCarousel = CollectionViews.CollectionCarousel
local useCollectionLayoutParams = CollectionViews.useCollectionLayoutParams
local useCollectionLayout = CollectionViews.useCollectionLayout
local CollectionViewTypes = CollectionViews.CollectionViewTypes
local usePageSideMargin = CollectionViews.usePageSideMargin
local CollectionItemSize = CollectionViewTypes.CollectionItemSize
local useLocalization = Localization.Hooks.useLocalization
local TileComponents = require(SocialCarousel.Common.TileComponents)
local Enums = require(SocialCarousel.Common.Enums)
local Tile = Enums.Tile
local Constants = require(SocialCarousel.Common.Constants)
local useSocialCarouselContext = require(SocialCarousel.Contexts.useSocialCarouselContext)
local useColdStartLayoutReady = require(SocialCarousel.Hooks.useColdStartLayoutReady)
local useAddFriendsTileSeenImpression = require(SocialCarousel.Hooks.useAddFriendsTileSeenImpression)
local useTokens = Foundation.Hooks.useTokens
local useTilesSeenCollection = require(SocialCarousel.Analytics.useTilesSeenCollection)
local FFlagSocialCarouselShowLoadingSkeleton = require(SocialCarousel.Flags.FFlagSocialCarouselShowLoadingSkeleton)
local defineFastFlag = game:DefineFastFlag("FixCarouselTileSizeScaling", false)
local FFlagFlyoutHideFriendsHeader = require(SocialCarousel.Flags.FFlagFlyoutHideFriendsHeader)
local FlyoutSidePanelIXP = require(parent.SharedExperimentDefinition).FlyoutSidePanelIXP
local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppCompositionAlways = require(parent.SharedFlags).FFlagLuaAppCompositionAlways
local FFlagLuaAppFriendsSortHeaderByPosition = SharedFlags.FFlagLuaAppFriendsSortHeaderByPosition
local FFlagSocialCarouselInGameTitleMarquee = require(parent.SharedFlags).FFlagSocialCarouselInGameTitleMarquee
local FFlagSocialCarouselBuildPresence = SharedFlags.FFlagSocialCarouselBuildPresence

local FFlagSocialCarouselLogNewFriendRequestsBadge = require(SocialCarousel.Flags.FFlagSocialCarouselLogNewFriendRequestsBadge)
local FFlagShowRequestsInCarouselForAllUsers = SharedFlags.FFlagShowRequestsInCarouselForAllUsers
local FFlagSocialCarouselXXSmallTiles = require(SocialCarousel.Flags.FFlagSocialCarouselXXSmallTiles)
local FFlagSocialCarouselXSmallTileText = require(SocialCarousel.Flags.FFlagSocialCarouselXSmallTileText)
local MarqueeScrollContext = require(SocialCarousel.Stores.MarqueeSession.MarqueeScrollContext).MarqueeScrollContext

local useCarouselMarquee
if FFlagSocialCarouselInGameTitleMarquee then
	useCarouselMarquee = require(SocialCarousel.Components.Carousel.useCarouselMarquee).useCarouselMarquee
end

local function friendTileMarqueeProps(
	tileType,
	key: number,
	activeByIndex,
	isPaused: boolean,
	marqueeRunId: number?,
	onMarqueeFinished,
	onManualMarqueeStart,
	onManualMarqueeEnd,
	handsOff: boolean,
	desktopEnabled: boolean,
	consoleEnabled: boolean,
	marqueeShortTitlesEnabled: boolean
) -- 1 equivalent call inferred from this helper
	if tileType ~= Tile.Friend or activeByIndex == nil then
		return nil, nil, nil, nil, nil, nil, nil
	end

	local text = activeByIndex[key] ~= true and "Idle" or isPaused and "Paused" or "Playing"
	local onMarqueeFinished2 = if handsOff then onMarqueeFinished else nil
	local v = desktopEnabled or consoleEnabled
	local onManualMarqueeStart2 = if v then onManualMarqueeStart else nil
	local onManualMarqueeEnd2 = if v then onManualMarqueeEnd else nil
	return
		text,
		onMarqueeFinished2,
		marqueeRunId,
		onManualMarqueeStart2,
		onManualMarqueeEnd2,
		if consoleEnabled then true else nil,
		marqueeShortTitlesEnabled
end

local v = {}
local byTileType = {
	[Tile.AddFriends] = "add-friends",
	[Tile.ShareQR] = "share-qr",
	[Tile.StartSquad] = "start-squad",
	[Tile.Skeleton] = "skeleton",
}

local function findAddFriendsTileIndex(tiles) -- 1 equivalent call inferred from this helper
	if tiles == nil then
		return nil
	end
	for i, tile in ipairs(tiles) do
		if tile and tile.tileType == Tile.AddFriends then
			return i
		end
	end
	return nil
end

local function Carousel(props)
	local appCompositionEnabled = FFlagLuaAppCompositionAlways or props.appCompositionEnabled
	local tokens = if defineFastFlag then useTokens() else nil
	local socialCarouselContext = useSocialCarouselContext()
	local tilesSeenCollection = useTilesSeenCollection()
	local containerFrame, setContainerFrame = React.useState(nil)
	local ref = React.useRef(nil)
	local ref2 = React.useRef({ startIndex = 1, endIndex = 1 })
	local ref3 = React.useRef(false)
	local ref4 = React.useRef(nil)
	local ref5 = React.useRef(nil)

	local v2
	if FFlagSocialCarouselShowLoadingSkeleton then
		v2 = not socialCarouselContext.isLoading and socialCarouselContext.friendCount > 0
	else
		v2 = socialCarouselContext.friendCount > 0
	end

	local FRIENDS_LABEL
	if not v2 then
		FRIENDS_LABEL = Constants.LOCALIZATION.FRIENDS_LABEL
	else
		FRIENDS_LABEL = {
			Constants.LOCALIZATION.FRIENDS_LABEL_WITH_COUNT,
			friendCount = socialCarouselContext.friendCount,
		}
	end

	local localization = useLocalization({ friendsLabel = FRIENDS_LABEL })
	local pageSideMargin = if not FFlagLuaAppCompositionAlways then usePageSideMargin(containerFrame) else nil
	local sideMargin = if appCompositionEnabled then nil else pageSideMargin
	local collectionLayoutParams = useCollectionLayoutParams(CollectionItemSize.XSmall, containerFrame, true, {
		sideMargin = sideMargin,
	})

	local isPhone
	if FFlagSocialCarouselXXSmallTiles or FFlagSocialCarouselXSmallTileText then
		isPhone = RobloxAppHooks.useDeviceType() == RobloxAppEnums.DeviceType.Phone
	else
		isPhone = false
	end

	local collectionLayout = useCollectionLayout(CollectionItemSize.XSmall)

	local v3
	if FFlagSocialCarouselXXSmallTiles and isPhone then
		v3 = collectionLayout.itemsPerRow + 1
	else
		v3 = collectionLayout.itemsPerRow
	end
	local current = if appCompositionEnabled then v3 else collectionLayoutParams.numColumns

	local state, setState = React.useState(Vector2.zero)
	local hasDeviceOrientation = RobloxAppHooks.useDeviceOrientation() ~= nil
	local screenSize = RobloxAppHooks.useScreenSize()
	local isColdStartLayoutReady = useColdStartLayoutReady(hasDeviceOrientation, screenSize, state.X, current)
	local onContainerSizeChanged = React.useCallback(function(vector2: Vector2)
		setState(vector2)
	end, {})

	local setState2
	local ref6
	if FFlagSocialCarouselLogNewFriendRequestsBadge then
		local addFriendsTileIndex = React.useMemo(function()
			return findAddFriendsTileIndex(socialCarouselContext.tiles) -- inferred equivalent call
		end, { socialCarouselContext.tiles })
		ref6 = React.useRef(nil)
		local state2
		state2, setState2 = React.useState(nil)
		local addFriendsTileIndex2
		if
			state2 ~= nil
			and addFriendsTileIndex ~= nil
			and addFriendsTileIndex >= state2.startIndex
			and addFriendsTileIndex <= state2.endIndex
		then
			addFriendsTileIndex2 = addFriendsTileIndex
		end

		useAddFriendsTileSeenImpression(addFriendsTileIndex2)
	end

	React.useEffect(function()
		if current ~= ref4.current then
			ref4.current = current
			ref3.current = false

			if ref5.current then
				pcall(task.cancel, ref5.current)
			end

			ref5.current = task.delay(0.2, function()
				ref3.current = true
				ref5.current = nil
			end)
		end
	end, { current })

	React.useEffect(function()
		return function()
			if ref5.current then
				pcall(task.cancel, ref5.current)
			end
		end
	end, {})

	local tileTextHeight = if FFlagSocialCarouselXSmallTileText and isPhone
		then Constants.XSMALL_TILE_TEXT_HEIGHT
		else Constants.TILE_TEXT_HEIGHT
	local getItemHeight = React.useCallback(
		function(x: number)
			return x + (if defineFastFlag then tileTextHeight * tokens.Config.UI.Scale else tileTextHeight)
		end,
		{
			if FFlagSocialCarouselXSmallTileText then tileTextHeight else nil,
			if FFlagSocialCarouselXSmallTileText and tokens then tokens.Config.UI.Scale else nil,
		}
	)

	local selectionOrderBase = socialCarouselContext.selectionOrderBase
	local isLoading = FFlagSocialCarouselShowLoadingSkeleton and socialCarouselContext.isLoading

	local scrollContext
	local activeByIndex
	local isPaused = false
	local onMarqueeFinished
	local onManualMarqueeStart
	local onManualMarqueeEnd
	local marqueeRunId
	local handsOff = false
	local desktopEnabled = false
	local consoleEnabled = false
	local marqueeShortTitlesEnabled = false
	if FFlagSocialCarouselInGameTitleMarquee then
		local flag = socialCarouselContext.source == Constants.ANALYTICS.SRC.HOMEPAGE_FRIENDS_CAROUSEL
		local carouselMarquee = useCarouselMarquee(
			ref,
			socialCarouselContext.tiles,
			if FFlagSocialCarouselBuildPresence then socialCarouselContext.openGameJoinCardUserId or socialCarouselContext.openBuildCardUserId else socialCarouselContext.openGameJoinCardUserId,
			{
				appCompositionEnabled = appCompositionEnabled,
				itemsPerRow = current,
				showSkeleton = isLoading,
				isColdStartLayoutReady = isColdStartLayoutReady,
				defaultSkeletonCount = 5,
				containerFrame = containerFrame,
				gutter = collectionLayout.gutter,
				carouselPeek = collectionLayout.carouselPeek,
				columnGap = collectionLayoutParams.columnGap,
				sideMargin = collectionLayoutParams.sideMargin,
				fractionalItemAmount = collectionLayoutParams.fractionalItemAmount,
				maxTilesToShow = collectionLayoutParams.maxTilesToShow,
			},
			socialCarouselContext.joinPopoverUserIdRef,
			socialCarouselContext.joinSheetUserIdRef,
			socialCarouselContext.source,
			flag
		)
		activeByIndex = carouselMarquee.activeByIndex
		isPaused = carouselMarquee.isPaused
		onMarqueeFinished = carouselMarquee.onMarqueeFinished
		onManualMarqueeStart = carouselMarquee.onManualMarqueeStart
		onManualMarqueeEnd = carouselMarquee.onManualMarqueeEnd
		marqueeRunId = carouselMarquee.marqueeRunId
		handsOff = carouselMarquee.handsOff
		desktopEnabled = carouselMarquee.desktopEnabled
		consoleEnabled = carouselMarquee.consoleEnabled
		marqueeShortTitlesEnabled = carouselMarquee.marqueeShortTitlesEnabled == true
		scrollContext = carouselMarquee.scrollContext
	end

	local v4 = if FFlagSocialCarouselXXSmallTiles then isPhone and appCompositionEnabled == true else nil

	local renderItem = React.useCallback(
		function(p, p2, p3)
			local v = if selectionOrderBase then selectionOrderBase + p2 else nil
			local v5
			local onMarqueeFinished2
			local v6
			local onManualMarqueeStart2
			local onManualMarqueeEnd2
			local v7
			local v8

			if FFlagSocialCarouselInGameTitleMarquee then
				v5, onMarqueeFinished2, v6, onManualMarqueeStart2, onManualMarqueeEnd2, v7, v8 = friendTileMarqueeProps( -- inferred equivalent call
					p.tileType, p2, activeByIndex, isPaused, marqueeRunId, onMarqueeFinished, onManualMarqueeStart,
					onManualMarqueeEnd, handsOff, desktopEnabled, consoleEnabled, marqueeShortTitlesEnabled
				)
			end

			local result = TileComponents[p.tileType](
				p,
				p2,
				p3,
				v,
				function(p4: string, p5: number, p6)
					if FFlagShowRequestsInCarouselForAllUsers and p6 then
						local current = ref2.current
						if p5 >= current.startIndex and p5 <= current.endIndex then
							tilesSeenCollection.addTileToCollection(p4, p5, p6)
						end
					end
					if props.onTileContentChanged then
						props.onTileContentChanged(
							p4,
							p5,
							if FFlagShowRequestsInCarouselForAllUsers and p6 then p6 else p
						)
					end
				end,
				v4,
				v5,
				onMarqueeFinished2,
				v6,
				onManualMarqueeStart2,
				onManualMarqueeEnd2,
				v7,
				v8
			)
			local entry = byTileType[p.tileType]
			if entry then
				local sortAnalyticsData = socialCarouselContext.sortAnalyticsData
				local source = socialCarouselContext.source or "carousel"
				local sortIndex = if sortAnalyticsData then sortAnalyticsData.sortIndex else 1
				result = React.cloneElement(result, {
					testId = `--social-social-carousel-view-{entry}-{source}-{sortIndex}-{p2}`,
				})
			end
			return result, p.tileType
		end,
		{
			selectionOrderBase,
			v4,
			props.onTileContentChanged,
			socialCarouselContext.source,
			socialCarouselContext.sortAnalyticsData,
			if FFlagShowRequestsInCarouselForAllUsers then tilesSeenCollection else nil,
			if FFlagSocialCarouselInGameTitleMarquee then activeByIndex else nil,
			if FFlagSocialCarouselInGameTitleMarquee then isPaused else nil,
			if FFlagSocialCarouselInGameTitleMarquee then onMarqueeFinished else nil,
			if FFlagSocialCarouselInGameTitleMarquee then marqueeRunId else nil,
			if FFlagSocialCarouselInGameTitleMarquee then onManualMarqueeStart else nil,
			if FFlagSocialCarouselInGameTitleMarquee then onManualMarqueeEnd else nil,
			if FFlagSocialCarouselInGameTitleMarquee then handsOff else nil,
			if FFlagSocialCarouselInGameTitleMarquee then desktopEnabled else nil,
			if FFlagSocialCarouselInGameTitleMarquee then consoleEnabled else nil,
			if FFlagSocialCarouselInGameTitleMarquee then marqueeShortTitlesEnabled else nil,
		}
	)

	local callback = React.useCallback(
		function(startIndex: number, endIndex: number)
			if FFlagSocialCarouselLogNewFriendRequestsBadge and setState2 ~= nil and ref6 ~= nil then
				local refCurrent = ref6.current
				if refCurrent == nil or refCurrent.startIndex ~= startIndex or refCurrent.endIndex ~= endIndex then
					local current2 = {
						startIndex = startIndex,
						endIndex = endIndex,
					}
					ref6.current = current2
					setState2(current2)
				end
			end

			if socialCarouselContext.unifiedLogging then
				socialCarouselContext.unifiedLogging.onCollectionViewabilityChanged(startIndex, endIndex)
			end

			if socialCarouselContext.tiles and containerFrame and ref.current and ref3.current then
				local refCurrent = ref.current
				local absoluteSize = containerFrame.AbsoluteSize
				local canvasPosition = refCurrent.CanvasPosition
				local ratio = absoluteSize.X / current
				local x = canvasPosition.X
				local x2 = absoluteSize.X

				local startIndex2 = math.max(1, math.floor(x / ratio) + 1)

				local endIndex2 = math.min(#socialCarouselContext.tiles, math.ceil((x + x2) / ratio))

				ref2.current = { startIndex = startIndex2, endIndex = endIndex2 }

				for i = startIndex2, endIndex2 do
					local tile = socialCarouselContext.tiles[i]
					if tile and tile.id then
						tilesSeenCollection.addTileToCollection(tile.id, i, tile)
					end
				end
			end
		end,
		{
			props.onViewableItemsChanged,
			socialCarouselContext.tiles,
			socialCarouselContext.unifiedLogging,
			containerFrame,
			ref,
			current,
			tilesSeenCollection,
			setState2,
			ref6,
		}
	)

	local result = React.useMemo(function()
		local result = {}
		if not FFlagSocialCarouselShowLoadingSkeleton then
			return result
		end

		local count = (current or 5) + 1
		for i = 1, count do
			result[i] = { id = "skeleton_" .. i, tileType = Tile.Skeleton }
		end
		return result
	end, { current })

	local v5 = if isLoading then result else socialCarouselContext.tiles
	local items = if not isColdStartLayoutReady then v else v5
	local carousel = React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ref = if FFlagShowRequestsInCarouselForAllUsers then props.carouselFrameRef else nil,
	}, {
		UIPadding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 0),
			PaddingRight = UDim.new(0, 0),
		}),
		CollectionCarousel = React.createElement(CollectionCarousel, {
			containerRef = setContainerFrame,
			scrollingFrameRef = ref,
			onContainerSizeChanged = onContainerSizeChanged,
			LayoutOrder = 1,
			title = localization.friendsLabel,
			items = items,
			renderItem = renderItem,
			getItemHeight = getItemHeight,
			collectionItemSize = if appCompositionEnabled then CollectionItemSize.XSmall else nil,
			numColumns = if appCompositionEnabled
				then (if FFlagSocialCarouselXXSmallTiles and isPhone then v3 else nil)
				else collectionLayoutParams.numColumns,
			fractionalItemAmount = if appCompositionEnabled then nil else collectionLayoutParams.fractionalItemAmount,
			columnGap = if appCompositionEnabled then nil else collectionLayoutParams.columnGap,
			sideMargin = if appCompositionEnabled then nil else collectionLayoutParams.sideMargin,
			maxItemsToShow = collectionLayoutParams.maxTilesToShow,
			thresholdFromEnd = collectionLayoutParams.loadMoreThreshold,
			onViewableItemsChanged = if isLoading or not isColdStartLayoutReady then nil else callback,
			onChangeCanvasPosition = if socialCarouselContext.unifiedLogging and not isLoading and isColdStartLayoutReady
				then socialCarouselContext.unifiedLogging.onCollectionViewabilityChanged
				else nil,

			onActivateHeader = props.onActivateHeader,
			headerComponent = if FFlagLuaAppFriendsSortHeaderByPosition
				then (if socialCarouselContext.hideCarouselHeader then React.createElement(React.Fragment, nil, {}) else nil)
				elseif socialCarouselContext.hideCarouselHeader or FFlagFlyoutHideFriendsHeader and FlyoutSidePanelIXP.isFriendsSortHeaderHiddenInFlyoutIxp()
				then React.createElement(React.Fragment, nil, {})
				else nil,
		}),

		ScreenSizeImpressionsTracker = if socialCarouselContext.unifiedLogging and isColdStartLayoutReady
			then socialCarouselContext.unifiedLogging.renderImpressionsTrackerComponent(ref)
			else nil,
	})

	if scrollContext == nil then
		return carousel
	end
	return React.createElement(MarqueeScrollContext.Provider, { value = scrollContext }, {
		Carousel = carousel,
	})
end

return Carousel