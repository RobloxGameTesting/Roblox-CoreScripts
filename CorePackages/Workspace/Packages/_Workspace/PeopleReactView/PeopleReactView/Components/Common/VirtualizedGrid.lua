local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local Foundation = require(parent.Foundation)
local View = Foundation.View

local VirtualizedItem = require(script.Parent.VirtualizedItem)

local GetScrollingFrameStore = require(PeopleReactView.Stores.GetScrollingFrameStore)
local GetVirtualizedGridStore = require(PeopleReactView.Stores.GetVirtualizedGridStore)

local function VirtualizedGrid(props)
	local signalState = SignalsReact.useSignalState(GetVirtualizedGridStore)
	local signalState2 = SignalsReact.useSignalState(signalState.getNumVirtualizedItems)

	local ref = React.useRef(nil)

	local joinedBindings = React.joinBindings({
		itemWidth = props.itemWidth,
		itemHeight = props.itemHeight,
		numColumns = props.numColumns,
	})

	local size = React.useMemo(function()
		return joinedBindings:map(function(value)
			return UDim2.new(
				1,
				0,
				0,
				math.ceil(props.numItems / value.numColumns) * (value.itemHeight + props.gapSize) - props.gapSize
			)
		end)
	end, { props.numItems, props.gapSize })

	React.useEffect(function()
		local effect
		local absoluteSizeChangedConnection

		if props.scrollingFrameStore and ref.current then
			local function handleCalculateVirtualizedGridLimits()
				signalState.calculateVirtualizedGridLimits(
					props.scrollingFrameStore.getCanvasPositionY(),
					props.scrollingFrameStore.getAbsoluteSizeY(),
					props.itemWidth:getValue(),
					props.itemHeight:getValue(),
					props.numColumns:getValue(),
					props.gapSize
				)
			end

			if props.onContainerWidthChanged then
				props.onContainerWidthChanged(ref.current.AbsoluteSize.X)
			end

			handleCalculateVirtualizedGridLimits()

			effect = Signals.createEffect(function(p)
				props.scrollingFrameStore.getCanvasPositionY(p)
				props.scrollingFrameStore.getAbsoluteSizeY(p)
				handleCalculateVirtualizedGridLimits()
			end)

			absoluteSizeChangedConnection = ref.current:GetPropertyChangedSignal("AbsoluteSize")
				:Connect(function()
					if props.onContainerWidthChanged then
						props.onContainerWidthChanged(ref.current.AbsoluteSize.X)
					end

					handleCalculateVirtualizedGridLimits()
				end)
		end

		return function()
			if effect then
				effect()
			end
			if absoluteSizeChangedConnection then
				absoluteSizeChangedConnection:Disconnect()
			end
		end
	end, { props.onContainerWidthChanged, props.scrollingFrameStore, props.gapSize })

	local children = {}

	local count = math.min(signalState2, props.numItems)
	for i = 1, count do
		children["VirtualizedItem_" .. i] = React.createElement(VirtualizedItem, {
			relativeIndex = i,
			getMinVirtualizedIndex = signalState.getMinVirtualizedIndex,
			getMaxVirtualizedIndex = signalState.getMaxVirtualizedIndex,
			itemWidth = props.itemWidth,
			itemHeight = props.itemHeight,
			numColumns = props.numColumns,
			gapSize = props.gapSize,
			getElement = props.getElement,
		})
	end

	return React.createElement(View, {
		Size = size,
		LayoutOrder = props.layoutOrder,
		ref = ref,
	}, children)
end

return React.memo(VirtualizedGrid)