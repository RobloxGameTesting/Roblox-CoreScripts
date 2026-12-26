local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local Dash = require(parent.Dash)
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Button = Foundation.Button
local ScrollBarVisibility = Foundation.Enums.ScrollBarVisibility
local ScrollView = Foundation.ScrollView
local View = Foundation.View

local useTokens = Foundation.Hooks.useTokens

local function GridItems(props)
	local children = {}
	for layoutOrder, item in props.items do
		children[layoutOrder] = React.createElement(View, {
			LayoutOrder = layoutOrder,
			Size = UDim2.fromOffset(props.itemSize.X, props.itemSize.Y),
		}, {
			Content = props.renderItem(item, layoutOrder),
		})
	end

	return React.createElement(View, {
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = props.LayoutOrder,
		tag = "auto-y size-full-0",
	}, {
		UIGridLayout = React.createElement("UIGridLayout", {
			CellPadding = UDim2.fromOffset(props.itemPadding.X, props.itemPadding.Y),
			CellSize = UDim2.fromOffset(props.itemSize.X, props.itemSize.Y),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		Children = React.createElement(React.Fragment, nil, children),
	})
end

local function ScrollingGridView(props)
	local state, setState = React.useState(Vector2.new(0, 0))
	local state2, setState2 = React.useState(0)

	local tokens = useTokens()

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize)
	end, {})

	local itemsPerRow = React.useMemo(function()
		return math.clamp(
			math.floor(state.X / props.itemConfig.minItemWidth),
			1,
			props.itemConfig.maxItemsPerRow
		)
	end, { state, props.itemConfig })

	local vector2 = React.useMemo(function(): Vector2
		local x = state.X
		x -= props.itemConfig.padding * (itemsPerRow - 1)

		local min = math.min(x / itemsPerRow, x)
		local product = min * props.aspectRatio

		return Vector2.new(math.floor(min), math.floor(product))
	end, { state, itemsPerRow, props.aspectRatio, props.itemConfig })

	local result = React.useMemo(function(): number
		if state.Y <= 0 then
			return 0
		end

		local rounded = math.floor(state.Y / vector2.Y)

		return math.max(rounded * itemsPerRow, props.itemConfig.minItemsPerPage)
	end, { state, vector2, itemsPerRow, props.itemConfig })

	local flag = state.X > 0 and state.Y > 0
	local shouldShowShowMoreButton = props.shouldShowShowMoreButton or state2 < #props.items

	React.useEffect(function()
		if state2 < result then
			setState2(result)
		end
	end, { state, result, state2 })

	local onActivated = React.useCallback(function()
		if state2 + result > #props.items and props.shouldShowShowMoreButton then
			props.onShowMoreCallback()
		end

		setState2(state2 + result)
	end, { state2, result, props.items, props.onShowMoreCallback })

	local items = React.useMemo(function()
		if shouldShowShowMoreButton then
			local min = math.min(#props.items, state2)
			return Dash.slice(props.items, 1, min)
		end
		return props.items
	end, { props.items, shouldShowShowMoreButton, state2 })

	if props.items == nil or #props.items == 0 then
		return React.createElement(View, {
			onAbsoluteSizeChanged = onAbsoluteSizeChanged,
			tag = "shrink size-full",
		}, { EmptyState = props.renderEmptyState() })
	end

	return React.createElement(View, {
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		tag = "shrink size-full",
	}, {
		GridViewContainer = React.createElement(
			View,
			{ tag = "size-full" },
			{
				ScrollView = React.createElement(ScrollView, {
					BorderSizePixel = 0,
					layout = {
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Top,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, tokens.Padding.Large),
					},
					LayoutOrder = if props.layoutOrder then props.layoutOrder else 1,
					scroll = {
						AutomaticCanvasSize = Enum.AutomaticSize.Y,
						CanvasSize = UDim2.fromScale(1, 0),
						ScrollingDirection = Enum.ScrollingDirection.Y,
						scrollBarVisibility = ScrollBarVisibility.None,
					},
					tag = "size-full",
				}, {
					UIPadding = if props.padding
						then React.createElement("UIPadding", {
							PaddingBottom = props.padding.bottom,
							PaddingTop = props.padding.top,
							PaddingLeft = props.padding.left,
							PaddingRight = props.padding.right,
						})
						else nil,

					GridView = if #props.items > 0 and flag
						then React.createElement(GridItems, {
							itemPadding = Vector2.new(props.itemConfig.padding, props.itemConfig.padding),
							items = items,
							itemsPerRow = itemsPerRow,
							itemSize = vector2,
							LayoutOrder = 1,
							renderItem = props.renderItem,
						})
						else nil,

					ShowMore = if shouldShowShowMoreButton
						then React.createElement(Button, {
							LayoutOrder = 2,
							onActivated = onActivated,
							size = Foundation.Enums.InputSize.Small,
							text = props.showMoreButtonText,
						})
						else nil,
				}),
			}
		),
	})
end

return ScrollingGridView