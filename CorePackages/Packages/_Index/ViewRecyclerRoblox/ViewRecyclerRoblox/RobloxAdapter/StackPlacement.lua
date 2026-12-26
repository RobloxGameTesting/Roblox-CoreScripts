local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerRoblox").Flags).FFlagViewRecyclerReact084

local FFlagViewRecyclerReact085 = require(script:FindFirstAncestor("ViewRecyclerRoblox").Flags).FFlagViewRecyclerReact085
local ViewRecyclerRoblox = script:FindFirstAncestor("ViewRecyclerRoblox")
local ViewRecycler = require(ViewRecyclerRoblox.Parent.ViewRecycler)

local CanvasItemPlacer = require(ViewRecyclerRoblox.RobloxAdapter.CanvasItemPlacer)
local HostPresentationPhase = require(ViewRecyclerRoblox.RobloxAdapter.HostPresentationPhase)
local transparentFrame = require(ViewRecyclerRoblox.RobloxAdapter.transparentFrame)

local Axis = ViewRecycler.Axis

local StackPlacement = {}

function StackPlacement.isPlacedFromLayoutOffsets(state): boolean
	return state.index ~= nil and state.canvasPlacement.mainAxisOffset == nil
end

local udim = UDim2.new()

local function createStackFrame(p: string, flag: boolean, offset: number, parent)
	local stackFrame = transparentFrame(p)
	stackFrame.Size = if flag then UDim2.fromScale(1, 0) else UDim2.fromScale(0, 1)

	stackFrame.AutomaticSize = if flag then Enum.AutomaticSize.Y else Enum.AutomaticSize.X
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = if flag then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
	uiListLayout.Padding = UDim.new(0, offset)
	uiListLayout.Parent = stackFrame
	stackFrame.Parent = parent
	return stackFrame
end

