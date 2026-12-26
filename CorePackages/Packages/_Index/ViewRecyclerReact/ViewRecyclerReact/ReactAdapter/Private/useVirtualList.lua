local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact084
local FFlagViewRecyclerReact08 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact08
local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")
local ViewRecyclerRoblox = require(ViewRecyclerReact.Parent.ViewRecyclerRoblox)

local Destination = require(script.Parent.Destination)

local PlacementKind = require(script.Parent.PlacementKind)
local React = require(ViewRecyclerReact.Parent.React)
local RecyclableViewRegistry = require(script.Parent.RecyclableViewRegistry)

local RecyclingScopeContext = require(script.Parent.RecyclingScopeContext)
local RecyclingViewportContext = require(script.Parent.RecyclingViewportContext)
local Signals = require(ViewRecyclerReact.Parent.Signals)
local VirtualListShell = require(script.Parent.VirtualListShell)

local useCompositionPlacement = require(script.Parent.useCompositionPlacement)
local useRecyclingScope = require(script.Parent.useRecyclingScope)
local virtualizerConfiguration = require(script.Parent.virtualizerConfiguration)

local effect = if FFlagViewRecyclerReact084 then React.useLayoutEffect else React.useEffect

local function assignRef(ref, current) -- 4 equivalent calls inferred from this helper
	if ref == nil then
		return
	end
	if type(ref) == "function" then
		ref(current)
	else
		ref.current = current
	end
end

local configuration
if not FFlagViewRecyclerReact084 then
	configuration = nil
	if not FFlagViewRecyclerReact08 then
		local function toCorePinnedItem(data)
			if data == nil then
				return nil
			end
			return {
				key = data.key,
				value = data.value,
				itemViewType = data.itemType,
			}
		end

		function configuration(data, p)
			return {
				scrollingFrame = p.scrollingFrame,
				viewportOverlay = p.viewportOverlay,
				axis = data.axis,
				dataSource = data.dataSource,
				layout = data.layout,
				onStartReached = data.onStartReached,
				onEndReached = data.onEndReached,
				onViewportChanged = data.onViewportChanged,
				onScrollOffsetChanged = data.onScrollOffsetChanged,
				onContentLengthChanged = data.onContentLengthChanged,
				onVisibleRangeChanged = data.onVisibleRangeChanged,
				onMountedRangeChanged = data.onMountedRangeChanged,
				onVisibleItemsPresented = data.onVisibleItemsPresented,
				onDataPrefetchRequested = data.onDataPrefetchRequested,
				overscan = data.overscan,
				dataPrefetch = data.dataPrefetch,
				contentAlignment = data.contentAlignment,
				endReachedThreshold = data.endReachedThreshold,
				initialScrollAlignment = data.initialScrollAlignment,
				autoScrollOnChange = data.autoScrollOnChange,
				autoScrollThreshold = data.autoScrollThreshold,
				startReachedThreshold = data.startReachedThreshold,
				isItemStickyHeader = data.isItemStickyHeader,
				pinnedStartItem = toCorePinnedItem(data.pinnedStartItem),
				pinnedEndItem = toCorePinnedItem(data.pinnedEndItem),
				preserveScrollPositionOnChange = data.preserveScrollPositionOnChange,
			}
		end
	end
end

local function hostTarget(ref, ref2) -- 3 equivalent calls inferred from this helper
	return {
		scrollingFrame = ref.current,
		viewportOverlay = ref2.current,
	}
end

local function assertAttachable(current) -- 1 equivalent call inferred from this helper
	assert(
		current.scrollingFrameProps == nil,
		"VirtualList: `scrollingFrameProps` cannot style an attached `scrollingFrame`"
	)

	assert(current.tag == nil, "VirtualList: `tag` cannot style an attached `scrollingFrame`")
end

