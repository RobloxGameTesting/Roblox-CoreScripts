local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)

local AssetPickerErrorBody = require(script.Parent.AssetPickerErrorBody)
local AssetPickerTile = require(script.Parent.AssetPickerTile)

local View = Foundation.View
local Loading = Foundation.Loading
local IconSize = Foundation.Enums.IconSize
local VirtualizedFeed = AvatarExperienceUIKit.FeedComponents.VirtualizedFeed

local function AssetPickerVirtualizedFeedView(props)
	local function renderRow(p)
		local children = {}
		for layoutOrder, item in p.item do
			local layoutOrder2 = (p.index - 1) * props.itemsPerRow + layoutOrder
			children[`item-{item.id}`] = React.createElement(View, {
				Size = UDim2.new(1 / props.itemsPerRow, 0, 0, 0),
				tag = "auto-y",
				LayoutOrder = layoutOrder,
				padding = {
					left = UDim.new(0, props.gap / 2),
					right = UDim.new(0, props.gap / 2),
				},
			}, {
				Tile = React.createElement(AssetPickerTile, {
					item = item,
					selectedId = props.selectedId,
					onSelect = props.onSelect,
					onDetailsActivated = props.onDetailsActivated,
					labels = props.labels,
					layoutOrder = layoutOrder2,
				}),
			})
		end

		return React.createElement(View, {
			tag = "row align-x-left align-y-top size-full-0 auto-y",
			LayoutOrder = p.index,
			padding = {
				left = UDim.new(0, props.horizontalPadding - props.gap / 2),
				right = UDim.new(0, props.horizontalPadding - props.gap / 2),
				bottom = UDim.new(0, props.gap),
			},
		}, children)
	end

	local element
	if props.isLoadingMore then
		element = React.createElement(
			View,
			{ tag = "align-x-center size-full-0 auto-y padding-large" },
			{
				Loading = React.createElement(Loading, { size = IconSize.Medium }),
			}
		)
	elseif props.hasLoadMoreError then
		element = React.createElement(AssetPickerErrorBody, { onRetry = props.onRetryLoadMore })
	end

	local listFooterComponent = element or props.listFooterComponent

	return React.createElement(VirtualizedFeed, {
		data = props.rows,
		renderItem = renderRow,
		onContainerWidthChanged = props.onContainerWidthChanged,
		onEndReached = props.onEndReached,
		onEndReachedThreshold = 0.5,
		ListHeaderComponent = props.listHeaderComponent,
		ListFooterComponent = listFooterComponent,
		shouldWrapFooter = false,
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.fromScale(1, 1),
	})
end

return AssetPickerVirtualizedFeedView