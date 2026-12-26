-- 93 of 95 functions are the same as in VirtualizedList 1.6.3 (jsdotlua/virtualized-list-lua, MIT) and take their names from there; others: render and 1 more

local srcWorkspace = script.Parent.Parent
local Packages = srcWorkspace.Parent

local LuauPolyfill = require(Packages.LuauPolyfill)
local SafeFlags = require(Packages.SafeFlags)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Map = LuauPolyfill.Map
local Object = LuauPolyfill.Object
local Set = LuauPolyfill.Set
local console = LuauPolyfill.console

local FFlagVirtualizedListStableCells = SafeFlags.createGetFFlag("VirtualizedListStableCells")()

local function isIndexTruthy(initialScrollIndex: number?): boolean -- 5 equivalent calls inferred from this helper
	return initialScrollIndex ~= nil and initialScrollIndex ~= 1
end

local Batchinator = require(srcWorkspace.Interaction.Batchinator)

local FillRateHelper = require(script.Parent.FillRateHelper)

local ReactNative = {
	findNodeHandle = function(_)
		warn("ReactNative.findNodeHandle is not implemented")
	end,
}

local ScrollView = require(srcWorkspace.Components.ScrollView.ScrollView)
local StyleSheet = require(srcWorkspace.StyleSheet.StyleSheet)

local View = require(srcWorkspace.Components.View.View)

local ViewabilityHelper = require(script.Parent.ViewabilityHelper)

local function flattenStyle(...)
	return {}
end
local infoLog = require(srcWorkspace.Utilities.infoLog)
local invariant = require(srcWorkspace.jsUtils.invariant)

local VirtualizeUtilsModule = require(script.Parent.VirtualizeUtils)
local defaultKeyExtractor = VirtualizeUtilsModule.keyExtractor
local computeWindowedRenderLimits = VirtualizeUtilsModule.computeWindowedRenderLimits

local React = require(Packages.React)

local ScrollView2 = require(srcWorkspace.Components.ScrollView.ScrollView)

local VirtualizedListContextModule = require(script.Parent.VirtualizedListContext)
local VirtualizedListCellContextProvider = VirtualizedListContextModule.VirtualizedListCellContextProvider
local VirtualizedListContext = VirtualizedListContextModule.VirtualizedListContext
local VirtualizedListContextProvider = VirtualizedListContextModule.VirtualizedListContextProvider

local describeNestedLists, styles, CellRenderer

local function RefreshControl(props)
	return React.createElement("Frame", { Name = "RCTRefreshControl" }, props.children)
end

local _usedIndexForKey = false
local _keylessItemComponentName = ""

local function horizontalOrDefault(horizontal: boolean?): boolean? -- 9 equivalent calls inferred from this helper
	return horizontal ~= nil and horizontal
end

local function initialNumToRenderOrDefault(initialNumToRender: number?): number? -- 2 equivalent calls inferred from this helper
	return if initialNumToRender == nil then 10 else initialNumToRender
end

local function maxToRenderPerBatchOrDefault(maxToRenderPerBatch: number?): number? -- 3 equivalent calls inferred from this helper
	return if maxToRenderPerBatch == nil then 10 else maxToRenderPerBatch
end

local function onEndReachedThresholdOrDefault(onEndReachedThreshold: number?): number? -- 2 equivalent calls inferred from this helper
	return if onEndReachedThreshold == nil then 2 else onEndReachedThreshold
end

local function scrollEventThrottleOrDefault(scrollEventThrottle: number?): number? -- 1 equivalent call inferred from this helper
	return if scrollEventThrottle == nil then 50 else scrollEventThrottle
end

local function windowSizeOrDefault(windowSize: number?): number? -- 3 equivalent calls inferred from this helper
	return if windowSize == nil then 21 else windowSize
end

local function compareItemDataOrDefault(compareItemData) -- 1 equivalent call inferred from this helper
	if compareItemData == nil then
		return function(a, b): boolean
			return a == b
		end
	end
	return compareItemData
end

local VirtualizedList = React.PureComponent:extend("VirtualizedList")
VirtualizedList.contextType = VirtualizedListContext

