local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local Foundation = require(parent.Foundation)
local View = Foundation.View

local function VirtualizedItem(props)
	local state, setState = React.useState(-1)

	local size = React.useMemo(function()
		return React.joinBindings({ itemWidth = props.itemWidth, itemHeight = props.itemHeight }):map(function(value)
			return UDim2.fromOffset(value.itemWidth, value.itemHeight)
		end)
	end, {})

	local joinedBindings = React.joinBindings({
		numColumns = props.numColumns,
		itemWidth = props.itemWidth,
		itemHeight = props.itemHeight,
	})

	local position = React.useMemo(function()
		return joinedBindings:map(function(data)
			return UDim2.fromOffset(
				(state - 1) % data.numColumns * (data.itemWidth + props.gapSize),
				math.floor((state - 1) / data.numColumns) * (data.itemHeight + props.gapSize)
			)
		end)
	end, { state, props.gapSize })

	React.useEffect(function()
		local effect = Signals.createEffect(function(p)
			local minVirtualizedIndex = props.getMinVirtualizedIndex(p)
			local maxVirtualizedIndex = props.getMaxVirtualizedIndex(p)
			local v = maxVirtualizedIndex - minVirtualizedIndex + 1
			local v2 = (minVirtualizedIndex - 1) % v + 1
			local sum = minVirtualizedIndex + (props.relativeIndex - v2) % v
			setState(sum)
		end)

		return function()
			effect()
		end
	end, { props.relativeIndex, props.getMinVirtualizedIndex, props.getMaxVirtualizedIndex })

	return React.createElement(View, {
		Size = size,
		Position = position,
		ZIndex = if state == 1 then 2 else 1,
	}, { Item = props.getElement(state) })
end

return React.memo(VirtualizedItem)