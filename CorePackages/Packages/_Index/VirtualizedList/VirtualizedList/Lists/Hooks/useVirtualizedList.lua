-- 9 of 9 functions are the same as in VirtualizedList 1.6.3 (jsdotlua/virtualized-list-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent.Parent
local Packages = srcWorkspace.Parent

local React = require(Packages.React)

local function calculateBounds(virtualizedItems, windowHeight: number, scrollHeight: number): Vector3
	scrollHeight = math.max(scrollHeight, 0)

	local y = 0

	local startIndex = 0
	local endIndex = 0

	for index, virtualizedItem in virtualizedItems do
		if scrollHeight >= y then
			startIndex = index
		end

		y += virtualizedItem.height

		if scrollHeight <= y then
			endIndex = index
		end

		if y >= scrollHeight + windowHeight then
			break
		end
	end

	return Vector3.new(startIndex, endIndex)
end

local function useVirtualizedList(props)
	local windowHeight, setWindowHeight = React.useState(0)
	local bounds, setBounds = React.useState(function()
		return calculateBounds(props.virtualizedItems, windowHeight, 0)
	end)

	local lastScrollHeightRef = React.useRef(0)
	local setScrollHeight = React.useCallback(function(scrollHeight: number)
		if lastScrollHeightRef.current == scrollHeight then
			return
		end

		lastScrollHeightRef.current = scrollHeight
		setBounds(calculateBounds(props.virtualizedItems, windowHeight, scrollHeight))
	end, { windowHeight, props.virtualizedItems })

	React.useEffect(function()
		local scrollingFrame = props.scrollingFrameRef.current
		if scrollingFrame == nil then
			return
		end

		setWindowHeight(scrollingFrame.AbsoluteWindowSize.Y)
		setScrollHeight(scrollingFrame.CanvasPosition.Y)

		local absoluteSizeChangedConnection = scrollingFrame:GetPropertyChangedSignal("AbsoluteWindowSize")
			:Connect(function()
				setWindowHeight(scrollingFrame.AbsoluteWindowSize.Y)
			end)

		local canvasPositionChangedConnection = scrollingFrame:GetPropertyChangedSignal("CanvasPosition")
			:Connect(function()
				setScrollHeight(scrollingFrame.CanvasPosition.Y)
			end)

		return function()
			absoluteSizeChangedConnection:Disconnect()
			canvasPositionChangedConnection:Disconnect()
		end
	end, { setScrollHeight })

	local totalHeight = React.useMemo(function()
		local total = 0

		for _, virtualizedItem in props.virtualizedItems do
			total += virtualizedItem.height
		end

		return total
	end, { props.virtualizedItems })

	React.useEffect(function()
		local scrollingFrame = props.scrollingFrameRef.current
		if scrollingFrame then
			scrollingFrame.CanvasSize = UDim2.new(1, 0, 0, totalHeight)
		end
	end, { totalHeight })

	React.useLayoutEffect(function()
		setBounds(calculateBounds(props.virtualizedItems, windowHeight, lastScrollHeightRef.current))
	end, { windowHeight, props.virtualizedItems })

	local scrollToKey = React.useCallback(function(key: string)
		local scrollingFrame = props.scrollingFrameRef.current
		assert(scrollingFrame ~= nil, "VirtualizedList has not been mounted yet")

		local totalY = 0

		for _, item in props.virtualizedItems do
			if item.key == key then
				scrollingFrame.CanvasPosition = Vector2.new(0, totalY)
				return
			end

			totalY += item.height
		end
	end, { props.virtualizedItems })

	local itemNodes = {}
	local startY = 0

	for index = 1, bounds.X - 1 do
		local virtualizedItem = props.virtualizedItems[index]
		if virtualizedItem == nil then
			break
		end

		startY += virtualizedItem.height
	end

	for index = bounds.X, bounds.Y do
		local virtualizedItem = props.virtualizedItems[index]
		if virtualizedItem == nil then
			break
		end

		itemNodes[virtualizedItem.key] = React.createElement("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(0, startY),
			Size = UDim2.new(1, 0, 0, virtualizedItem.height),
		}, props.renderItem(virtualizedItem))

		startY += virtualizedItem.height
	end

	return itemNodes, scrollToKey
end

return useVirtualizedList