function VirtualizedList:init(props)
	self.props = props
	self._viewabilityTuples = {}
	self._averageCellLength = 0

	self._cellKeysToChildListKeys = Map.new()
	self._cellRefs = {}
	self._cellLayoutHandlers = {}
	self._cellRefHandlers = {}
	self._frames = {}
	self._footerLength = 0
	self._hasDoneInitialScroll = false
	self._hasInteracted = false
	self._hasMore = false
	self._hasWarned = {}
	self._headerLength = 0
	self._hiPriInProgress = false
	self._highestMeasuredFrameIndex = 1
	self._indicesToKeys = Map.new()
	self._nestedChildLists = Map.new()

	self._offsetFromParentVirtualizedList = 0
	self._prevParentOffset = 0
	self._scrollMetrics = {
		contentLength = 0,
		dOffset = 0,
		dt = 10,
		offset = 0,
		timestamp = 0,
		velocity = 0,
		visibleLength = 0,
	}
	self._scrollRef = nil
	self._sentEndForContentLength = 0
	self._totalCellLength = 0
	self._totalCellsMeasured = 0

	self._canvasPosition = Vector2.new(0, 0)
	self._canvasSize = UDim2.new(0, 0, 0, 0)

	self._invertedCanvasLength = if self.props.getItemLayout then 0 else self.props.invertedCanvasLength or 1000

	function self._getFrameMetrics(index: number)
		local data = self.props.data
		local getItem = self.props.getItem
		local getItemCount = self.props.getItemCount
		local getItemLayout = self.props.getItemLayout
		invariant(
			getItemCount(data) >= index,
			"Tried to get frame for out of range index " .. tostring(index)
		)
		local item = getItem(data, index)
		local frame = if item ~= nil then self._frames[self:_keyExtractor(item, index)] else item
		if (not frame or frame.index ~= index) and getItemLayout then
			frame = getItemLayout(data, index)
		end

		return frame
	end

	invariant(
		windowSizeOrDefault(props.windowSize) > 0, -- inferred equivalent call
		"VirtualizedList: The windowSize prop must be present and set to a value greater than 0."
	)

	self._fillRateHelper = FillRateHelper.new(self._getFrameMetrics)
	function self._updateCellsToRender()
		local data = self.props.data
		local getItemCount = self.props.getItemCount
		local onEndReachedThreshold2 = self.props.onEndReachedThreshold
		local onEndReachedThreshold = onEndReachedThresholdOrDefault(onEndReachedThreshold2) -- inferred equivalent call

		local isVirtualizationDisabled = self:_isVirtualizationDisabled()
		self:_updateViewableItems(data)
		if not Boolean.toJSBoolean(data) then
			return
		end
		self:setState(function(state)
			local newState

			local contentLength = self._scrollMetrics.contentLength
			local offset = self._scrollMetrics.offset
			local visibleLength = self._scrollMetrics.visibleLength
			if isVirtualizationDisabled then
				local distanceFromEnd = contentLength - visibleLength - offset
				local renderAhead
				if distanceFromEnd < onEndReachedThreshold * visibleLength then
					renderAhead = maxToRenderPerBatchOrDefault(self.props.maxToRenderPerBatch) -- inferred equivalent call
				else
					renderAhead = 0
				end

				newState = {
					first = 1,
					last = math.min(state.last + renderAhead, getItemCount(data)),
				}
			elseif
				visibleLength > 0
				and contentLength > 0
				and (
					not isIndexTruthy(self.props.initialScrollIndex) -- inferred equivalent call
					or Boolean.toJSBoolean(self._scrollMetrics.offset)
				)
			then
				newState = computeWindowedRenderLimits(
					self.props.data,
					self.props.getItemCount,
					maxToRenderPerBatchOrDefault(self.props.maxToRenderPerBatch), -- inferred equivalent call
					windowSizeOrDefault(self.props.windowSize), -- inferred equivalent call
					state,
					self._getFrameMetricsApprox,
					self._scrollMetrics
				)
			end

			if newState ~= nil and self._nestedChildLists.size > 0 then
				local newFirst = newState.first
				local newLast = newState.last

				local ii = newFirst
				while ii <= newLast do
					local cellKeyForIndex = self._indicesToKeys:get(ii)
					local childListKeys
					if Boolean.toJSBoolean(cellKeyForIndex) then
						childListKeys = self._cellKeysToChildListKeys:get(cellKeyForIndex)
					else
						childListKeys = cellKeyForIndex
					end

					if not Boolean.toJSBoolean(childListKeys) then
						continue
					end
					local someChildHasMore = false

					for _, childKey in ipairs(childListKeys) do
						local childList = self._nestedChildLists:get(childKey)
						if childList and childList.ref and childList.ref:hasMore() then
							someChildHasMore = true
							break
						end
					end
					if someChildHasMore then
						newState.last = ii
						break
					end
					ii += 1
				end
			end
			if newState ~= nil and newState.first == state.first and newState.last == state.last then
				newState = nil
			end
			return newState
		end)
	end
	self._updateCellsToRenderBatcher = Batchinator.new(
		self._updateCellsToRender,
		if self.props.updateCellsBatchingPeriod == nil then 50 else self.props.updateCellsBatchingPeriod
	)

	if self.props.viewabilityConfigCallbackPairs then
		self._viewabilityTuples = Array.map(self.props.viewabilityConfigCallbackPairs, function(pair)
			return {
				viewabilityHelper = ViewabilityHelper.new(pair.viewabilityConfig),
				onViewableItemsChanged = pair.onViewableItemsChanged,
			}
		end)
	else
		local onViewableItemsChanged = self.props.onViewableItemsChanged
		local viewabilityConfig = self.props.viewabilityConfig
		if onViewableItemsChanged then
			table.insert(self._viewabilityTuples, {
				viewabilityHelper = ViewabilityHelper.new(viewabilityConfig),
				onViewableItemsChanged = onViewableItemsChanged,
			})
		end
	end

	local initialState = {
		first = if isIndexTruthy(self.props.initialScrollIndex) then self.props.initialScrollIndex else 1, -- inferred equivalent call
		last = math.min(
			self.props.getItemCount(self.props.data) + 1,
			(if isIndexTruthy(self.props.initialScrollIndex) then self.props.initialScrollIndex else 1) -- inferred equivalent call
				+ initialNumToRenderOrDefault(self.props.initialNumToRender) -- inferred equivalent call
		) - 1,

		firstItemTracked = if self.props.data and self.props.getItemCount(self.props.data) > 0
			then self.props.getItem(self.props.data, 1)
			else Object.None,
		scrollPositionDelta = 0,
	}

	if self:_isNestedWithSameOrientation() then
		local storedState = self.context.getNestedChildState(self:_getListKey())
		if Boolean.toJSBoolean(storedState) then
			initialState = storedState
			self.state = storedState
			self._frames = storedState.frames
		end
	end

	self.state = initialState

	function self._getScrollMetrics()
		return self._scrollMetrics
	end

	function self._getOutermostParentListRef()
		if self:_isNestedWithSameOrientation() then
			return self.context.getOutermostParentListRef()
		end
		return self
	end

	function self._getNestedChildState(key: string)
		local existingChildData = self._nestedChildLists:get(key)
		return existingChildData and existingChildData.state
	end

	function self._registerAsNestedChild(childList)
		local childListsInCell = self._cellKeysToChildListKeys:get(childList.cellKey) or Set.new()
		childListsInCell:add(childList.key)
		self._cellKeysToChildListKeys:set(childList.cellKey, childListsInCell)
		local existingChildData = self._nestedChildLists:get(childList.key)
		if existingChildData and existingChildData.ref ~= nil then
			console.error(
				"A VirtualizedList contains a cell which itself contains "
					.. "more than one VirtualizedList of the same orientation as the parent "
					.. "list. You must pass a unique listKey prop to each sibling list.\n\n"
					.. describeNestedLists(Object.assign({}, childList, {
						horizontal = Boolean.toJSBoolean(childList.ref.props.horizontal),
					}))
			)
		end
		self._nestedChildLists:set(childList.key, { ref = childList.ref, state = nil })
		if self._hasInteracted then
			childList.ref:recordInteraction()
		end
		return nil
	end

	function self._unregisterAsNestedChild(childList)
		self._nestedChildLists:set(childList.key, { ref = nil, state = childList.state })
	end

	function self._onUpdateSeparators(p, newProps)
		Array.forEach(p, function(key)
			local ref = key ~= nil and self._cellRefs[tostring(key)]
			if Boolean.toJSBoolean(ref) then
				return ref:updateSeparatorProps(newProps)
			end
		end)
	end

	function self._getSpacerKey(flag: boolean): string
		return flag and "height" or "width"
	end

	function self._captureScrollRef(scrollRef)
		self._scrollRef = scrollRef
	end

	function self._defaultRenderScrollComponent(props)
		local onRefresh = props.onRefresh
		if self:_isNestedWithSameOrientation() then
			return React.createElement(View, props)
		elseif onRefresh then
			invariant(
				typeof(props.refreshing) == "boolean",
				"`refreshing` prop must be set as a boolean in order to use `onRefresh`, but got `"
					.. (props.refreshing == nil and "undefined" or tostring(props.refreshing) .. "`")
			)

			return React.createElement(
				ScrollView,
				Object.assign(table.clone(props), {
					refreshControl = if props.refreshControl == nil
						then React.createElement(RefreshControl, {
							refreshing = props.refreshing,
							onRefresh = onRefresh,
							progressViewOffset = props.progressViewOffset,
						})
						else props.refreshControl,
				})
			)
		end

		return React.createElement(ScrollView, props)
	end

	function self._onCellUnmount(cellKey: string)
		local curr = self._frames[cellKey]
		if curr ~= nil then
			self._frames[cellKey] = Object.assign({}, curr, { inLayout = false })
		end
		if FFlagVirtualizedListStableCells then
			self._cellLayoutHandlers[cellKey] = nil
			self._cellRefHandlers[cellKey] = nil
		end
	end

	function self._onLayout(rbx)
		if self:_isNestedWithSameOrientation() then
			self:measureLayoutRelativeToContainingList()
		else
			self._scrollMetrics.visibleLength = self:_selectLength({
				width = rbx.AbsoluteSize.X,
				height = rbx.AbsoluteSize.Y,
			})
		end
		if self.props.onLayout then
			self.props.onLayout(rbx)
		end
		self:_scheduleCellsToRenderUpdate()
		self:_maybeCallOnEndReached()
	end

	function self._onLayoutEmpty(rbx)
		if self.props.onLayout then
			self.props.onLayout(rbx)
		end
	end

	function self._onLayoutFooter(rbx)
		self:_triggerRemeasureForChildListsInCell(self:_getFooterCellKey())
		self._footerLength = self:_selectLength({
			height = rbx.AbsoluteSize.Y,
			width = rbx.AbsoluteSize.X,
		})
	end

	function self._onLayoutHeader(rbx)
		self._headerLength = self:_selectLength({
			height = rbx.AbsoluteSize.Y,
			width = rbx.AbsoluteSize.X,
		})
	end

	function self._onContentSizeChange(width: number, height: number)
		if
			width > 0
			and height > 0
			and self.props.initialScrollIndex ~= nil
			and self.props.initialScrollIndex > 1
			and not self._hasDoneInitialScroll
		then
			if self.props.contentOffset == nil then
				self:scrollToIndex({ animated = false, index = self.props.initialScrollIndex })
			end
			self._hasDoneInitialScroll = true
		elseif self.props.inverted and width > 0 and height > 0 and not self._hasDoneInitialScroll then
			self._hasDoneInitialScroll = true
			task.defer(function()
				while self:getScrollRef() == nil do
					task.wait()
				end
				if self.props.contentOffset == nil then
					local scrollInstance = self:getScrollRef()._nativeRef.current
					if self.props.horizontal then
						scrollInstance.CanvasPosition = Vector2.new(
							scrollInstance.AbsoluteCanvasSize.X,
							scrollInstance.CanvasPosition.Y
						)
					else
						scrollInstance.CanvasPosition = Vector2.new(
							scrollInstance.CanvasPosition.X,
							scrollInstance.AbsoluteCanvasSize.Y
						)
					end
				end
			end)
		end

		if self.props.onContentSizeChange then
			self.props.onContentSizeChange(width, height)
		end
		self._scrollMetrics.contentLength = self:_selectLength({ height = height, width = width })
		self:_scheduleCellsToRenderUpdate()
		self:_maybeCallOnEndReached()
	end

	function self._convertParentScrollMetrics(metrics)
		local offset = metrics.offset - self._offsetFromParentVirtualizedList

		local visibleLength = metrics.visibleLength
		local dOffset = offset - self._scrollMetrics.offset
		local contentLength = self._scrollMetrics.contentLength

		return { visibleLength = visibleLength, contentLength = contentLength, offset = offset, dOffset = dOffset }
	end

	function self._onScroll(rbx)
		self._nestedChildLists:forEach(function(childList)
			if childList.ref then
				childList.ref._onScroll(rbx)
			end
		end)
		if self.props.onScroll then
			self.props.onScroll(rbx)
		end
		local timestamp = os.clock()
		local content = rbx:GetChildren()[1]
		local visibleLength = self:_selectLength({ height = rbx.AbsoluteSize.Y, width = rbx.AbsoluteSize.X })
		local contentLength = self:_selectLength({
			height = content.AbsoluteSize.Y,
			width = content.AbsoluteSize.X,
		})
		local offset
		if self.props.inverted then
			offset = self:_selectOffset({
				x = rbx.AbsoluteCanvasSize.X - rbx.CanvasPosition.X - visibleLength,
				y = rbx.AbsoluteCanvasSize.Y - rbx.CanvasPosition.Y - visibleLength,
			})
		else
			offset = self:_selectOffset({ x = rbx.CanvasPosition.X, y = rbx.CanvasPosition.Y })
		end
		local dOffset = offset - self._scrollMetrics.offset
		if self:_isNestedWithSameOrientation() then
			if self._scrollMetrics.contentLength == 0 then
				return
			end

			local ref = self._convertParentScrollMetrics({
				visibleLength,
				offset,
			})

			visibleLength = ref.visibleLength
			contentLength = ref.contentLength
			offset = ref.offset
			dOffset = ref.dOffset
		end

		local dt
		if Boolean.toJSBoolean(self._scrollMetrics.timestamp) then
			dt = math.max(1, (timestamp - self._scrollMetrics.timestamp) * 1000)
		else
			dt = 1
		end

		local velocity = dOffset / dt

		if
			dt > 500
			and self._scrollMetrics.dt > 500
			and contentLength > 5 * visibleLength
			and not self._hasWarned.perf
		then
			infoLog(
				"VirtualizedList: You have a large list that is slow to update - make sure your renderItem function renders components that follow React performance best practices like PureComponent, shouldComponentUpdate, etc.",
				{ dt = dt, prevDt = self._scrollMetrics.dt, contentLength = contentLength }
			)
			self._hasWarned.perf = true
		end
		self._scrollMetrics = {
			contentLength = contentLength,
			dt = dt,
			dOffset = dOffset,
			offset = offset,
			timestamp = timestamp,
			velocity = velocity,
			visibleLength = visibleLength,
		}

		local scrollPositionDelta = self.state.scrollPositionDelta
		if scrollPositionDelta > 0 then
			self:setState(function(state)
				return {
					scrollPositionDelta = 0,
					first = state.first + scrollPositionDelta,
					last = state.last + scrollPositionDelta,
				}
			end)
		end
		self:_updateViewableItems(self.props.data)
		if not self.props then
			return
		end
		self:_maybeCallOnEndReached()
		if velocity ~= 0 then
			self._fillRateHelper:activate()
		end
		self:_computeBlankness()
		self:_scheduleCellsToRenderUpdate()
	end

	function self._onScrollBeginDrag(rbx)
		self._nestedChildLists:forEach(function(childList)
			if childList.ref then
				childList.ref._onScrollBeginDrag(rbx)
			end
		end)
		Array.forEach(self._viewabilityTuples, function(viewabilityTuple)
			viewabilityTuple.viewabilityHelper:recordInteraction()
		end)
		self._hasInteracted = true
		if self.props.onScrollBeginDrag then
			self.props.onScrollBeginDrag(rbx)
		end
	end

	function self._onScrollEndDrag(rbx)
		self._nestedChildLists:forEach(function(childList)
			if childList.ref then
				childList.ref._onScrollEndDrag(rbx)
			end
		end)

		if Boolean.toJSBoolean(nil) then
			self._scrollMetrics.velocity = self:_selectOffset(nil)
		end
		self:_computeBlankness()
		if self.props.onScrollEndDrag then
			self.props.onScrollEndDrag(rbx)
		end
	end

	function self._onMomentumScrollBegin(rbx)
		self._nestedChildLists:forEach(function(childList)
			if childList.ref then
				childList.ref._onMomentumScrollBegin(rbx)
			end
		end)
		if self.props.onMomentumScrollBegin then
			self.props.onMomentumScrollBegin(rbx)
		end
	end

	function self._onMomentumScrollEnd(rbx)
		self._nestedChildLists:forEach(function(childList)
			if childList.ref then
				childList.ref._onMomentumScrollEnd(rbx)
			end
		end)
		self._scrollMetrics.velocity = 0
		self:_computeBlankness()
		if self.props.onMomentumScrollEnd then
			self.props.onMomentumScrollEnd(rbx)
		end
	end

	function self._createViewToken(index: number, isViewable: boolean)
		local data = self.props.data
		local getItem = self.props.getItem
		local item = getItem(data, index)
		return { index = index, item = item, key = self:_keyExtractor(item, index), isViewable = isViewable }
	end

	function self._getFrameMetricsApprox(index: number)
		local frame = self._getFrameMetrics(index)
		if frame ~= nil and frame.index == index then
			return frame
		end
		local getItemLayout = self.props.getItemLayout

		invariant(
			not getItemLayout,
			"Should not have to estimate frames when a measurement metrics function is provided"
		)
		return { length = self._averageCellLength, offset = self._averageCellLength * (index - 1) }
	end
