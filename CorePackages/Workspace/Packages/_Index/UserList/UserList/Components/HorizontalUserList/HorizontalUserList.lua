local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Types = require(UserList.Common.Types)
local Enums = require(UserList.Common.Enums)
local useCompactTileHeight = require(UserList.Common.useCompactTileHeight)
local Cryo = require(parent.Cryo)

local CollectionViews = require(parent.CollectionViews)
local CollectionCarousel = CollectionViews.CollectionCarousel
local useCollectionLayoutParams = CollectionViews.useCollectionLayoutParams
local usePageSideMargin = CollectionViews.usePageSideMargin
local CollectionViewTypes = CollectionViews.CollectionViewTypes
local CollectionItemSize = CollectionViewTypes.CollectionItemSize

local useEntities = require(UserList.Hooks.useEntities)
local useEntitySelectionHandler = require(UserList.Hooks.useEntitySelectionHandler)
local useRenderEntity = require(UserList.Hooks.useRenderEntity)

local SocialCommon = require(parent.SocialCommon)
local useIsWideMode = SocialCommon.Hooks.useIsWideMode

local defineFastFlag = game:DefineFastFlag("AdjustHorizontalUserListSizeForMobile", false)
local FFlagLuaAppCompositionAlways = require(parent.SharedFlags).FFlagLuaAppCompositionAlways

local FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint = require(parent.SharedFlags).FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint
local FFlagUserListRowSelectionOriginSource = require(UserList.Flags.FFlagUserListRowSelectionOriginSource)

local function HorizontalUserList(props)
	local v = FFlagLuaAppCompositionAlways or props.appCompositionEnabled
	local state, containerRef = React.useState(nil)
	local ref = React.useRef(nil)
	local scrollingFrameRef = props.scrollingFrameRef or ref

	local isWideMode = useIsWideMode()

	local v2
	if defineFastFlag then
		v2 = if isWideMode then CollectionItemSize.Small else CollectionItemSize.Medium
	else
		v2 = CollectionItemSize.Small
	end

	local pageSideMargin = if not FFlagLuaAppCompositionAlways then usePageSideMargin(state) else nil
	local sideMargin = if v then nil else pageSideMargin
	local collectionLayoutParams = useCollectionLayoutParams(v2, state, true, { sideMargin = sideMargin })

	local compactTileHeight = useCompactTileHeight()
	local getItemHeight = React.useCallback(function(_: number)
		return compactTileHeight
	end, { compactTileHeight })

	local entities = useEntities(props.entities)
	local onActivated = useEntitySelectionHandler(
		props.onRowSelected,
		if FFlagUserListRowSelectionOriginSource then props.rowSelectionConfig else nil
	)
	local renderEntity = useRenderEntity({
		entitiesMap = entities.entitiesMap,
		onActivated = onActivated,
		renderRow = props.renderRow,
		layoutMode = Enums.LayoutMode.Horizontal,
		configs = props.listConfigs,
	})

	local renderItem = React.useCallback(
		function(p: string, p2: number, udim: UDim2, _: number?)
			return renderEntity(p, p2, udim), p
		end,
		{ renderEntity }
	)

	local items = React.useMemo(function()
		local result = {}
		for _, entity in props.entities do
			table.insert(result, entity.id)
		end
		return result
	end, { props.entities })

	local joined = Cryo.Dictionary.join({}, props.collectionCarouselConfigs or {}, {
		title = props.header and props.header.title or nil,
		onActivateHeader = props.header and props.header.onTitleActivated or nil,
		headerMenuItems = if FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint and props.header
			then props.header.menuItems
			else nil,

		containerRef = containerRef,
		scrollingFrameRef = scrollingFrameRef,
		items = items,
		renderItem = renderItem,
		getItemHeight = getItemHeight,
		collectionItemSize = if v then v2 else nil,
		numColumns = if v then nil else collectionLayoutParams.numColumns,
		fractionalItemAmount = if v then nil else collectionLayoutParams.fractionalItemAmount,
		columnGap = if v then nil else collectionLayoutParams.columnGap,
		sideMargin = if v then nil else collectionLayoutParams.sideMargin,
		maxItemsToShow = collectionLayoutParams.maxTilesToShow,
		scrollingEnabledOverride = props.scrollEnabled,
	})

	return React.createElement(View, {
		tag = "size-0-full auto-x row",
		LayoutOrder = props.layoutOrder,
	}, { React.createElement(CollectionCarousel, joined) })
end

return HorizontalUserList