function StackPlacement.new(parent, p, offset: number, flag: boolean)
	local flag2 = p == Axis.Y
	local ViewRecyclerStack = transparentFrame("ViewRecyclerStack")
	ViewRecyclerStack.Size = UDim2.fromScale(1, 1)
	local stackFrame = createStackFrame("Leading", flag2, offset, ViewRecyclerStack)
	stackFrame.AnchorPoint = if flag2 then Vector2.yAxis else Vector2.xAxis
	local stackFrame2 = createStackFrame("Trailing", flag2, offset, ViewRecyclerStack)
	ViewRecyclerStack.Parent = parent
	local uiListLayout = stackFrame:FindFirstChildOfClass("UIListLayout")
	local stackFrameUiListLayout = stackFrame2:FindFirstChildOfClass("UIListLayout")

	local currentMinIndex = 1
	local currentMaxIndex = 0
	local clamped = 1
	local byLayoutOrder = {}
	local indexSet = {}

	local offsets = {}
	local v = 0
	local valuesByKey = {}

	local object
	if FFlagViewRecyclerReact084 then
		object = setmetatable({}, { __mode = "k" })
	end
	local counts = {}
	local guiObjectsByLayoutOrder = {}
	local guiObjects = {}
	local set = {}
	local flag3 = false
	local flag4 = true
	local lastValue

	local function frameFor(x: number) -- 3 equivalent calls inferred from this helper
		return if x < clamped then stackFrame else stackFrame2
	end

	local function contains(value: number): boolean -- 5 equivalent calls inferred from this helper
		return value >= currentMinIndex and value <= currentMaxIndex
	end

	local function releasePlaceholder(key: number) -- 2 equivalent calls inferred from this helper
		local guiObject = guiObjectsByLayoutOrder[key]
		if guiObject ~= nil then
			guiObjectsByLayoutOrder[key] = nil
			guiObject.Parent = nil
			table.insert(guiObjects, guiObject)
		end
	end

	local function refresh(layoutOrder: number)
		if not contains(layoutOrder) or (counts[layoutOrder] or 0) > 0 then -- inferred equivalent call
			releasePlaceholder(layoutOrder) -- inferred equivalent call
			return
		end
		local guiObject = guiObjectsByLayoutOrder[layoutOrder]
		if guiObject == nil then
			guiObject = table.remove(guiObjects)
			if guiObject == nil then
				guiObject = transparentFrame("Placeholder")
			end
			guiObjectsByLayoutOrder[layoutOrder] = guiObject
		end

		local offset = offsets[layoutOrder] or 0
		local v
		if indexSet[layoutOrder] then
			v = 0
		else
			v = math.round(offset + (byLayoutOrder[layoutOrder] or 0)) - math.round(offset)
		end
		local udim = if flag2 then UDim2.new(1, 0, 0, v) else UDim2.new(0, v, 1, 0)
		if guiObject.Size ~= udim then
			guiObject.Size = udim
		end
		if guiObject.LayoutOrder ~= layoutOrder then
			guiObject.LayoutOrder = layoutOrder
		end
		local parent = frameFor(layoutOrder) -- inferred equivalent call
		if guiObject.Parent ~= parent then
			guiObject.Parent = parent
		end
	end

	local function setOffset(stackFrame, offset: number) -- 2 equivalent calls inferred from this helper
		local rounded = math.round(offset + v)
		local udim = if flag2 then UDim2.fromOffset(0, rounded) else UDim2.fromOffset(rounded, 0)
		if stackFrame.Position ~= udim then
			stackFrame.Position = udim
		end
	end

	local function positionFrames() -- 2 equivalent calls inferred from this helper
		local offset2 = offsets[clamped] or 0
		setOffset(stackFrame, offset2 - offset) -- inferred equivalent call
		setOffset(stackFrame2, offset2) -- inferred equivalent call
	end

	local function setOccupying(layoutOrder: number?, index: number?) -- 2 equivalent calls inferred from this helper
		if index == layoutOrder then
			return
		end
		if index ~= nil then
			counts[index] -= 1
			if counts[index] == 0 then
				counts[index] = nil
			end
			set[index] = true
		end
		if layoutOrder ~= nil then
			counts[layoutOrder] = (counts[layoutOrder] or 0) + 1
			set[layoutOrder] = true
		end
	end

	return {
		matches = function(p2, p3, p4, p5): boolean
			return ViewRecyclerStack.Parent == p2 and p3 == p and p4 == offset and p5 == flag
		end,
		setWindow = function(data, window)
			local minIndex, maxIndex = math.huge, -math.huge
			local v2 = 0
			local lengths = {}
			table.clear(indexSet)
			local mountedRange = data.mountedRange
			for _, mountedView in data.mountedViews do
				local state = mountedView.state
				local index = state.index

				if index == nil then
					continue
				end
				if
					not (
						StackPlacement.isPlacedFromLayoutOffsets(state)
						or index >= mountedRange.firstIndex and index <= mountedRange.lastIndex
					)
				then
					continue
				end

				lengths[index] = state.itemLayout.length
				if FFlagViewRecyclerReact085 and state.arriving then
					indexSet[index] = true
				end
				if index < minIndex then
					minIndex = index
					v2 = state.itemLayout.startOffset + state.contentStartOffset
				end
				maxIndex = math.max(maxIndex, index)
			end

			if minIndex > maxIndex then
				minIndex = 1
				maxIndex = 0
				v2 = 0
			end
			local scrollAnchor = data.scrollAnchor
			local value
			if scrollAnchor == nil then
				value = minIndex
			elseif scrollAnchor.alignment == ViewRecycler.ScrollAlignment.End then
				value = scrollAnchor.index + 1
			else
				value = scrollAnchor.index
			end
			currentMinIndex = minIndex
			currentMaxIndex = maxIndex
			byLayoutOrder = lengths
			clamped = math.clamp(value, minIndex, math.max(minIndex, maxIndex + 1))
			table.clear(offsets)
			local offset2 = v2
			for i = minIndex, maxIndex + 1 do
				offsets[i] = offset2
				offset2 += (lengths[i] or 0) + offset
			end
			v = window
			flag3 = true
			flag4 = true
			positionFrames() -- inferred equivalent call
		end,
		setOriginOffset = function(originOffset)
			if originOffset ~= v then
				v = originOffset
				positionFrames() -- inferred equivalent call
			end
		end,
		place = function(guiObject, p2, data, p3)
			local layoutOrder = data.index
			local value = valuesByKey[guiObject]
			if value == nil then
				value = {
					index = layoutOrder,
					geometry = {},
					inWindow = false,
					visible = false,
					restoreLayoutOrder = guiObject.LayoutOrder,
				}
				valuesByKey[guiObject] = value

				if FFlagViewRecyclerReact084 then
					object[guiObject] = nil
				end
			end

			local visible = p3 == HostPresentationPhase.Presented and contains(layoutOrder) -- inferred equivalent call
			local geometry = CanvasItemPlacer.getGeometry(
				data.itemLayout,
				data.canvasPlacement,
				p,
				flag,
				0,
				value.geometry
			)
			geometry.position = udim
			CanvasItemPlacer.place(guiObject, frameFor(layoutOrder), geometry, p2, visible) -- inferred equivalent call
			setOccupying(if visible then layoutOrder else nil, if value.visible then value.index else nil) -- inferred equivalent call
			value.index = layoutOrder
			value.inWindow = contains(layoutOrder) -- inferred equivalent call
			value.visible = visible
			if guiObject.LayoutOrder ~= layoutOrder then
				guiObject.LayoutOrder = layoutOrder
			end
			flag4 = true
			return visible
		end,
		remove = function(guiObject)
			local value = valuesByKey[guiObject]
			if value == nil then
				return
			end
			valuesByKey[guiObject] = nil

			if FFlagViewRecyclerReact084 then
				object[guiObject] = true
			end
			setOccupying(nil, if value.visible then value.index else nil) -- inferred equivalent call
			guiObject.LayoutOrder = value.restoreLayoutOrder
			flag4 = true
		end,
		isStacked = function(key): boolean
			return valuesByKey[key] ~= nil
		end,
		isStackFrame = if FFlagViewRecyclerReact084
			then function(p): boolean
				return p == stackFrame or p == stackFrame2
			end
			else nil,

		getStaleHosts = function()
			local staleHosts = {}
			for staleHost, value in valuesByKey do
				if contains(value.index) ~= value.inWindow or staleHost.Parent ~= frameFor(value.index) then -- inferred equivalent call
					table.insert(staleHosts, staleHost)
				end
			end
			return staleHosts
		end,
		takeChanged = function()
			local sum = uiListLayout.AbsoluteContentSize + stackFrameUiListLayout.AbsoluteContentSize
			local v = flag4 or sum ~= lastValue
			flag4 = false
			lastValue = sum
			return v
		end,
		commit = function()
			if flag3 then
				flag3 = false
				for k in guiObjectsByLayoutOrder do
					if not contains(k) then -- inferred equivalent call
						releasePlaceholder(k) -- inferred equivalent call
					end
				end
				for i = currentMinIndex, currentMaxIndex do
					refresh(i)
				end
				table.clear(set)
				return
			end
			for k in set do
				refresh(k)
			end
			table.clear(set)
		end,
		destroy = function()
			for guiObject, value in valuesByKey do
				guiObject.LayoutOrder = value.restoreLayoutOrder
			end

			if FFlagViewRecyclerReact084 then
				for k in object do
					if k.Parent == stackFrame or k.Parent == stackFrame2 then
						k.Parent = parent
					end
				end
				table.clear(object)
			end
			table.clear(valuesByKey)
			table.clear(counts)
			table.clear(guiObjectsByLayoutOrder)
			table.clear(guiObjects)
			table.clear(indexSet)
			table.clear(set)
			ViewRecyclerStack:Destroy()
		end,
	}
end

return StackPlacement