end

function VirtualizedList:scrollToEnd(params)
	local animated = params == nil or params.animated
	local veryLast = self.props.getItemCount(self.props.data)
	local frame = self._getFrameMetricsApprox(veryLast)
	local offset
	if self.props.inverted then
		offset = 0
	else
		offset = math.max(0, frame.offset + frame.length + self._footerLength - self._scrollMetrics.visibleLength)
	end
	if self._scrollRef == nil then
		return
	end

	if self._scrollRef.scrollTo == nil then
		console.warn(
			"No scrollTo method provided. This may be because you have two nested VirtualizedLists with the same orientation, or because you are using a custom component that does not implement scrollTo."
		)

		return
	end

	self._scrollRef.scrollTo(
		if horizontalOrDefault(self.props.horizontal) then { x = offset, animated = animated } else { -- inferred equivalent call
			y = offset,
			animated = animated,
		}
	)
end

function VirtualizedList:scrollToIndex(params)
	local data = self.props.data
	local horizontal = self.props.horizontal
	local getItemCount = self.props.getItemCount
	local getItemLayout = self.props.getItemLayout
	local onScrollToIndexFailed = self.props.onScrollToIndexFailed

	local animated = params.animated
	local index = params.index
	local viewOffset = params.viewOffset
	local viewPosition = params.viewPosition
	invariant(
		index >= 1,
		("scrollToIndex out of range: requested index %d but minimum is 1"):format(index)
	)
	invariant(
		getItemCount(data) >= 1,
		("scrollToIndex out of range: item length %d but minimum is 1"):format(getItemCount(data))
	)
	invariant(
		getItemCount(data) >= index,
		("scrollToIndex out of range: requested index %d is out of 1 to %d"):format(index, getItemCount(data))
	)
	if not getItemLayout and index > self._highestMeasuredFrameIndex then
		invariant(
			Boolean.toJSBoolean(onScrollToIndexFailed),
			"scrollToIndex should be used in conjunction with getItemLayout or onScrollToIndexFailed, otherwise there is no way to know the location of offscreen indices or handle failures."
		)

		onScrollToIndexFailed({
			averageItemLength = self._averageCellLength,
			highestMeasuredFrameIndex = self._highestMeasuredFrameIndex,
			index = index,
		})
		return
	end

	local scrollViewRef = if self:getScrollRef() then self:getScrollRef()._nativeRef.current else nil
	if scrollViewRef == nil then
		return
	end
	local canvasSize = scrollViewRef.AbsoluteCanvasSize
	local windowSize_ = scrollViewRef.AbsoluteSize

	local frame = self._getFrameMetricsApprox(index)
	local offset = math.max(
		0,
		if self.props.inverted then (if horizontal then canvasSize.X else canvasSize.Y) - (if horizontal then windowSize_.X else windowSize_.Y) - frame.offset - (Boolean.toJSBoolean(viewPosition) and viewPosition or 0) * (self._scrollMetrics.visibleLength - frame.length) else frame.offset - (Boolean.toJSBoolean(viewPosition) and viewPosition or 0) * (self._scrollMetrics.visibleLength - frame.length)
	) - (Boolean.toJSBoolean(viewOffset) and viewOffset or 0)

	if self._scrollRef == nil then
		return
	end

	if self._scrollRef.scrollTo == nil then
		console.warn(
			"No scrollTo method provided. This may be because you have two nested VirtualizedLists with the same orientation, or because you are using a custom component that does not implement scrollTo."
		)

		return
	end

	self._scrollRef.scrollTo(
		if horizontal then { x = offset, animated = animated } else { y = offset, animated = animated }
	)
end

function VirtualizedList:scrollToItem(params)
	local item = params.item
	local data = self.props.data
	local getItem = self.props.getItem
	local getItemCount = self.props.getItemCount
	local itemCount = getItemCount(data)
	local index = 1

	while index <= itemCount do
		if getItem(data, index) == item then
			self:scrollToIndex(Object.assign({}, params, { index = index }))
			return
		end
		index += 1
	end
end

