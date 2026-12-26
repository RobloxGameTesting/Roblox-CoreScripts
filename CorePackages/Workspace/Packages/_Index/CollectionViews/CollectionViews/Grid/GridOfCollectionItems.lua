local CollectionViews = script:FindFirstAncestor("CollectionViews")
local parent = CollectionViews.Parent
local React = require(parent.React)
local Cryo = require(parent.Cryo)
local ArgCheck = require(parent.ArgCheck)
local calculateRelativeColumnGap = require(CollectionViews.Grid.calculateRelativeColumnGap)

local defineFastFlag = game:DefineFastFlag("LuaAppFixCollectionGridWindowAbsoluteCanvasSize", false)
local defineFastFlag2 = game:DefineFastFlag("LuaAppGridReuseUnchangedTileElements2", false)
local FFlagLuaAppCollectionGridRemeasureOnMove = require(parent.SharedFlags).FFlagLuaAppCollectionGridRemeasureOnMove

local defineFastInt = game:DefineFastInt("LuaAppCollectionGridScrollSettleMs", 150)

local v = {
	maxNumRows = math.huge,
	numColumns = 1,
	bufferRowsBelowScreen = 4,
	bufferRowsAboveScreen = 4,
	columnGap = 0,
	sideMargin = 0,
	verticalPadding = 0,
	thresholdRowsFromBottom = 0,
}

