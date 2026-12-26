local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local VirtualizedList = require(parent.VirtualizedList)
local FlatList = VirtualizedList.FlatList

local useTokens = Foundation.Hooks.useTokens

local function getItemMetrics(p: number, columnGap: number, p2) -- 1 equivalent call inferred from this helper
	local itemsPerRow = math.floor((p + columnGap) / (p2.minimumItemWidth + columnGap))
	itemsPerRow = math.max(p2.minimumItemsPerRow, itemsPerRow)
	local itemWidth = math.floor((p - (itemsPerRow - 1) * columnGap) / itemsPerRow)

	return {
		itemsPerRow = itemsPerRow,
		itemWidth = itemWidth,
	}
end

local function chunkIntoRows(list, step: number)
	local result = table.create(math.ceil(math.max(#list, 1) / step))
	for i = 1, #list, step do
		table.insert(result, { unpack(list, i, math.min(i + step - 1, #list)) })
	end
	return result
end

local function VirtualizedGrid(props)
	local tokens = useTokens()

	local minItemWidth = props.minItemWidth
	local minColumns = props.minColumns or 1
	local fallbackNumColumns = props.fallbackNumColumns or 3
	local columnGap = props.columnGap or tokens.Gap.Small
	local rowGap = props.rowGap or tokens.Gap.Small

	local contentPaddingTop = props.contentPaddingTop or tokens.Padding.XSmall
	local contentPaddingBottom = props.contentPaddingBottom
	local hasListFooterSlot = props.ListFooterSlot ~= nil

	local v = tokens.Padding.XSmall * 2
	local keyExtractor = props.keyExtractor

	local state, setState = React.useState(props.lastMeasuredGridWidth or 0)

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		local x = guiObject.AbsoluteSize.X

		if x == 0 then
			return
		end
		setState(x)
		if props.onGridWidthChanged then
			props.onGridWidthChanged(x)
		end
	end, { props.onGridWidthChanged })

	local limit = if minItemWidth ~= nil and state > 0
		then getItemMetrics(state - v, columnGap, { -- inferred equivalent call
			minimumItemWidth = minItemWidth,
			minimumItemsPerRow = minColumns,
		}).itemsPerRow
		else fallbackNumColumns

	local data = React.useMemo(function()
		return chunkIntoRows(props.data, limit)
	end, { props.data, limit })

	local renderItem = React.useCallback(
		function(p)
			local item = p.item
			local layoutOrder = p.index
			local product = (layoutOrder - 1) * limit
			local flag = layoutOrder == #data

			local children = {}
			for layoutOrder2, v in item do
				local sum = product + layoutOrder2
				local key = if keyExtractor then keyExtractor(v, sum) else `Item{sum}`

				children[key] = React.createElement(Foundation.View, {
					tag = "size-full-0 auto-y",
					LayoutOrder = layoutOrder2,
				}, { Cell = props.renderItem(v, sum) })
			end

			for i = #item + 1, limit do
				children[`Filler{i}`] = React.createElement(Foundation.View, {
					tag = "size-full-0",
					LayoutOrder = i,
				})
			end

			return React.createElement(Foundation.View, {
				tag = "row flex-x-fill size-full-0 auto-y padding-x-xsmall",
				layout = {
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, columnGap),
				},
				padding = {
					top = if layoutOrder == 1 then UDim.new(0, contentPaddingTop) else UDim.new(0, 0),
					bottom = if flag and not hasListFooterSlot and contentPaddingBottom ~= nil
						then UDim.new(0, contentPaddingBottom)
						else UDim.new(0, rowGap),
				},
				LayoutOrder = layoutOrder,
			}, children)
		end,
		{
			data,
			limit,
			columnGap,
			rowGap,
			contentPaddingTop,
			contentPaddingBottom,
			hasListFooterSlot,
			props.renderItem,
			keyExtractor,
		}
	)

	local keyExtractor2 = React.useCallback(function(list, p: number)
		local item = list[1]
		if item ~= nil and keyExtractor then
			return keyExtractor(item, (p - 1) * limit + 1)
		end
		return `Row{p}`
	end, { keyExtractor, limit })

	local listFooterComponent
	if props.ListFooterSlot then
		listFooterComponent = React.createElement(Foundation.View, {
			tag = "size-full-0 auto-y",
			padding = {
				bottom = UDim.new(0, contentPaddingBottom or tokens.Padding.Medium),
			},
		}, { Footer = props.ListFooterSlot })
	end

	return React.createElement(Foundation.View, {
		tag = "size-full clip",
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
	}, {
		List = if minItemWidth ~= nil and state == 0
			then nil
			else React.createElement(FlatList, {
				data = data,
				renderItem = renderItem,
				keyExtractor = keyExtractor2,
				ListEmptyComponent = props.ListEmptySlot,
				ListHeaderComponent = props.ListHeaderSlot,
				ListFooterComponent = listFooterComponent,
				onEndReached = props.onEndReached,
				onScroll = props.onScroll,

				scrollEventThrottle = if props.onScroll then 0 else nil,
				onEndReachedThreshold = props.onEndReachedThreshold or 2,
				windowSize = props.windowSize or 10,
				initialNumToRender = props.initialNumToRender or 8,
				maxToRenderPerBatch = props.maxToRenderPerBatch or 1,
				updateCellsBatchingPeriod = props.updateCellsBatchingPeriod or 30,
				contentContainerStyle = {
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
				},
				style = {
					BackgroundTransparency = 1,
					ScrollBarThickness = 0,
					BorderSizePixel = 0,
					ClipsDescendants = false,
				},
			}),
	})
end

return VirtualizedGrid