function VirtualizedList:scrollToOffset(params)
	local scrollViewRef = if self:getScrollRef() then self:getScrollRef()._nativeRef.current else nil
	if scrollViewRef == nil then
		return
	end

	local animated, offset = params.animated, params.offset
	if self._scrollRef == nil then
		return
	end

	if self.props.inverted then
		local canvasSize = scrollViewRef.AbsoluteCanvasSize
		local windowSize = scrollViewRef.AbsoluteSize
		local difference = (if self.props.horizontal then canvasSize.X else canvasSize.Y) - offset

		offset = difference - (if self.props.horizontal then windowSize.X else windowSize.Y)
	end

	if self._scrollRef.scrollTo == nil then
		console.warn(
			"No scrollTo method provided. This may be because you have two nested VirtualizedLists with the same orientation, or because you are using a custom component that does not implement scrollTo."
		)

		return
	end

	self._scrollRef.scrollTo(
		if horizontalOrDefault(self.props.horizontal) then { x = offset, animated = animated } else { -- inferred equivalent call
			y = offset,
			animated = animated,
		}
	)
end

function VirtualizedList:recordInteraction()
	self._nestedChildLists:forEach(function(childList)
		if childList.ref then
			childList.ref:recordInteraction()
		end
	end)
	Array.forEach(self._viewabilityTuples, function(viewabilityTuple)
		viewabilityTuple.viewabilityHelper:recordInteraction()
	end)
	self:_updateViewableItems(self.props.data)
end

function VirtualizedList:flashScrollIndicators()
	if self._scrollRef == nil then
		return
	end

	self._scrollRef:flashScrollIndicators()
end

function VirtualizedList:getScrollResponder()
	if self._scrollRef and self._scrollRef.getScrollResponder then
		return self._scrollRef:getScrollResponder()
	end

	return nil
end

function VirtualizedList:getScrollableNode()
	if self._scrollRef and self._scrollRef.getScrollableNode then
		return self._scrollRef:getScrollableNode()
	end
	return ReactNative.findNodeHandle(self._scrollRef)
end

function VirtualizedList:getScrollRef()
	if self._scrollRef and self._scrollRef.getScrollRef then
		return self._scrollRef:getScrollRef()
	end
	return self._scrollRef
end

function VirtualizedList:setNativeProps(props)
	if self._scrollRef then
		self._scrollRef:setNativeProps(props)
	end
end

function VirtualizedList:_getCellKey()
	return if self.context and self.context.cellKey then self.context.cellKey else "rootList"
end

function VirtualizedList:_getListKey()
	return if Boolean.toJSBoolean(self.props.listKey) then self.props.listKey else self:_getCellKey()
end

function VirtualizedList:_getDebugInfo()
	return {
		listKey = self:_getListKey(),
		cellKey = self:_getCellKey(),
		horizontal = horizontalOrDefault(self.props.horizontal), -- inferred equivalent call
		parent = if self.context then self.context.debugInfo else nil,
	}
end

function VirtualizedList:hasMore()
	return self._hasMore
end

function VirtualizedList:componentDidMount()
	if self:_isNestedWithSameOrientation() then
		self.context.registerAsNestedChild({
			cellKey = self:_getCellKey(),
			key = self:_getListKey(),
			ref = self,
			parentDebugInfo = self.context.debugInfo,
		})
	end
end

function VirtualizedList:componentWillUnmount()
	if self:_isNestedWithSameOrientation() then
		self.context.unregisterAsNestedChild({
			key = self:_getListKey(),
			state = { first = self.state.first, last = self.state.last, frames = self._frames },
		})
	end
	self:_updateViewableItems(nil)
	self._updateCellsToRenderBatcher:dispose({ abort = true })
	Array.forEach(self._viewabilityTuples, function(viewabilityTuple)
		viewabilityTuple.viewabilityHelper:dispose()
	end)
	self._fillRateHelper:deactivateAndFlush()
end

function VirtualizedList.getDerivedStateFromProps(newProps, prevState)
	local data = newProps.data
	local getItemCount = newProps.getItemCount
	local maintainVisibleContentPosition = newProps.maintainVisibleContentPosition
	local prevFirstItemTracked = prevState.firstItemTracked
	local scrollPositionDelta = prevState.scrollPositionDelta
	local compare = compareItemDataOrDefault(newProps.compareItemData) -- inferred equivalent call
	local newFirstItem = if data and getItemCount(data) > 0 then newProps.getItem(data, 1) else nil
	local function findItem(data, item)
		local val
		for i = 1, #data do
			if compare(data[i], item) then
				val = i
				break
			end
		end
		if val == nil then
			return 1
		end

		return val
	end
	if
		maintainVisibleContentPosition
		and scrollPositionDelta == 0
		and prevFirstItemTracked ~= nil
		and newFirstItem ~= nil
	then
		if compare(prevFirstItemTracked, newFirstItem) then
			scrollPositionDelta = 0
		else
			scrollPositionDelta = findItem(data, prevFirstItemTracked) - 1
		end
	end

	local itemCount = getItemCount(data)
	local maxToRenderPerBatch = maxToRenderPerBatchOrDefault(newProps.maxToRenderPerBatch) -- inferred equivalent call
	local first = math.max(1, math.min(prevState.first, itemCount - maxToRenderPerBatch))

	if itemCount > 0 and itemCount < first + scrollPositionDelta then
		scrollPositionDelta = 0
		console.warn(
			"WARNING: maintainVisibleContentPosition failed because scrollPositionDelta was out of bounds. This could indicate that items in `data` are getting removed, items are getting added to the middle of `data`, or a different `data` array is getting passed in. Consider changing the `key` prop of the List if the `data` prop is significantly altered."
		)
	end

	if scrollPositionDelta > 0 then
		for i = 1, math.min(scrollPositionDelta, itemCount) do
			newProps.getItem(data, i).shouldResizeOnMount = true
		end
	end

	return {
		first = first,
		last = math.max(1, math.min(prevState.last, itemCount)),
		firstItemTracked = newFirstItem or Object.None,
		scrollPositionDelta = scrollPositionDelta,
	}
end

