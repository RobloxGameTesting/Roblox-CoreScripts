local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local CollectionViews = require(parent.CollectionViews)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiSharedContent = require(parent.SduiSharedContent)
local SignalsReact = require(parent.SignalsReact)
local usePreferredTextSizeLineBudget = require(parent.SduiSharedUtilities).usePreferredTextSizeLineBudget
local FFlagSduiPreferredTextSizeLineBudgets = require(parent.SharedFlags).FFlagSduiPreferredTextSizeLineBudgets

local udim = UDim.new(0.5625, 48)

local function SduiCollectionGridPlaceholder(props)
	local tokens = Foundation.Hooks.useTokens()
	local scale = tokens.Config.UI.Scale
	local collectionLayout = CollectionViews.useCollectionLayout(props.collectionItemSize)
	local itemsPerRow = collectionLayout.itemsPerRow
	local gutter = collectionLayout.gutter
	local verticalGap = collectionLayout.verticalGap
	local container = SignalsReact.useSignalBinding(collectionLayout.getContainerWidth)
	local measured, setMeasured = React.useBinding(0)

	local preferredTextSizeLineBudget = if FFlagSduiPreferredTextSizeLineBudgets
		then usePreferredTextSizeLineBudget(props.preferredTextSizeLineCount)
		else 0

	local itemHeightFromWidth = props.itemHeightFromWidth or udim
	local rowCount = math.max(0, math.floor(props.rowCount or 3))
	local size_400 = if props.headerComponent then tokens.Size.Size_400 else 0
	local layout = React.useMemo(function()
		return {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, size_400),
		}
	end, { size_400 })
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setMeasured(guiObject.AbsoluteSize.X)
	end, { setMeasured })

	local cellSize, size = React.useMemo(
		function()
			local mapped = React.joinBindings({ measured = measured, container = container }):map(function(value): number
				local v = if value.measured > 0 then value.measured else value.container
				local itemWidth = CollectionViews.calculateItemWidth(itemsPerRow, gutter, 0, v, 0)
				return math.max(
					0,
					itemWidth * itemHeightFromWidth.Scale
						+ itemHeightFromWidth.Offset * scale
						+ preferredTextSizeLineBudget
				)
			end)

			local udim = UDim.new(1 / itemsPerRow, math.floor(-gutter * (itemsPerRow - 1) / itemsPerRow))
			local mapped2 = mapped:map(function(offset: number)
				return UDim2.new(udim, UDim.new(0, offset))
			end)
			return mapped2, mapped:map(function(value: number)
				return UDim2.new(1, 0, 0, rowCount * math.floor(value) + math.max(0, rowCount - 1) * verticalGap)
			end)
		end,
		{
			measured,
			container,
			itemsPerRow,
			gutter,
			itemHeightFromWidth,
			scale,
			preferredTextSizeLineBudget,
			rowCount,
			verticalGap,
		}
	)

	if rowCount == 0 then
		return nil
	end

	local headerComponent = props.headerComponent
	local itemPlaceholderComponent = props.itemPlaceholderComponent
	local transparencyBinding = props.transparencyBinding
	if transparencyBinding then
		local v = { transparencyBinding = transparencyBinding }
		if headerComponent then
			headerComponent = SduiCoreSystem.cloneWithLocalProps(headerComponent, v)
		end
		if itemPlaceholderComponent then
			itemPlaceholderComponent = SduiCoreSystem.cloneWithLocalProps(itemPlaceholderComponent, v)
		end
	end

	local child = itemPlaceholderComponent or React.createElement(SduiSharedContent.SduiPlaceholderTile, {
		imageAspectRatio = 16 / 9,
		transparencyBinding = transparencyBinding,
	})

	local children = {
		Layout = React.createElement("UIGridLayout", {
			CellSize = cellSize,
			CellPadding = UDim2.fromOffset(gutter, verticalGap),
			FillDirectionMaxCells = itemsPerRow,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	}
	for i = 1, rowCount * itemsPerRow do
		children[`Placeholder{i}`] = child
	end

	return React.createElement(Foundation.View, {
		tag = "size-full-0 auto-y",
		backgroundStyle = tokens.Color.None,
		LayoutOrder = props.layoutOrder,
		Position = props.position,
		ZIndex = props.zIndex,
		testId = props.testId,
		layout = layout,
	}, {
		HeaderContainer = if headerComponent
			then React.createElement(Foundation.View, {
				tag = "col align-x-center size-full-0 auto-y",
				backgroundStyle = tokens.Color.None,
				LayoutOrder = 1,
			}, { Header = headerComponent })
			else nil,

		Grid = React.createElement(Foundation.View, {
			backgroundStyle = tokens.Color.None,
			LayoutOrder = 2,
			Size = size,
			onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		}, children),
	})
end

return React.memo(SduiCollectionGridPlaceholder)