local function GridOfCollectionItems(p)
	local joined = Cryo.Dictionary.join(v, p)
	local ref = React.useRef(nil)

	local min = math.min(math.ceil(#joined.items / joined.numColumns), joined.maxNumRows)

	local mapped = joined.itemSizeBinding:map(function(vector2: Vector2)
		return min * (vector2.Y + joined.verticalPadding) - joined.verticalPadding
	end)

	local state, setState = React.useState(-1)
	local state2, setState2 = React.useState(-1)

	local state3, setState3 = React.useState(joined.bufferRowsBelowScreen + joined.bufferRowsAboveScreen)

	React.useEffect(
		function()
			local connections = {}
			local thread
			if joined.verticalScrollingFrameRef and joined.verticalScrollingFrameRef.current and ref.current then
				local current = ref.current
				local current2 = joined.verticalScrollingFrameRef.current
				local y = joined.itemSizeBinding:getValue().Y

				local y2 = current2.AbsolutePosition.Y

				local y3 = current2.AbsoluteWindowSize.Y

				local clamped = math.max(1, y + joined.verticalPadding)
				local v = math.ceil(y3 / clamped) + 1

				local function calculateOffsetOfGrid() -- 2 equivalent calls inferred from this helper
					return current.AbsolutePosition.Y + current2.CanvasPosition.Y - y2
				end

				local offsetOfGrid = calculateOffsetOfGrid() -- inferred equivalent call

				local function updateRowsToRender()
					local y = current2.CanvasPosition.Y
					local y4 = joined.itemSizeBinding:getValue().Y
					local clamped = math.max(1, y4 + joined.verticalPadding)
					local difference = min * (y4 + joined.verticalPadding) - joined.verticalPadding

					local difference2 = offsetOfGrid - y

					local product = joined.bufferRowsAboveScreen * clamped
					local product2 = joined.bufferRowsBelowScreen * clamped
					local v2, v3

					if difference2 > y3 + product2 or difference2 + difference < -product then
						v2 = -1
						v3 = -1
					else
						local rounded = math.floor(-difference2 / clamped)

						v2 = math.max(1, rounded + 1 - joined.bufferRowsAboveScreen)

						local sum = v + joined.bufferRowsBelowScreen
						local v4
						if rounded <= 0 then
							v4 = sum + rounded
						else
							v4 = sum + math.min(rounded, joined.bufferRowsAboveScreen)
						end

						local clamped2 = math.max(1, v4)
						v3 = math.min(min, v2 + clamped2 - 1)
					end

					setState(v2)
					setState2(v3)
				end

				local function updateWindowParams()
					local y = joined.itemSizeBinding:getValue().Y
					local clamped = math.max(1, y + joined.verticalPadding)
					y2 = current2.AbsolutePosition.Y
					y3 = current2.AbsoluteWindowSize.Y
					offsetOfGrid = calculateOffsetOfGrid() -- inferred equivalent call
					v = math.ceil(y3 / clamped) + 1
					setState3(
						math.min(
							min,
							v + joined.bufferRowsBelowScreen + joined.bufferRowsAboveScreen
						)
					)

					updateRowsToRender()
				end

				table.insert(
					connections,
					current2:GetPropertyChangedSignal("AbsolutePosition"):Connect(updateWindowParams)
				)

				table.insert(
					connections,
					current2:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(updateWindowParams)
				)

				table.insert(
					connections,
					current2:GetPropertyChangedSignal(defineFastFlag and "AbsoluteCanvasSize" or "CanvasSize")
						:Connect(updateWindowParams)
				)

				if FFlagLuaAppCollectionGridRemeasureOnMove then
					local duration = defineFastInt / 1000
					local lastTime = 0

					local function onSettleTimer()
						local duration2 = duration - (os.clock() - lastTime)
						if duration2 > 0 then
							thread = task.delay(duration2, onSettleTimer)
						else
							thread = nil
							if current.Parent and current2.Parent then
								updateWindowParams()
							end
						end
					end

					table.insert(
						connections,
						current2:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
							lastTime = os.clock()

							if not thread then
								thread = task.delay(duration, onSettleTimer)
							end

							updateRowsToRender()
						end)
					)
				else
					table.insert(
						connections,
						current2:GetPropertyChangedSignal("CanvasPosition"):Connect(updateRowsToRender)
					)
				end

				updateWindowParams()
			else
				setState(1)
				setState2(min)
				setState3(min)
			end
			return function()
				if FFlagLuaAppCollectionGridRemeasureOnMove and thread then
					task.cancel(thread)
					thread = nil
				end

				for _, connection in connections do
					connection:Disconnect()
				end
			end
		end,
		{
			ref,
			min,
			joined.itemSizeBinding,
			joined.verticalScrollingFrameRef,
			joined.verticalPadding,
			joined.bufferRowsAboveScreen,
			joined.bufferRowsBelowScreen,
			joined.onViewableItemsChanged,
		}
	)

	state2 = math.min(state2, min)

	local start = math.max(-1, (state - 1) * joined.numColumns + 1)
	local limit = math.max(-1, math.min(#joined.items, state2 * joined.numColumns))

	React.useEffect(function()
		if joined.onViewableItemsChanged then
			joined.onViewableItemsChanged(start, limit)
		end
	end, { start, limit, joined.onViewableItemsChanged })

	local ref2 = React.useRef(nil)
	React.useEffect(
		function()
			local flag = state2 >= min - joined.thresholdRowsFromBottom and ref2.current ~= joined.items

			if flag and joined.onReachedThresholdFromEnd then
				joined.onReachedThresholdFromEnd()
				ref2.current = joined.items
			end
		end,
		{
			state2,
			min,
			joined.thresholdRowsFromBottom,
			joined.onReachedThresholdFromEnd,
			joined.items,
		}
	)

	local ref3 = if defineFastFlag2 then React.useRef({}) else nil

	local children = React.useMemo(
		function()
			local result = {}

			if
				state <= 0
				or state2 < state
				or start <= 0
				or limit < start
				or joined.numColumns <= 0
				or min - state < 0
			then
				if defineFastFlag2 then
					ref3.current = {}
				end
				return nil
			end

			ArgCheck.assert(state >= 1)
			ArgCheck.assert(state2 >= state and state2 <= min)

			if state > 1 then
				local v = state - 1
				result.Padding = React.createElement("UIPadding", {
					PaddingTop = joined.itemSizeBinding:map(function(vector2: Vector2)
						return UDim.new(0, v * (vector2.Y + joined.verticalPadding))
					end),
				})
			end

			local v = min - state + 1

			ArgCheck.assert(v >= 1)
			ArgCheck.assert(joined.numColumns >= 1)

			local v2 = joined.numColumns - 1
			local v3 = v - 1
			local udim = UDim2.new(
				1 / joined.numColumns,
				math.floor(-(v2 / joined.numColumns) * joined.columnGap),
				1 / v,
				math.floor(-(v3 / v) * joined.verticalPadding)
			)
			local rounded = math.floor(v2 / joined.numColumns * joined.columnGap)
			local difference = rounded * joined.numColumns - joined.columnGap * v2
			local xOffset = joined.columnGap + difference / v2
			local cellPadding = if joined.disableRelativeGap
				then UDim2.new(0, xOffset, 0, joined.verticalPadding)
				else joined.itemSizeBinding:map(function(vector2: Vector2): UDim2
					local xScale = calculateRelativeColumnGap(
						joined.numColumns,
						joined.columnGap,
						vector2.X,
						joined.sideMargin
					)
					return UDim2.new(xScale, 0, 0, joined.verticalPadding)
				end)

			result.Layout = React.createElement("UIGridLayout", {
				FillDirectionMaxCells = joined.numColumns,
				CellPadding = cellPadding,
				CellSize = udim,
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				SortOrder = Enum.SortOrder.LayoutOrder,
			})

			ArgCheck.assert(start >= 1)
			ArgCheck.assert(limit >= start and limit <= #joined.items)
			if defineFastFlag2 then
				local current = ref3.current
				local current2 = {}
				local product = state3 * joined.numColumns
				for i = start, limit do
					if i <= #joined.items then
						local rowNum = math.ceil(i / joined.numColumns)
						local entry = joined.items[i]
						local keySlot = i % product
						local entry2 = current[i]
						local element, keyPrefix

						if
							entry2
							and entry2.entry == entry
							and entry2.renderItem == joined.renderItem
							and entry2.rowNum == rowNum
							and entry2.keySlot == keySlot
						then
							element = entry2.element
							keyPrefix = entry2.keyPrefix
						else
							element, keyPrefix = joined.renderItem(entry, i, UDim2.fromScale(1, 1), rowNum)
						end
						current2[i] = {
							entry = entry,
							renderItem = joined.renderItem,
							rowNum = rowNum,
							keySlot = keySlot,
							element = element,
							keyPrefix = keyPrefix,
						}
						local text = `{keyPrefix}{keySlot}`
						result[text] = element
					end
				end
				ref3.current = current2
			else
				for i = start, limit do
					if i <= #joined.items then
						local rounded2 = math.ceil(i / joined.numColumns)
						local item = joined.items[i]
						local item2, v4 = joined.renderItem(item, i, UDim2.fromScale(1, 1), rounded2)
						local text = `{v4}{i % (state3 * joined.numColumns)}`
						result[text] = item2
					end
				end
			end
			return result
		end,
		{
			joined.columnGap,
			joined.numColumns,
			joined.itemSizeBinding,
			state,
			state2,
			joined.items,
			joined.renderItem,
			joined.verticalPadding,
			state3,
			min,
			joined.sideMargin,
			start,
			limit,
			joined.disableRelativeGap,
		}
	)

	return React.createElement("Frame", {
		ref = ref,
		Size = mapped:map(function(yOffset)
			return UDim2.new(1, 0, 0, yOffset)
		end),
		BackgroundTransparency = 1,
		LayoutOrder = joined.LayoutOrder,
		Position = joined.Position,
	}, children)
end

return React.memo(GridOfCollectionItems)