function VirtualizedList:_pushCells(
	cells,
	stickyHeaderIndices,
	stickyIndicesFromProps,
	first: number,
	last: number,
	inversionStyle
)
	local CellRendererComponent = self.props.CellRendererComponent
	local ItemSeparatorComponent = self.props.ItemSeparatorComponent
	local data = self.props.data
	local getItem = self.props.getItem
	local getItemCount = self.props.getItemCount
	local horizontal = self.props.horizontal
	local stickyOffset = if self.props.ListHeaderComponent then 1 else 0
	local end_ = getItemCount(data)
	local prevCellKey
	last = math.min(end_, last)
	local ii = first

	while last >= ii do
		local item = getItem(data, ii)

		local key = self:_keyExtractor(item, ii)
		self._indicesToKeys:set(ii, key)
		if stickyIndicesFromProps:has(ii + stickyOffset) then
			table.insert(stickyHeaderIndices, #cells)
		end

		local ii_ = ii
		table.insert(
			cells,
			React.createElement(CellRenderer, {
				CellRendererComponent = CellRendererComponent,
				ItemSeparatorComponent = if ii < end_ then ItemSeparatorComponent else nil,
				cellKey = key,
				fillRateHelper = self._fillRateHelper,
				horizontal = horizontal,
				index = ii,
				inversionStyle = inversionStyle,
				item = item,
				key = key,
				prevCellKey = prevCellKey,
				onUpdateSeparators = self._onUpdateSeparators,
				onLayout = if FFlagVirtualizedListStableCells
					then self:_getCellLayoutHandler(key, ii_)
					else function(rbx)
						return self:_onCellLayout(rbx, key, ii_)
					end,
				onUnmount = self._onCellUnmount,
				parentProps = self.props,
				ref = if FFlagVirtualizedListStableCells
					then self:_getCellRefHandler(key)
					else function(cellRef)
						self._cellRefs[tostring(key)] = cellRef
					end,
				isSequentiallySelectable = self.props.isSequentiallySelectable,
			})
		)

		prevCellKey = key
		ii += 1
	end
end

function VirtualizedList:_isVirtualizationDisabled()
	return self.props.disableVirtualization ~= nil and self.props.disableVirtualization
end

function VirtualizedList:_isNestedWithSameOrientation(): boolean
	local nestedContext = self.context
	return nestedContext ~= nil
		and Boolean.toJSBoolean(nestedContext.horizontal) == horizontalOrDefault(self.props.horizontal) -- inferred equivalent call
end

function VirtualizedList:_keyExtractor(item, index: number)
	if self.props.keyExtractor ~= nil then
		return self.props.keyExtractor(item, index)
	end

	local key = defaultKeyExtractor(item, index)
	if key == tostring(index) then
		_usedIndexForKey = true
		if item.type ~= nil and Boolean.toJSBoolean(item.type.displayName) then
			_keylessItemComponentName = item.type.displayName
		end
	end
	return key
end

function VirtualizedList:render()
	if _G.__DEV__ then
		local flattenedStyle = flattenStyle(self.props.contentContainerStyle)
		if flattenedStyle ~= nil and flattenedStyle.flexWrap == "wrap" then
			console.warn(
				"`flexWrap: `wrap`` is not supported with the `VirtualizedList` components.Consider using `numColumns` with `FlatList` instead."
			)
		end
	end

	local listEmptyComponent = self.props.ListEmptyComponent
	local listFooterComponent = self.props.ListFooterComponent
	local listHeaderComponent = self.props.ListHeaderComponent
	local data = self.props.data
	local horizontal = self.props.horizontal

	local virtualizationDisabled = self:_isVirtualizationDisabled()
	local inverted
	if self.props.inverted then
		inverted = if horizontalOrDefault(self.props.horizontal) -- inferred equivalent call
			then styles.horizontallyInverted
			else styles.verticallyInverted
	end

	local children = {}
	local set = Set.new(self.props.stickyHeaderIndices)
	local stickyHeaderIndices = {}
	if listHeaderComponent then
		if set:has(0) then
			table.insert(stickyHeaderIndices, 0)
		end
		local children2
		if React.isValidElement(listHeaderComponent) then
			children2 = listHeaderComponent
		else
			children2 = React.createElement(listHeaderComponent, nil)
		end
		table.insert(
			children,
			React.createElement(
				VirtualizedListCellContextProvider,
				{ cellKey = self:_getCellKey() .. "-header", key = "$header", Name = "$header" },
				React.createElement(
					View,
					{
						Name = "ListHeaderComponent",
						onLayout = self._onLayoutHeader,
						style = StyleSheet.compose(inverted, self.props.ListHeaderComponentStyle),
						LayoutOrder = if self.props.inverted then 999999998 else -999999998,
						AutomaticSize = if horizontal then Enum.AutomaticSize.X else Enum.AutomaticSize.Y,
						Size = if horizontal then UDim2.new(0, 0, 1, 0) else UDim2.new(1, 0, 0, 0),
					},
					children2
				)
			)
		)
	end

	local itemCount = self.props.getItemCount(data)
	if itemCount > 0 then
		_usedIndexForKey = false
		_keylessItemComponentName = ""
		local spacerKey = self._getSpacerKey(not horizontal)

		local last = (
			isIndexTruthy(self.props.initialScrollIndex) and -1 -- inferred equivalent call
			or initialNumToRenderOrDefault(self.props.initialNumToRender) - 1 -- inferred equivalent call
		)
			+ 1

		local first = self.state.first
		local last2 = self.state.last
		local scrollPositionDelta = self.state.scrollPositionDelta
		if scrollPositionDelta > 0 then
			first += scrollPositionDelta
			last2 += scrollPositionDelta
		end
		self:_pushCells(children, stickyHeaderIndices, set, 1, last, inverted)
		local first2 = math.max(last + 1, first)

		if not virtualizationDisabled and first > last + 1 then
			local found = false
			if set.size > 0 then
				local v = if listHeaderComponent then 1 else 0
				local v2 = first2 - 1
				while v2 > last do
					if set:has(v2 + v) then
						local frameMetricsApprox = self._getFrameMetricsApprox(last)
						local frameMetricsApprox2 = self._getFrameMetricsApprox(v2)
						local difference = frameMetricsApprox2.offset
							- frameMetricsApprox.offset
							- (isIndexTruthy(self.props.initialScrollIndex) and 0 or frameMetricsApprox.length) -- inferred equivalent call
						table.insert(
							children,
							React.createElement(View, {
								key = "$sticky_lead",
								Name = "$sticky_lead",
								style = {
									Size = if spacerKey == "height"
										then UDim2.new(1, 0, 0, difference)
										else UDim2.new(0, difference, 1, 0),
								},
							})
						)

						self:_pushCells(children, stickyHeaderIndices, set, v2, v2, inverted)
						local sum = self._getFrameMetricsApprox(first).offset
							- frameMetricsApprox2.offset
							+ frameMetricsApprox2.length
						table.insert(
							children,
							React.createElement(View, {
								key = "$sticky_trail",
								Name = "$sticky_trail",
								style = {
									Size = if spacerKey == "height"
										then UDim2.new(1, 0, 0, sum)
										else UDim2.new(0, sum, 1, 0),
								},
							})
						)

						found = true
						break
					end
					v2 -= 1
				end
			end
			if not found then
				local frameMetricsApprox = self._getFrameMetricsApprox(last)
				local difference = self._getFrameMetricsApprox(first).offset
					- (frameMetricsApprox.offset + frameMetricsApprox.length)
				table.insert(
					children,
					React.createElement(View, {
						key = "$lead_spacer",
						Name = "$lead_spacer",
						style = {
							Size = if spacerKey == "height"
								then UDim2.new(1, 0, 0, difference)
								else UDim2.new(0, difference, 1, 0),
						},
						LayoutOrder = if self.props.inverted then 999999999 else -999999999,
					})
				)
			end
		end

		self:_pushCells(children, stickyHeaderIndices, set, first2, last2, inverted)
		if not self._hasWarned.keys and _usedIndexForKey then
			console.warn(
				"VirtualizedList: missing keys for items, make sure to specify a key or id property on each item or provide a custom keyExtractor.",
				_keylessItemComponentName
			)
			self._hasWarned.keys = true
		end
		if not virtualizationDisabled and last2 < itemCount then
			local frameMetricsApprox = self._getFrameMetricsApprox(last2)

			local v
			if self.props.getItemLayout then
				v = itemCount
			else
				v = math.min(itemCount, self._highestMeasuredFrameIndex)
			end
			local frameMetricsApprox2 = self._getFrameMetricsApprox(v)

			local difference = frameMetricsApprox2.offset
				+ frameMetricsApprox2.length
				- (frameMetricsApprox.offset + frameMetricsApprox.length)
			table.insert(
				children,
				React.createElement(View, {
					key = "$tail_spacer",
					Name = "$tail_spacer",
					style = {
						Size = if spacerKey == "height"
							then UDim2.new(1, 0, 0, difference)
							else UDim2.new(0, difference, 1, 0),
					},
					LayoutOrder = if self.props.inverted then -999999999 else 999999999,
				})
			)
		end
	elseif listEmptyComponent then
		local element = if React.isValidElement(listEmptyComponent)
			then listEmptyComponent
			else React.createElement(listEmptyComponent, nil)

		table.insert(
			children,
			React.cloneElement(element, {
				key = "$empty",
				Name = "$empty",

				onLayout = function(rbx)
					self._onLayoutEmpty(rbx)
					if element.props.onLayout then
						element.props.onLayout(rbx)
					end
				end,
				style = StyleSheet.compose(inverted, element.props.style),
			})
		)
	end

	if listFooterComponent then
		local children2
		if React.isValidElement(listFooterComponent) then
			children2 = listFooterComponent
		else
			children2 = React.createElement(listFooterComponent, nil)
		end
		table.insert(
			children,
			React.createElement(
				VirtualizedListCellContextProvider,
				{ cellKey = self:_getFooterCellKey(), key = "$footer", Name = "$footer" },
				React.createElement(
					View,
					{
						Name = "ListFooterComponent",
						onLayout = self._onLayoutFooter,
						style = StyleSheet.compose(inverted, self.props.ListFooterComponentStyle),
						LayoutOrder = if self.props.inverted then -999999998 else 999999998,
						AutomaticSize = if horizontal then Enum.AutomaticSize.X else Enum.AutomaticSize.Y,
						Size = if horizontal then UDim2.new(0, 0, 1, 0) else UDim2.new(1, 0, 0, 0),
					},
					children2
				)
			)
		)
	end

	if self.props.inverted and not self.props.getItemLayout then
		if self:getScrollRef() ~= nil and self:getScrollRef()._nativeRef.current ~= nil then
			local current = self:getScrollRef()._nativeRef.current
			local canvasPosition = current.CanvasPosition
			local frameMetricsApprox = self._getFrameMetricsApprox(math.min(self._highestMeasuredFrameIndex, itemCount))
			local sum = frameMetricsApprox.offset + frameMetricsApprox.length
			local v
			if self.props.optimizeInvertedCanvasResize then
				v = sum > self._invertedCanvasLength - self._footerLength
			else
				v = sum ~= self._invertedCanvasLength - self._footerLength
			end

			if
				itemCount <= self._highestMeasuredFrameIndex
				and sum ~= self._invertedCanvasLength - self._footerLength
			then
				local difference = sum + self._footerLength - self._invertedCanvasLength
				self._invertedCanvasLength = sum + self._footerLength

				local udim
				if self.props.horizontal then
					udim = UDim2.new(0, self._invertedCanvasLength, 1, 0)
				else
					udim = UDim2.new(1, 0, 0, self._invertedCanvasLength)
				end

				current.CanvasSize = udim

				if self.props.horizontal then
					self._canvasPosition = Vector2.new(canvasPosition.X + difference, canvasPosition.Y)
				else
					self._canvasPosition = Vector2.new(canvasPosition.X, canvasPosition.Y + difference)
				end

				self._canvasSize = udim
			elseif v and self.state.scrollPositionDelta == 0 then
				local invertedCanvasLength = self._invertedCanvasLength
				local v2 = self._scrollMetrics.visibleLength * windowSizeOrDefault(self.props.windowSize) * 0.5 -- inferred equivalent call
				local invertedCanvasLength2 = frameMetricsApprox.offset + self._scrollMetrics.visibleLength + v2
				local difference = invertedCanvasLength2 - invertedCanvasLength
				self._invertedCanvasLength = invertedCanvasLength2

				local udim
				if self.props.horizontal then
					udim = UDim2.new(0, self._invertedCanvasLength, 1, 0)
				else
					udim = UDim2.new(1, 0, 0, self._invertedCanvasLength)
				end

				current.CanvasSize = udim
				if self.props.horizontal then
					current.CanvasPosition = Vector2.new(canvasPosition.X + difference, canvasPosition.Y)
				else
					current.CanvasPosition = Vector2.new(canvasPosition.X, canvasPosition.Y + difference)
				end
				self._canvasPosition = current.CanvasPosition
				self._canvasSize = udim
			end
		else
			if self.props.horizontal then
				self._canvasPosition = Vector2.new(self._invertedCanvasLength, 0)
			else
				self._canvasPosition = Vector2.new(0, self._invertedCanvasLength)
			end

			if self.props.horizontal then
				self._canvasSize = UDim2.new(0, self._invertedCanvasLength, 1, 0)
			else
				self._canvasSize = UDim2.new(1, 0, 0, self._invertedCanvasLength)
			end
		end
	elseif self.props.inverted and self.props.getItemLayout then
		local frameMetricsApprox = self._getFrameMetricsApprox(itemCount)
		if self:getScrollRef() ~= nil and self:getScrollRef()._nativeRef.current ~= nil then
			local current = self:getScrollRef()._nativeRef.current
			local canvasPosition = current.CanvasPosition
			local invertedCanvasLength = self._invertedCanvasLength
			self._invertedCanvasLength = frameMetricsApprox.offset + frameMetricsApprox.length

			if invertedCanvasLength ~= self._invertedCanvasLength then
				local x = self._invertedCanvasLength - invertedCanvasLength

				if self.props.horizontal then
					current.CanvasPosition = canvasPosition + Vector2.new(x, 0)
				else
					current.CanvasPosition = canvasPosition + Vector2.new(0, x)
				end
			end
		else
			self._invertedCanvasLength = frameMetricsApprox.offset + frameMetricsApprox.length
		end
	end

	local result = Object.assign(table.clone(self.props), {
		onContentSizeChange = self._onContentSizeChange,
		onLayout = self._onLayout,
		onScroll = self._onScroll,
		onScrollBeginDrag = self._onScrollBeginDrag,
		onScrollEndDrag = self._onScrollEndDrag,
		onMomentumScrollBegin = self._onMomentumScrollBegin,
		onMomentumScrollEnd = self._onMomentumScrollEnd,
		scrollEventThrottle = scrollEventThrottleOrDefault(self.props.scrollEventThrottle), -- inferred equivalent call
		invertStickyHeaders =
			if self.props.invertStickyHeaders ~= nil then self.props.invertStickyHeaders else self.props.inverted,
		stickyHeaderIndices = stickyHeaderIndices,
		style = self.props.style,

		layoutStyle = inverted or nil,
		AutomaticCanvasSize =
			if self.props.inverted and not self.props.getItemLayout then Enum.AutomaticSize.None else nil,

		CanvasSize = if self.props.inverted then self._canvasSize else nil,
		CanvasPosition = if self.props.inverted then self._canvasPosition else nil,
	})

	self._hasMore = self.state.last < self.props.getItemCount(self.props.data)
	local innerRet = React.createElement(
		VirtualizedListContextProvider,
		{
			value = {
				cellKey = nil,
				getScrollMetrics = self._getScrollMetrics,
				horizontal = horizontalOrDefault(self.props.horizontal), -- inferred equivalent call
				getOutermostParentListRef = self._getOutermostParentListRef,
				getNestedChildState = self._getNestedChildState,
				registerAsNestedChild = self._registerAsNestedChild,
				unregisterAsNestedChild = self._unregisterAsNestedChild,
				debugInfo = self:_getDebugInfo(),
			},
		},
		React.cloneElement(
			(if self.props.renderScrollComponent then self.props.renderScrollComponent else self._defaultRenderScrollComponent)(result),
			{ ref = self._captureScrollRef },
			children
		)
	)
	local children2 = innerRet
	if _G.__DEV__ then
		children2 = React.createElement(ScrollView.Context.Consumer, nil, function(scrollContext)
			if
				scrollContext ~= nil
				and (not scrollContext.horizontal) == not horizontalOrDefault(self.props.horizontal) -- inferred equivalent call
				and not self._hasWarned.nesting
				and self.context == nil
			then
				console.error(
					"VirtualizedLists should never be nested inside plain ScrollViews with the same orientation because it can break windowing and other functionality - use another VirtualizedList-backed container instead."
				)

				self._hasWarned.nesting = true
			end
			return innerRet
		end)
	end

	if self.props.debug then
		return React.createElement(
			View,
			{ style = styles.debug, Name = "debug" },
			children2,
			self:_renderDebugOverlay()
		)
	end
	return children2
end

function VirtualizedList:componentDidUpdate(prevProps)
	local data = self.props.data
	local extraData = self.props.extraData
	if data ~= prevProps.data or extraData ~= prevProps.extraData then
		Array.forEach(self._viewabilityTuples, function(viewabilityTuple)
			viewabilityTuple.viewabilityHelper:resetViewableIndices()
		end)
	end

	local hiPriInProgress = self._hiPriInProgress
	self:_scheduleCellsToRenderUpdate()

	if hiPriInProgress then
		self._hiPriInProgress = false
	end
end

function VirtualizedList:_computeBlankness()
	self._fillRateHelper:computeBlankness(self.props, self.state, self._scrollMetrics)
end

function VirtualizedList:_getCellLayoutHandler(cellKey: string, index: number)
	local cached = self._cellLayoutHandlers[cellKey]
	if cached ~= nil and cached.index == index then
		return cached.handler
	end

	local function handler(rbx)
		return self:_onCellLayout(rbx, cellKey, index)
	end
	self._cellLayoutHandlers[cellKey] = { index = index, handler = handler }
	return handler
end

function VirtualizedList:_getCellRefHandler(cellKey: string)
	local handler = self._cellRefHandlers[cellKey]
	if handler == nil then
		handler = function(cellRef)
			self._cellRefs[tostring(cellKey)] = cellRef
		end
		self._cellRefHandlers[cellKey] = handler
	end
	return handler
end

function VirtualizedList:_onCellLayout(rbx, cellKey: string, index: number)
	local maybeScrollViewRef
	if self:getScrollRef() and self:getScrollRef()._nativeRef.current then
		maybeScrollViewRef = self:getScrollRef()._nativeRef.current
	else
		maybeScrollViewRef = rbx:FindFirstAncestorOfClass("ScrollingFrame")
	end
	if maybeScrollViewRef == nil then
		if _G.__DEV__ then
			console.warn("CellLayout failed for index " .. tostring(index) .. ". this may cause layout issues")
		end
		return
	end

	local windowPos = maybeScrollViewRef.AbsolutePosition
	local canvasPosition = maybeScrollViewRef.CanvasPosition
	local canvasSize = maybeScrollViewRef.AbsoluteCanvasSize

	local cellSize = rbx.AbsoluteSize
	local cellPos = rbx.AbsolutePosition

	local xOffset
	if self.props.inverted and self.props.horizontal then
		xOffset = canvasSize.X - canvasPosition.X - cellPos.X - cellSize.X + windowPos.X
	else
		xOffset = cellPos.X - windowPos.X + canvasPosition.X
	end

	local yOffset
	if self.props.inverted and not self.props.horizontal then
		yOffset = canvasSize.Y - canvasPosition.Y - cellPos.Y - cellSize.Y + windowPos.Y
	else
		yOffset = cellPos.Y - windowPos.Y + canvasPosition.Y
	end

	local layout = {
		width = rbx.AbsoluteSize.X,
		height = rbx.AbsoluteSize.Y,
		x = xOffset,
		y = yOffset,
	}

	local next_ = {
		offset = self:_selectOffset(layout),
		length = self:_selectLength(layout),
		index = index,
		inLayout = true,
	}
	local curr = self._frames[cellKey]
	if not curr or math.abs(next_.offset - curr.offset) > 1 or next_.length ~= curr.length or index ~= curr.index then
		local item = self.props.getItem(self.props.data, index)

		if not curr and not self.props.getItemLayout and typeof(item) == "table" and item.shouldResizeOnMount then
			self:recalculateFrames(self:_selectLength(layout), cellKey, index)
		end

		if curr and not self.props.getItemLayout and math.abs(next_.length - curr.length) >= 1 then
			if self.props.UNSTABLE_forceSiblingLayoutUpdate then
				local contentView = rbx:FindFirstAncestorOfClass("Frame")
				local contentViewChildren = if contentView then contentView:GetChildren() else {}
				local itemCount = self.props.getItemCount(self.props.data)
				Array.forEach(contentViewChildren, function(sibling)
					if not sibling:IsA("GuiObject") then
						return
					end

					local siblingIdx = math.abs(sibling.LayoutOrder)
					if siblingIdx <= index or siblingIdx > itemCount then
						return
					end

					local siblingItem = self.props.getItem(self.props.data, siblingIdx)
					if siblingItem == nil then
						return
					end
					local siblingKey = self:_keyExtractor(siblingItem, siblingIdx)

					self:_onCellLayout(sibling, siblingKey, siblingIdx)
				end)
			else
				Array.forEach(Object.keys(self._frames), function(key)
					if self._frames[key].index <= index then
						return
					end
					local cellRef = if self._cellRefs[key] then self._cellRefs[key]:getRef() else nil
					if cellRef and cellRef.current then
						self:_onCellLayout(cellRef.current, key, self._frames[key].index)
					end
				end)
			end
		end

		self._totalCellLength += next_.length - (if Boolean.toJSBoolean(curr) then curr.length else 0)
		self._totalCellsMeasured += Boolean.toJSBoolean(curr) and 0 or 1
		self._averageCellLength = self._totalCellLength / self._totalCellsMeasured
		self._frames[cellKey] = next_
		self._highestMeasuredFrameIndex = math.max(self._highestMeasuredFrameIndex, index)
		self:_scheduleCellsToRenderUpdate()

		if
			self.props.inverted
			and not self.props.getItemLayout
			and self.state.last == self.props.getItemCount(self.props.data)
			and self._highestMeasuredFrameIndex == self.state.last
		then
			self:forceUpdate()
		end
	else
		self._frames[cellKey].inLayout = true
	end

	self:_triggerRemeasureForChildListsInCell(cellKey)

	self:_computeBlankness()
	self:_updateViewableItems(self.props.data)
end

function VirtualizedList:_triggerRemeasureForChildListsInCell(cellKey: string)
	local childListKeys = self._cellKeysToChildListKeys:get(cellKey)
	if childListKeys then
		childListKeys:forEach(function(childKey)
			local childList = self._nestedChildLists:get(childKey)
			if childList and childList.ref then
				childList.ref:measureLayoutRelativeToContainingList()
			end
		end)
	end
end

function VirtualizedList:recalculateFrames(offset: number, ignoreKey: string, index: number)
	Array.forEach(Object.keys(self._frames), function(key)
		if key == ignoreKey and self._frames[key].index >= index then
			return
		end
		self._frames[key].index += 1
		self._frames[key].offset += offset
	end)
	self._highestMeasuredFrameIndex += 1
end

function VirtualizedList:measureLayoutRelativeToContainingList()
	local ok, result = pcall(function()
		if not Boolean.toJSBoolean(self._scrollRef) then
			return nil
		end

		self._scrollRef:measureLayout(
			self.context.getOutermostParentListRef():getScrollRef(),
			function(x, y, width, height)
				self._offsetFromParentVirtualizedList = self:_selectOffset({ x = x, y = y })
				self._scrollMetrics.contentLength = self:_selectLength({ width = width, height = height })
				local scrollMetrics = self._convertParentScrollMetrics(self.context.getScrollMetrics())

				local metricsChanged = self._scrollMetrics.visibleLength ~= scrollMetrics.visibleLength
					or self._scrollMetrics.offset ~= scrollMetrics.offset

				if metricsChanged then
					self._scrollMetrics.visibleLength = scrollMetrics.visibleLength
					self._scrollMetrics.offset = scrollMetrics.offset

					self._cellKeysToChildListKeys:forEach(function(childListKeys)
						if childListKeys then
							childListKeys:forEach(function(childKey)
								local childList = self._nestedChildLists:get(childKey)
								if childList and childList.ref then
									childList.ref:measureLayoutRelativeToContainingList()
								end
							end)
						end
					end)
				end
			end,
			function(_)
				console.warn(
					"VirtualizedList: Encountered an error while measuring a list's offset from its containing VirtualizedList."
				)
			end
		)
		return nil
	end)
	if not ok then
		console.warn("measureLayoutRelativeToContainingList threw an error", result.stack)
	end
end

function VirtualizedList:_getFooterCellKey()
	return self:_getCellKey() .. "-footer"
end

function VirtualizedList:_renderDebugOverlay()
	local normalize = self._scrollMetrics.visibleLength
		/ (if Boolean.toJSBoolean(self._scrollMetrics.contentLength) then self._scrollMetrics.contentLength else 1)
	local framesInLayout = {}
	local itemCount = self.props.getItemCount(self.props.data)
	local ii = 1
	while ii <= itemCount do
		local frame = self._getFrameMetricsApprox(ii)

		if Boolean.toJSBoolean(frame.inLayout) then
			table.insert(framesInLayout, frame)
		end
		ii += 1
	end
	local windowTop = self._getFrameMetricsApprox(self.state.first).offset
	local frameLast = self._getFrameMetricsApprox(self.state.last)
	local windowLen = frameLast.offset + frameLast.length - windowTop
	local visTop = self._scrollMetrics.offset
	local visLen = self._scrollMetrics.visibleLength

	return React.createElement(
		View,
		{ style = { styles.debugOverlayBase, styles.debugOverlay } },
		Array.map(framesInLayout, function(f, ii: number)
			return React.createElement(View, {
				key = "f" .. tostring(ii),
				Name = "f" .. tostring(ii),
				style = {
					styles.debugOverlayBase,
					styles.debugOverlayFrame,
					{ top = f.offset * normalize, height = f.length * normalize },
				},
			})
		end),
		React.createElement(View, {
			Name = "DebugOverlayLast",
			style = {
				styles.debugOverlayBase,
				styles.debugOverlayFrameLast,
				{ top = windowTop * normalize, height = windowLen * normalize },
			},
		}),
		React.createElement(View, {
			Name = "DebugOverlayVis",
			style = {
				styles.debugOverlayBase,
				styles.debugOverlayFrameVis,
				{ top = visTop * normalize, height = visLen * normalize },
			},
		})
	)
end

function VirtualizedList:_selectLength(metrics)
	if not horizontalOrDefault(self.props.horizontal) then -- inferred equivalent call
		return metrics.height
	end
	return metrics.width
end

function VirtualizedList:_selectOffset(metrics)
	if not horizontalOrDefault(self.props.horizontal) then -- inferred equivalent call
		return metrics.y
	end
	return metrics.x
end

function VirtualizedList:_maybeCallOnEndReached()
	local data = self.props.data
	local getItemCount = self.props.getItemCount
	local onEndReached = self.props.onEndReached
	local onEndReachedThreshold = self.props.onEndReachedThreshold

	local contentLength = self._scrollMetrics.contentLength
	local visibleLength = self._scrollMetrics.visibleLength
	local offset = self._scrollMetrics.offset

	local distanceFromEnd = contentLength - visibleLength - offset
	local threshold = if onEndReachedThreshold ~= nil then onEndReachedThreshold * visibleLength else 2
	if
		onEndReached
		and self.state.last == getItemCount(data)
		and distanceFromEnd < threshold
		and self._scrollMetrics.contentLength ~= self._sentEndForContentLength
	then
		self._sentEndForContentLength = self._scrollMetrics.contentLength
		onEndReached({ distanceFromEnd = distanceFromEnd })
	elseif distanceFromEnd > threshold then
		self._sentEndForContentLength = 0
	end
end

function VirtualizedList:_scheduleCellsToRenderUpdate()
	local first = self.state.first
	local last = self.state.last
	local scrollPositionDelta = self.state.scrollPositionDelta
	if scrollPositionDelta > 0 then
		return
	end

	local offset = self._scrollMetrics.offset
	local visibleLength = self._scrollMetrics.visibleLength
	local velocity = self._scrollMetrics.velocity
	local itemCount = self.props.getItemCount(self.props.data)
	local hiPri = false
	local onEndReachedThreshold = onEndReachedThresholdOrDefault(self.props.onEndReachedThreshold) -- inferred equivalent call
	local scrollingThreshold = onEndReachedThreshold * visibleLength / 2

	if first > 1 then
		local distTop = offset - self._getFrameMetricsApprox(first).offset
		hiPri = distTop < 0 or velocity < -2 and distTop < scrollingThreshold
	end

	if last < itemCount then
		local distBottom = self._getFrameMetricsApprox(last).offset - (offset + visibleLength)
		hiPri = hiPri or distBottom < 0 or velocity > 2
	end

	if
		hiPri
		and (Boolean.toJSBoolean(self._averageCellLength) or self.props.getItemLayout)
		and not self._hiPriInProgress
	then
		self._hiPriInProgress = true

		self._updateCellsToRenderBatcher:dispose({ abort = true })
		self._updateCellsToRender()
		return
	end
	self._updateCellsToRenderBatcher:schedule()
end

function VirtualizedList:_updateViewableItems(data)
	local getItemCount = self.props.getItemCount
	Array.forEach(self._viewabilityTuples, function(tuple)
		tuple.viewabilityHelper:onUpdate(
			getItemCount(data),
			self._scrollMetrics.offset,
			self._scrollMetrics.visibleLength,
			self._getFrameMetrics,
			self._createViewToken,
			tuple.onViewableItemsChanged,
			self.state
		)
	end)
end

CellRenderer = React.Component:extend("CellRenderer")

function CellRenderer:init(props)
	self.props = props

	self.state = {
		separatorProps = {
			highlighted = false,
			leadingItem = self.props.item,
		},
	}

	self._separators = {
		highlight = function()
			local cellKey = self.props.cellKey
			local prevCellKey = self.props.prevCellKey
			self.props.onUpdateSeparators({ cellKey, prevCellKey }, { highlighted = true })
		end,
		unhighlight = function()
			local cellKey = self.props.cellKey
			local prevCellKey = self.props.prevCellKey
			self.props.onUpdateSeparators({ cellKey, prevCellKey }, { highlighted = false })
		end,
		updateProps = function(select: string, newProps)
			local cellKey = self.props.cellKey
			local prevCellKey = self.props.prevCellKey
			self.props.onUpdateSeparators({
				if select == "leading" then prevCellKey else cellKey,
			}, newProps)
		end,
	}

	self._nativeRef = React.createRef()
end

function CellRenderer.getDerivedStateFromProps(props, prevState)
	return { separatorProps = Object.assign({}, prevState.separatorProps, { leadingItem = props.item }) }
end

function CellRenderer:updateSeparatorProps(newProps)
	self:setState(function(state)
		return { separatorProps = Object.assign({}, state.separatorProps, newProps) }
	end)
end

local function shallowEqual(a, b): boolean -- 2 equivalent calls inferred from this helper
	for key, value in a do
		if b[key] ~= value then
			return false
		end
	end
	for key in b do
		if a[key] == nil then
			return false
		end
	end
	return true
end

function CellRenderer:shouldComponentUpdate(nextProps, nextState): boolean
	if not FFlagVirtualizedListStableCells then
		return true
	end

	return not shallowEqual(self.props, nextProps) -- inferred equivalent call
		or not shallowEqual(self.state.separatorProps, nextState.separatorProps) -- inferred equivalent call
end

function CellRenderer:componentWillUnmount()
	self.props.onUnmount(self.props.cellKey)
end

function CellRenderer:_renderElement(renderItem, ListItemComponent, item, index)
	if Boolean.toJSBoolean(renderItem) and Boolean.toJSBoolean(ListItemComponent) then
		console.warn(
			"VirtualizedList: Both ListItemComponent and renderItem props are present. ListItemComponent will take precedence over renderItem."
		)
	end

	if Boolean.toJSBoolean(ListItemComponent) then
		return React.createElement(ListItemComponent, { item = item, index = index, separators = self._separators })
	end

	if Boolean.toJSBoolean(renderItem) then
		return renderItem({
			item = item,
			index = index,
			separators = self._separators,
		})
	end

	invariant(false, "VirtualizedList: Either ListItemComponent or renderItem props are required but none were found.")
	return nil
end

function CellRenderer:getRef()
	return self._nativeRef
end

function CellRenderer:render()
	local CellRendererComponent = self.props.CellRendererComponent
	local ItemSeparatorComponent = self.props.ItemSeparatorComponent
	local fillRateHelper = self.props.fillRateHelper
	local horizontal = self.props.horizontal
	local item = self.props.item
	local index = self.props.index
	local inversionStyle = self.props.inversionStyle
	local parentProps = self.props.parentProps

	local renderItem = parentProps.renderItem
	local getItemLayout = parentProps.getItemLayout
	local ListItemComponent = parentProps.ListItemComponent
	local element = self:_renderElement(renderItem, ListItemComponent, item, index)

	local onLayout
	if getItemLayout and not parentProps.debug and not fillRateHelper:enabled() then
		onLayout = nil
	else
		onLayout = self.props.onLayout
	end

	local itemSeparator = ItemSeparatorComponent and React.createElement(
		ItemSeparatorComponent,
		Object.assign(self.state.separatorProps, {
			LayoutOrder = if inversionStyle then -1 else 1,
		})
	)

	local cellStyle
	if Boolean.toJSBoolean(inversionStyle) then
		cellStyle =
			if horizontal then { styles.rowReverse, inversionStyle } else { styles.columnReverse, inversionStyle }
	elseif horizontal then
		cellStyle = { styles.row, inversionStyle }
	else
		cellStyle = inversionStyle
	end
	local result
	if not Boolean.toJSBoolean(CellRendererComponent) then
		result = React.createElement(
			View,
			{
				Name = "CellRendererView",
				style = cellStyle,
				onLayout = onLayout,
				LayoutOrder = if inversionStyle then -index else index,
				AutomaticSize = if horizontal then Enum.AutomaticSize.X else Enum.AutomaticSize.Y,
				nativeRef = self._nativeRef,
				SelectionGroup = if self.props.isSequentiallySelectable then true else nil,
				SelectionBehaviorLeft = if self.props.isSequentiallySelectable
					then (if self.props.horizontal then Enum.SelectionBehavior.Escape else Enum.SelectionBehavior.Stop)
					else nil,

				SelectionBehaviorRight = if self.props.isSequentiallySelectable
					then (if self.props.horizontal then Enum.SelectionBehavior.Escape else Enum.SelectionBehavior.Stop)
					else nil,

				SelectionBehaviorUp = if self.props.isSequentiallySelectable
					then (if self.props.horizontal then Enum.SelectionBehavior.Stop else Enum.SelectionBehavior.Escape)
					else nil,

				SelectionBehaviorDown = if self.props.isSequentiallySelectable
					then (if self.props.horizontal then Enum.SelectionBehavior.Stop else Enum.SelectionBehavior.Escape)
					else nil,
			},
			if itemSeparator then React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = if horizontal then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical,
			}) else nil,
			element,
			itemSeparator
		)
	else
		result = React.createElement(
			CellRendererComponent,
			Object.assign(
				table.clone(self.props),
				{ style = cellStyle, onLayout = onLayout, nativeRef = self._nativeRef }
			),
			if itemSeparator then React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = if horizontal then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical,
			}) else nil,
			element,
			itemSeparator
		)
	end

	return React.createElement(VirtualizedListCellContextProvider, { cellKey = self.props.cellKey }, result)
