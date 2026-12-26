local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent
local React = require(parent.React)

local VirtualizedFeedView = require(script.Parent.VirtualizedFeedView)
local AssetPickerTile = require(script.Parent.AssetPickerTile)
local getGridMetrics = require(AvatarExperienceProfilePictureEditor.Utils.getGridMetrics)

local function useAssetPickerVirtualizedFeedViewModel(props)
	local containerWidth, setContainerWidth = React.useState(props.initialContainerWidth)
	local gridMetrics = React.useMemo(
		function()
			return getGridMetrics({
				containerWidth = containerWidth,
				minTileSize = props.minTileSize,
				gap = props.gap,
				horizontalPadding = props.horizontalPadding,
				strokeInset = props.strokeInset,
			})
		end,
		{
			containerWidth,
			props.minTileSize,
			props.gap,
			props.horizontalPadding,
			props.strokeInset,
		}
	)

	local rows = React.useMemo(function()
		local result = {}
		for i, item in props.items do
			local index = math.floor((i - 1) / gridMetrics.itemsPerRow) + 1
			local list = result[index]
			if list == nil then
				list = {}
				result[index] = list
			end
			table.insert(list, item)
		end
		return result
	end, { props.items, gridMetrics.itemsPerRow })

	local onContainerWidthChanged = React.useCallback(function(p: number)
		setContainerWidth(p)
	end, {})

	local ref = React.useRef(nil)
	local onEndReached = React.useCallback(
		function()
			if
				not props.hasMoreItems
				or props.isLoadingMore
				or props.hasLoadMoreError
				or ref.current == props.items
			then
				return
			end

			ref.current = props.items
			props.onMoreItems()
		end,
		{
			props.items,
			props.hasMoreItems,
			props.isLoadingMore,
			props.hasLoadMoreError,
			props.onMoreItems,
		}
	)

	return {
		rows = rows,
		itemsPerRow = gridMetrics.itemsPerRow,
		gap = props.gap,
		selectedId = props.selectedId,
		onSelect = props.onSelect,
		onDetailsActivated = props.onDetailsActivated,
		labels = props.labels,
		onContainerWidthChanged = onContainerWidthChanged,
		onEndReached = onEndReached,
		isLoadingMore = props.isLoadingMore,
		hasLoadMoreError = props.hasLoadMoreError,
		onRetryLoadMore = props.onRetryLoadMore,
		listHeaderComponent = props.listHeaderComponent,
		listFooterComponent = props.listFooterComponent,
		horizontalPadding = props.horizontalPadding + props.strokeInset,
		LayoutOrder = props.LayoutOrder,
	}
end

return useAssetPickerVirtualizedFeedViewModel