local function useVirtualList(current)
	local ref = React.useRef(nil)
	local result = React.useState(current.scrollingFrame ~= nil)
	assert(
		(current.scrollingFrame ~= nil) == result,
		"VirtualList: `scrollingFrame` cannot be added or removed during the list's lifetime"
	)

	if result then
		assertAttachable(current) -- inferred equivalent call
	end
	local recyclingScope
	local recyclingScope2
	if FFlagViewRecyclerReact084 then
		recyclingScope = useRecyclingScope("VirtualList")
	else
		recyclingScope = nil
		recyclingScope2 = nil
		if FFlagViewRecyclerReact08 then
			recyclingScope = useRecyclingScope("VirtualList")
		else
			recyclingScope2 = React.useContext(RecyclingScopeContext)
			assert(recyclingScope2 ~= nil, "VirtualListRenderer requires a RecyclingScope")
		end
	end
	local recyclingViewport = React.useContext(RecyclingViewportContext)
	local result2 = React.useState(function()
		local signal, setActive = Signals.createSignal(false)
		return {
			active = signal,
			setActive = setActive,
		}
	end)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(nil)

	local compositionPlacement
	if not FFlagViewRecyclerReact084 then
		compositionPlacement = nil
		if not FFlagViewRecyclerReact08 then
			recyclingScope = React.useState(function()
				return recyclingScope2.root.getScope(recyclingScope2.listOptions)
			end)
			React.useEffect(function()
				recyclingScope.bind({
					releases = {},
					requests = {},
					capacity = recyclingScope2.listOptions.maxPoolSize,
					updateCapacity = true,
				})
			end, { recyclingScope, recyclingScope2.listOptions.maxPoolSize })

			compositionPlacement = useCompositionPlacement(
				recyclingScope2.root,
				recyclingScope2.listOptions.maxPoolSize,
				recyclingScope2.listOptions.diagnostics
			)
		end
	end

	local ref5 = React.useRef(nil)
	local result3 = React.useState(function()
		local currentCurrent = current
		return {
			synchronize = function(current)
				currentCurrent = current
				ref.current = current
				local refCurrent = ref5.current
				if refCurrent ~= nil then
					refCurrent.update(
						(if FFlagViewRecyclerReact084 then virtualizerConfiguration elseif FFlagViewRecyclerReact08 then virtualizerConfiguration else configuration)(
							current,
							hostTarget(ref3, ref4) -- inferred equivalent call
						)
					)
				end
			end,
			refreshHost = function()
				local current = ref5.current
				if current ~= nil then
					current.update(
						(if FFlagViewRecyclerReact084 then virtualizerConfiguration elseif FFlagViewRecyclerReact08 then virtualizerConfiguration else configuration)(
							currentCurrent,
							hostTarget(ref3, ref4) -- inferred equivalent call
						)
					)
				end
			end,
		}
	end)

	local onScrollingFrameChanged = React.useCallback(
		function(name)
			local current = ref2.current
			if current ~= nil then
				ref2.current = nil
				current()
			end
			if name ~= nil and recyclingViewport ~= nil then
				ref2.current = recyclingViewport.register(name, result2.setActive)
			end
			result3.refreshHost()
		end,
		{
			result2,
			result3.refreshHost,
			recyclingViewport,
		}
	)

	local v, ref6
	if not FFlagViewRecyclerReact084 then
		v = nil
		ref6 = nil
		if not FFlagViewRecyclerReact08 then
			v = current.isItemStickyHeader ~= nil or current.pinnedStartItem ~= nil or current.pinnedEndItem ~= nil
			ref6 = React.useRef(nil)
		end
	end

	React.useLayoutEffect(
		function()
			if not result then
				return
			end

			local refCurrent, attachedViewportOverlay
			if not FFlagViewRecyclerReact084 then
				refCurrent = nil
				attachedViewportOverlay = nil
				if not FFlagViewRecyclerReact08 then
					refCurrent = ref6.current

					if v then
						attachedViewportOverlay = ViewRecyclerRoblox.Internal.AttachedViewportOverlay.new(
							current.scrollingFrame,
							current.axis
						)
					else
						attachedViewportOverlay = nil
					end

					ref6.current = attachedViewportOverlay
				end
			end
			ref3.current = current.scrollingFrame

			if not FFlagViewRecyclerReact084 and not FFlagViewRecyclerReact08 then
				ref4.current = if attachedViewportOverlay ~= nil then attachedViewportOverlay.overlay else nil
			end

			onScrollingFrameChanged(current.scrollingFrame)

			if not FFlagViewRecyclerReact084 and not FFlagViewRecyclerReact08 and refCurrent ~= nil then
				refCurrent.destroy()
			end
		end,
		if FFlagViewRecyclerReact084 then { result, current.scrollingFrame, onScrollingFrameChanged } elseif FFlagViewRecyclerReact08 then {
			result,
			current.scrollingFrame,
			onScrollingFrameChanged,
		} else { result, current.scrollingFrame, current.axis, v, onScrollingFrameChanged }
	)

	React.useLayoutEffect(function()
		ref.current = current
		local function instrumentation() -- 2 equivalent calls inferred from this helper
			local current = ref.current
			return if current ~= nil then current._instrumentation else nil
		end

		local listSink
		if not FFlagViewRecyclerReact084 then
			listSink = nil
			if not FFlagViewRecyclerReact08 then
				local object = setmetatable({}, { __mode = "k" })
				function listSink(key, p)
					local v = object[key]
					if v == nil then
						v = table.freeze({
							apply = function(key2)
								p.apply(key, key2)
							end,
						})
						object[key] = v
					end
					return v
				end
			end
		end

		local result = (if FFlagViewRecyclerReact084 then virtualizerConfiguration elseif FFlagViewRecyclerReact08 then virtualizerConfiguration else configuration)(
			current,
			hostTarget(ref3, ref4) -- inferred equivalent call
		)
		result.recyclingScope = recyclingScope
		function result.getItemViewType(a, b)
			local current = ref.current
			local itemType = current.itemType
			assert(
				RecyclableViewRegistry.isRegistered(itemType) or type(itemType) == "function",
				"VirtualList: `itemType` must be a Recyclable view type or selector"
			)

			local itemViewType
			if RecyclableViewRegistry.isRegistered(itemType) then
				itemViewType = itemType
			else
				itemViewType = itemType(a, b)
			end
			assert(
				RecyclableViewRegistry.isRegistered(itemViewType),
				"VirtualList: `itemType` selector must return a Recyclable view type"
			)

			return itemViewType
		end
		result.diagnostics = current.diagnostics
		result.active = if recyclingViewport ~= nil then result2.active(false) else nil

		if FFlagViewRecyclerReact084 then
			function result.isReadyOnAssignment(p)
				return p.isReadyOnAssignment()
			end
		end
		function result.presentItemView(p, state, flag, p2)
			p.transition(if state ~= nil then table.freeze({
				assignment = state.assignment,
				index = state.index,
				destination = table.freeze({
					kind = (if FFlagViewRecyclerReact084 then Destination.Kind elseif FFlagViewRecyclerReact08 then Destination.Kind else PlacementKind).List,
					state = state,
					sink = if FFlagViewRecyclerReact084 then p2
						elseif FFlagViewRecyclerReact08 then p2
						else listSink(p, p2),

					compositionPlacement = if FFlagViewRecyclerReact084 then nil
						elseif FFlagViewRecyclerReact08 then nil
						else compositionPlacement,
				}),
			}) else nil)
			local instrumentation2 = instrumentation() -- inferred equivalent call
			if flag and instrumentation2 ~= nil and instrumentation2.assignmentChanged ~= nil then
				instrumentation2.assignmentChanged(p, if state ~= nil then state.assignment else nil)
			end
		end
		function result.onItemViewPresentationChanged(a, b)
			local instrumentation2 = instrumentation() -- inferred equivalent call
			if instrumentation2 ~= nil and instrumentation2.presentationChanged ~= nil then
				instrumentation2.presentationChanged(a, b)
			end
		end
		local virtualizer = ViewRecyclerRoblox.createVirtualizer(result)
		ref5.current = virtualizer
		local effect
		if recyclingViewport ~= nil then
			local lastActive = result.active
			effect = Signals.createEffect(function(p)
				local active = result2.active(p)
				if active ~= lastActive then
					lastActive = active
					virtualizer.setActive(active)
				end
			end)
		end
		return function()
			if effect ~= nil then
				effect()
			end
			ref5.current = nil
			virtualizer.destroy()
		end
	end, { result3 })

	if not FFlagViewRecyclerReact084 and not FFlagViewRecyclerReact08 then
		React.useLayoutEffect(function()
			return function()
				local current = ref6.current
				if current ~= nil then
					ref6.current = nil
					current.destroy()
				end
			end
		end, {})

		React.useEffect(function()
			return recyclingScope2.registerConsumer()
		end, { recyclingScope2 })
	end

	React.useEffect(function()
		return function()
			local current = ref2.current
			if current ~= nil then
				ref2.current = nil
				current()
			end
		end
	end, {})

	React.useLayoutEffect(function()
		result3.synchronize(current)
	end)

	React.useEffect(function()
		local current = ref5.current
		if current ~= nil then
			current.refreshItemViews()
		end
	end, { current.itemType })

	effect(function()
		local function runtime() -- 11 equivalent calls inferred from this helper
			return assert(ref5.current, "VirtualList: list handle used after unmount")
		end
		local current2 = {
			scrollToIndex = function(a, b)
				runtime().scrollToIndex(a, b) -- inferred equivalent call
			end,
			scrollToOffset = if FFlagViewRecyclerReact084
				then function(a, b)
					return runtime().scrollToOffset(a, b) -- inferred equivalent call
				end
				else function(p)
					return runtime().scrollToOffset(p) -- inferred equivalent call
				end,
			scrollToStart = if FFlagViewRecyclerReact084
				then function(p)
					runtime().scrollToStart(p) -- inferred equivalent call
				end
				else function()
					runtime().scrollToStart() -- inferred equivalent call
				end,
			scrollToEnd = if FFlagViewRecyclerReact084
				then function(p)
					runtime().scrollToEnd(p) -- inferred equivalent call
				end
				else function()
					runtime().scrollToEnd() -- inferred equivalent call
				end,
			scrollBy = function(p)
				return runtime().scrollBy(p) -- inferred equivalent call
			end,
			getScrollState = function()
				return runtime().getScrollState() -- inferred equivalent call
			end,
			captureScrollAnchorSnapshot = function()
				return runtime().captureScrollAnchorSnapshot() -- inferred equivalent call
			end,
			restoreScrollAnchorSnapshot = function(p)
				return runtime().restoreScrollAnchorSnapshot(p) -- inferred equivalent call
			end,
		}
		assignRef(current.listRef, current2) -- inferred equivalent call
		return function()
			assignRef(current.listRef) -- inferred equivalent call
		end
	end, { current.listRef })

	effect(function()
		assignRef(current.scrollingFrameRef, ref3.current) -- inferred equivalent call
		return function()
			assignRef(current.scrollingFrameRef) -- inferred equivalent call
		end
	end, { current.scrollingFrameRef, ref3, current.scrollingFrame })

	local onViewportOverlayChanged = React.useCallback(function(_)
		result3.refreshHost()
	end, { result3.refreshHost })

	return {
		axis = current.axis,
		onScrollingFrameChanged = onScrollingFrameChanged,
		onViewportOverlayChanged = onViewportOverlayChanged,
		internalRef = ref3,
		viewportOverlayRef = ref4,
		scrollingFrameProps = current.scrollingFrameProps,
		tag = current.tag,
	}
end

return useVirtualList