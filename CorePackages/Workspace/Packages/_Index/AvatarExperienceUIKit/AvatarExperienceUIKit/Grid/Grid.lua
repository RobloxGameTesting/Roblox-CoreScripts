local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)
local mutedError = require(parent.Loggers).mutedError

local defineFastFlag = game:DefineFastFlag("AXDebugGridShouldErrorOnInvalidRowCount", false)

local FFlagAXGridKeepPlaceholderTileOnLoad = require(parent.AvatarExperienceFlags).FFlagAXGridKeepPlaceholderTileOnLoad

local function GridRow(props)
	local children = {
		GridRowLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	}
	for layoutOrder, item in props.items do
		local v = `item-{props.getItemId(item)}-{layoutOrder}`
		local name
		if FFlagAXGridKeepPlaceholderTileOnLoad and props.getItemKey then
			name = v
			v = props.getItemKey(item, layoutOrder)
		end
		children[v] = React.createElement("Frame", {
			Name = name,
			Size = UDim2.new(UDim.new(1 / props.itemsPerRow, 0), UDim.new(0, 0)),
			AutomaticSize = Enum.AutomaticSize.Y,
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			LayoutOrder = layoutOrder,
		}, {
			Padding = React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, props.gapHorizontal / 2),
				PaddingRight = UDim.new(0, props.gapHorizontal / 2),
			}),
			Content = props.renderItem({
				item = item,
				index = (props.rowIndex - 1) * props.itemsPerRow + layoutOrder,
				gridInformation = {
					row = props.rowIndex,

					column = (layoutOrder - 1) % props.itemsPerRow + 1,
				},
			}),
		})
	end

	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
	}, children)
end

local forwardRef = React.forwardRef(function(props, ref)
	local itemsPerRow = if props.itemsPerRow <= 0 then 1 else props.itemsPerRow
	if defineFastFlag and props.itemsPerRow <= 0 then
		mutedError(`itemsPerRow must be a positive number greater than 0, received {itemsPerRow}`)
	end
	local gapVertical = props.gapVertical or 0
	local gapHorizontal = props.gapHorizontal or 0

	local count = math.ceil(#props.items / itemsPerRow)

	local children = {
		GridLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, gapVertical),
		}),

		Padding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, -gapHorizontal / 2),
			PaddingRight = UDim.new(0, -gapHorizontal / 2),
		}),
	}

	for i = 1, count do
		local v = (i - 1) * itemsPerRow + 1
		local items = {}
		table.move(props.items, v, v + itemsPerRow - 1, v, items)
		children["row-" .. tostring(i)] = React.createElement(GridRow, {
			items = items,
			itemsPerRow = itemsPerRow,
			renderItem = props.renderItem,
			getItemId = props.getItemId,
			getItemKey = if FFlagAXGridKeepPlaceholderTileOnLoad then props.getItemKey else nil,
			LayoutOrder = i,
			gapHorizontal = gapHorizontal,
			rowIndex = i,
		})
	end

	return React.createElement("Frame", {
		Size = props.Size or UDim2.fromScale(1, 1),
		AutomaticSize = props.AutomaticSize,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
		ref = ref,
	}, children)
end)

return forwardRef