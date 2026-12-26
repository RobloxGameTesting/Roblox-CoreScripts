local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent

local React = require(parent.React)
local ViewRecycler = require(parent.ViewRecycler)

local RecycledFeedTypes = require(script.Parent.RecycledFeedTypes)
local RecycledFeedRow = require(script.Parent.RecycledFeedRow)
local RecycledFeedRowContext = require(script.Parent.RecycledFeedRowContext)
local useInitialScrollOffset = require(script.Parent.useInitialScrollOffset)
local useRecycledFeedHandle = require(script.Parent.useRecycledFeedHandle)

local v = { readiness = ViewRecycler.RecyclableViewReadiness.ReadyOnCommit }

local functions = {
	recordMeasurementAndShouldUpdateEstimates = function(_: number): boolean
		return false
	end,
}

local function getItemKey(p)
	return p.key
end

local itemTypesByKind = {}
local function getItemType(p)
	local itemType = itemTypesByKind[p.kind]
	if itemType == nil then
		itemType = ViewRecycler.createRecyclableView(RecycledFeedRow, v)
		itemTypesByKind[p.kind] = itemType
	end
	return itemType
end

local function buildRows(list, current)
	local list2 = table.create(#list)
	local rowItemsByKey = {}
	local itemsByKey = {}
	local duplicateKeys = {}
	local flag = current ~= nil
	for _, item in list do
		if itemsByKey[item.key] ~= nil then
			table.insert(duplicateKeys, item.key)
		else
			local rowItem = if current then current.rowItemsByKey[item.key] else nil
			local v
			if rowItem ~= nil and rowItem.kind == item.kind then
				v = rowItem
			else
				v = table.freeze({ key = item.key, kind = item.kind })
			end
			table.insert(list2, v)
			if flag and current.rowItems[#list2] ~= v then
				flag = false
			end
			rowItemsByKey[item.key] = v
			itemsByKey[item.key] = item
		end
	end
	if flag and #current.rowItems ~= #list2 then
		flag = false
	end
	return {
		rowItems = if flag then current.rowItems else list2,
		rowItemsByKey = rowItemsByKey,
		itemsByKey = itemsByKey,
		duplicateKeys = duplicateKeys,
	}
end

local function reportMeasurements(measured, callback) -- 1 equivalent call inferred from this helper
	local clone = table.clone(measured)
	function clone.updateItemMeasurement(p)
		local result = measured.updateItemMeasurement(p)
		if result.accepted then
			callback(p)
		end
		return result
	end
	return clone
end

local function useRecycledFeedViewModel(props)
	local ref = React.useRef(true)
	React.useEffect(function()
		return function()
			ref.current = false
		end
	end, {})

	local ref2 = React.useRef(nil)
	local rows = React.useMemo(function()
		return buildRows(props.items, ref2.current)
	end, { props.items })
	React.useLayoutEffect(function()
		ref2.current = rows
	end, { rows })
	React.useEffect(function()
		for _, duplicateKey in rows.duplicateKeys do
			warn(`RecycledFeed: dropped an item with duplicate key "{duplicateKey}"`)
		end
	end, { rows.duplicateKeys })
	local rowItems = rows.rowItems

	local ref3 = React.useRef(nil)
	local initialScrollOffset = useInitialScrollOffset(props.initialScrollOffset, rowItems, ref3)
	local onRowMeasured = initialScrollOffset.onRowMeasured

	local state, setState = React.useState(false)
	local ref4 = React.useRef(false)
	local callback = React.useCallback(function(p)
		if not ref4.current and p.length > 0 then
			ref4.current = true
			task.defer(function()
				if ref.current then
					setState(true)
				end
			end)
		end
		onRowMeasured(p.itemKey)
	end, { onRowMeasured })

	local ref5 = React.useRef(nil)
	local v =
		if props.estimatedRowLength ~= nil then math.max(1, math.round(props.estimatedRowLength)) else ref5.current
	React.useLayoutEffect(function()
		ref5.current = v
	end, { v })

	local propagateEstimates = props.propagateEstimates ~= false
	local layout = React.useMemo(function()
		if v == nil then
			return nil
		end

		return reportMeasurements(ViewRecycler.Layout.measured({ -- inferred equivalent call
			estimatedItemLength = v,
			estimationPolicy = if propagateEstimates then nil else functions,
		}), callback)
	end, { v, propagateEstimates, callback })
	React.useEffect(function()
		return function()
			if layout then
				layout.destroy()
			end
		end
	end, { layout })

	local ref6 = React.useRef(nil)
	React.useLayoutEffect(function()
		local current = ref6.current
		ref6.current = nil
		local refCurrent = ref3.current
		if current ~= nil and refCurrent ~= nil then
			refCurrent.restoreScrollAnchorSnapshot(current)
		end
		return function()
			local current = ref3.current
			ref6.current = if current then current.captureScrollAnchorSnapshot() else nil
		end
	end, { layout })

	local data = React.useMemo(function()
		return {
			items = rowItems,
			getItemKey = getItemKey,
		}
	end, { rowItems })

	local scrollingFrameRef = useRecycledFeedHandle(ref3, props.feedRef, props.scrollingFrameRef)

	local ref7 = React.useRef(false)

	local requestImpressionsSignal = props.requestImpressionsSignal
	local ref8 = React.useRef(false)
	local onRowCommitted = React.useCallback(function()
		if requestImpressionsSignal == nil or ref8.current then
			return
		end
		ref8.current = true
		task.defer(function()
			ref8.current = false
			if ref.current and ref7.current then
				requestImpressionsSignal:fire()
			end
		end)
	end, { requestImpressionsSignal })

	local onVisibleRangeChanged = initialScrollOffset.onVisibleRangeChanged
	local onVisibleRangeChanged2 = React.useCallback(function(p)
		onVisibleRangeChanged(p)
		onRowCommitted()
	end, { onVisibleRangeChanged, onRowCommitted })

	local endReachedThreshold = React.useMemo(function()
		return if props.endReachedThreshold ~= nil then { viewportFraction = props.endReachedThreshold } else nil
	end, { props.endReachedThreshold })

	local hideUntilMeasured = props.hideUntilMeasured ~= false
	local v2 = (state or not hideUntilMeasured) and not initialScrollOffset.isRestoring or #rowItems == 0
	React.useLayoutEffect(function()
		ref7.current = v2
	end, { v2 })

	React.useEffect(function()
		if v2 then
			onRowCommitted()
		end
	end, { v2, onRowCommitted })

	local rowContext = React.useMemo(
		function()
			return {
				rowViews = props.rowViews,
				itemsByKey = rows.itemsByKey,
				clearRemovedRows = props.clearRemovedRows == true,
				onRowCommitted = onRowCommitted,
			}
		end,
		{
			props.rowViews,
			rows.itemsByKey,
			props.clearRemovedRows,
			onRowCommitted,
		}
	)

	local scrollingFrameProps = React.useMemo(function()
		return {
			Name = props.scrollingFrameName,
			Visible = v2,
			Selectable = false,
			ClipsDescendants = false,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 0,

			ElasticBehavior = Enum.ElasticBehavior.Always,
			ScrollingEnabled = props.scrollingEnabled,
		}
	end, { props.scrollingFrameName, v2, props.scrollingEnabled })

	return {
		data = data,
		layout = layout,
		itemType = getItemType,
		overscan = math.max(0, props.overscan or 2),
		listRef = ref3,
		scrollingFrameRef = scrollingFrameRef,
		scrollingFrameProps = scrollingFrameProps,
		onScrollOffsetChanged = props.onScroll,
		onVisibleRangeChanged = onVisibleRangeChanged2,
		onEndReached = props.onEndReached,
		endReachedThreshold = endReachedThreshold,
		tag = props.tag,
		horizontalPadding = props.horizontalPadding or 0,
		clipsDescendants = props.clipsDescendants ~= false,
		rowContext = rowContext,
		Size = props.Size,
		LayoutOrder = props.LayoutOrder,
	}
end

return useRecycledFeedViewModel