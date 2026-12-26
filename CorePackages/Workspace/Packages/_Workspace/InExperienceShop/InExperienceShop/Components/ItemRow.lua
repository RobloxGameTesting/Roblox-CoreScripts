local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local View = Foundation.View
local ShopItemTile = require(InExperienceShop.Components.ShopItemTile)
local computeShopRowTileWidths = require(InExperienceShop.Components.computeShopRowTileWidths)

local Types = require(InExperienceShop.Types)

local computeShopRowTileWidths2 = computeShopRowTileWidths.computeShopRowTileWidths

local function defaultRenderTile(
	props,
	p: number,
	_: number,
	tileLayoutContext,
	onItemActivated,
	categoryId: string?,
	shopPageType: string?
)
	local gridPositionRow = if tileLayoutContext then tileLayoutContext.gridPositionRow else nil

	return React.createElement(ShopItemTile, {
		itemId = props.id,
		itemType = props.itemType,
		name = props.name,
		thumbnail = props.thumbnail,
		price = props.price,
		userBasePriceInRobux = props.userBasePriceInRobux,
		universeId = props.universeId,
		categoryId = categoryId,
		gridPositionRow = gridPositionRow,
		gridPositionColumn = p,
		onItemActivated = onItemActivated,
		shopPageType = shopPageType,
		LayoutOrder = p,
	})
end

local function buildTileLayoutContext(
	items,
	columnCount: number,
	rowWidth: number,
	gap: number,
	gridPositionRow: number?,
	isFeaturedDoubleWidthRobux
)
	local found = false
	for k, item in items do
		if isFeaturedDoubleWidthRobux(item, k) then
			found = true
			break
		end
	end

	local shopRowTileWidths = computeShopRowTileWidths2(rowWidth, gap, columnCount, found)

	return {
		rowWidth = rowWidth,
		gap = gap,
		shopWidth = shopRowTileWidths.shopWidth,
		featuredRobuxWidth = shopRowTileWidths.featuredRobuxWidth,
		gridPositionRow = gridPositionRow,
		isFeaturedDoubleWidthRobux = isFeaturedDoubleWidthRobux,
	}
end

local function makeChildKey(item) -- 1 equivalent call inferred from this helper
	return "Item:" .. tostring(item.itemType) .. ":" .. item.id
end

local function ItemRow(props)
	local tokens = useTokens()
	local medium = tokens.Gap.Medium
	local state, setState = React.useState(0)

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		local x = guiObject.AbsoluteSize.X
		if x == 0 then
			return
		end
		setState(x)
	end, {})

	local isFeaturedDoubleWidthRobux = props.isFeaturedDoubleWidthRobux or function(_, _: number): boolean
		return false
	end

	local tileLayoutContext = React.useMemo(function()
		return buildTileLayoutContext(
			props.items,
			props.columnCount,
			state,
			medium,
			props.rowIndex,
			isFeaturedDoubleWidthRobux
		)
	end, { props.items, props.columnCount, state, medium, props.rowIndex, isFeaturedDoubleWidthRobux })

	local flag = props.renderTile ~= nil and state > 0

	local children = {}

	for k, item in props.items do
		local childKey = makeChildKey(item) -- inferred equivalent call
		if props.renderTile then
			children[childKey] = props.renderTile(item, k, tileLayoutContext)
		else
			children[childKey] = defaultRenderTile(
				item,
				k,
				props.columnCount,
				tileLayoutContext,
				props.onItemActivated,
				props.sectionId,
				props.shopPageType
			)
		end
	end

	if not flag then
		for i = #props.items + 1, props.columnCount do
			children["Filler" .. i] = React.createElement(View, {
				tag = "size-full-0",
				LayoutOrder = i,
			})
		end
	end

	return React.createElement(View, {
		tag = "row flex-x-fill gap-medium size-full-0 auto-y",
		LayoutOrder = props.LayoutOrder,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
	}, children)
end

return React.memo(ItemRow)