end

function describeNestedLists(childList)
	local trace = "VirtualizedList trace:\n"
		.. ("  Child (%s):\n"):format(Boolean.toJSBoolean(childList.horizontal) and "horizontal" or "vertical")
		.. ("    listKey: %s\n"):format(childList.key) .. ("    cellKey: %s"):format(childList.cellKey)
	local debugInfo = childList.parentDebugInfo

	while debugInfo do
		trace ..= ("\n  Parent (%s):\n"):format(debugInfo.horizontal and "horizontal" or "vertical")
			.. ("    listKey: %s\n"):format(debugInfo.listKey) .. ("    cellKey: %s"):format(debugInfo.cellKey)
		debugInfo = debugInfo.parent
	end
	return trace
end

styles = StyleSheet.create({
	verticallyInverted = {
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
	},
	horizontallyInverted = {
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
	},
	row = { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0) },
	column = { AutomaticSize = Enum.AutomaticSize.Y },
	rowReverse = { flexDirection = "row-reverse", AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0) },
	columnReverse = { flexDirection = "column-reverse", AutomaticSize = Enum.AutomaticSize.Y },
	debug = { flex = 1 },
	debugOverlayBase = { position = "absolute", top = 0, right = 0 },
	debugOverlay = { bottom = 0, width = 20, borderColor = "blue", borderWidth = 1 },
	debugOverlayFrame = { left = 0, backgroundColor = "orange" },
	debugOverlayFrameLast = { left = 0, borderColor = "green", borderWidth = 2 },
	debugOverlayFrameVis = { left = 0, borderColor = "red", borderWidth = 2 },
})

return VirtualizedList