local GameCollections = script:FindFirstAncestor("GameCollections")
local parent = GameCollections.Parent

local React = require(parent.React)
local GameTile = require(parent.GameTile)
local GameTileConstants = GameTile.GameTileConstants
local Responsive = require(parent.Responsive)
local usePreferredInput = Responsive.usePreferredInput
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy

local CollectionViews = require(parent.CollectionViews)
local CollectionGrid = CollectionViews.CollectionGrid
local useCollectionLayout = CollectionViews.useCollectionLayout
local useGetGameTileHeight = require(GameCollections.useGetGameTileHeight)
local useGameCollectionLayoutParams = require(GameCollections.useGameCollectionLayoutParams)
local getGameTileCollectionItemSize = require(parent.GameTile).getGameTileCollectionItemSize
local FFlagLuaAppCompositionAlways = require(parent.SharedFlags).FFlagLuaAppCompositionAlways

local v = {}

local function renderItem(_, _, _, _): (nil, string)
	return nil, "placeholder"
end

local function PlaceholderGameGrid(props)
	local appPolicy = useAppPolicy(function(p)
		return p.useGridPageLayout()
	end)
	local preferredInput = usePreferredInput()
	local isPointer = props.isHoverSupportEnabled and appPolicy and preferredInput == Responsive.Input.Pointer

	local gameTileLayoutType = props.gameTileLayoutType or "Narrow"
	local v2 = FFlagLuaAppCompositionAlways or props.appCompositionEnabled

	local gameTileCollectionItemSize = if v2 then getGameTileCollectionItemSize(gameTileLayoutType) else nil

	local current, setCurrent = React.useState(nil)
	local ref = React.useRef(current)
	ref.current = current

	local v3 = if appPolicy then nil else { sideMargin = props.sideMargin }
	local gameCollectionLayoutParams = useGameCollectionLayoutParams(gameTileLayoutType, current, false, v3)

	local itemsPerRow = useCollectionLayout(gameTileCollectionItemSize).itemsPerRow

	local v4 = if v2 then itemsPerRow else gameCollectionLayoutParams.numColumns

	local shouldHideTileTitle = props.shouldHideTileTitle or false
	local shouldHideTileMetadata = props.shouldHideTileMetadata or false
	local containedTile = props.containedTile or false
	local titleTextLines = GameTileConstants.TileTextLines[gameTileLayoutType]
		and GameTileConstants.TileTextLines[gameTileLayoutType].titleTextLines

	local getItemHeight = useGetGameTileHeight(
		isPointer,
		gameTileLayoutType,
		containedTile,
		shouldHideTileMetadata,
		shouldHideTileTitle,
		nil,
		nil,
		titleTextLines
	)

	if not FFlagLuaAppCompositionAlways then
		local ref2 = React.useRef(0)
		React.useEffect(
			function()
				if not v2 and gameCollectionLayoutParams.numColumns ~= ref2.current then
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
				v2,
			}
		)
	end

	local numRows = math.clamp(props.numRows, 0, 4)

	local items = React.useMemo(function()
		local result = {}
		for _ = 1, v4 * numRows do
			table.insert(result, v)
		end
		return result
	end, { v4, numRows })

	return React.createElement(React.Fragment, nil, {
		GameGrid = React.createElement(CollectionGrid, {
			collectionItemSize = if v2 then gameTileCollectionItemSize else nil,
			title = if numRows > 0 then props.title else nil,
			headerComponent = props.headerComponent,
			containerRef = setCurrent,
			verticalScrollingFrameRef = props.verticalScrollingFrameRef,
			hideHeaderButton = true,
			items = items,
			renderItem = renderItem,
			getItemHeight = getItemHeight,
			numColumns = if v2 then nil else gameCollectionLayoutParams.numColumns,
			columnGap = if v2 then nil else gameCollectionLayoutParams.columnGap,
			sideMargin = if v2 then nil else gameCollectionLayoutParams.sideMargin,
		}),
	})
end

return React.memo(PlaceholderGameGrid)