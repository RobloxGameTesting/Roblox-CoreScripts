local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerRoblox").Flags).FFlagViewRecyclerReact084
local FFlagViewRecyclerReact08 = require(script:FindFirstAncestor("ViewRecyclerRoblox").Flags).FFlagViewRecyclerReact08
local ViewRecyclerRoblox = script:FindFirstAncestor("ViewRecyclerRoblox")
local ViewRecycler = require(ViewRecyclerRoblox.Parent.ViewRecycler)

local AttachedViewportOverlay = require(ViewRecyclerRoblox.RobloxAdapter.AttachedViewportOverlay)
local HostPlacement = require(ViewRecyclerRoblox.RobloxAdapter.HostPlacement)
local HostPresentationPhase = require(ViewRecyclerRoblox.RobloxAdapter.HostPresentationPhase)

local ReducedMotion = require(ViewRecyclerRoblox.RobloxAdapter.ReducedMotion)
local ScrollHost = require(ViewRecyclerRoblox.RobloxAdapter.ScrollHost)

local VacantHosts = require(ViewRecyclerRoblox.RobloxAdapter.VacantHosts)
local VirtualizerConfigurationKeys = require(ViewRecyclerRoblox.RobloxAdapter.VirtualizerConfigurationKeys)
local VisibleItemsPresentation = require(ViewRecyclerRoblox.RobloxAdapter.VisibleItemsPresentation)
local createRecyclingScope = require(ViewRecyclerRoblox.RobloxAdapter.createRecyclingScope)

local Axis = ViewRecycler.Axis

local reachedThreshold = ViewRecycler.Adapter._Private.ReachedThreshold
local scrollMotion = ViewRecycler.Adapter._Private.ScrollMotion
local shallowTable = ViewRecycler.Adapter._Private.ShallowTable

local list
if not FFlagViewRecyclerReact084 then
	list = nil
	if not FFlagViewRecyclerReact08 then
		list = table.freeze({
			"scrollingFrame",
			"viewportOverlay",
			"axis",
			"dataSource",
			"layout",
			"overscan",
			"dataPrefetch",
			"contentAlignment",
			"isItemStickyHeader",
			"pinnedStartItem",
			"pinnedEndItem",
			"preserveScrollPositionOnChange",
			"initialScrollAlignment",
			"autoScrollOnChange",
			"autoScrollThreshold",
			"onStartReached",
			"onEndReached",
			"startReachedThreshold",
			"endReachedThreshold",
			"onViewportChanged",
			"onScrollOffsetChanged",
			"onContentLengthChanged",
			"onVisibleRangeChanged",
			"onMountedRangeChanged",
			"onVisibleItemsPresented",
			"onDataPrefetchRequested",
		})
	end
end

local list2 = table.freeze({
	"axis",
	"onStartReached",
	"onEndReached",
	"onViewportChanged",
	"onScrollOffsetChanged",
	"onContentLengthChanged",
})

local v = table.freeze(if FFlagViewRecyclerReact084 then {
	"overscan",
	"contentAlignment",
	"initialScrollAlignment",
	"autoScrollOnChange",
	"preserveScrollPositionOnChange",
	"isItemStickyHeader",
} else {
	"overscan",
	"dataPrefetch",
	"contentAlignment",
	"endReachedThreshold",
	"initialScrollAlignment",
	"autoScrollOnChange",
	"autoScrollThreshold",
	"startReachedThreshold",
	"preserveScrollPositionOnChange",
	"isItemStickyHeader",
})

local keys, list3, coreScrollOptions
if FFlagViewRecyclerReact084 then
	keys = table.freeze({
		"endReachedThreshold",
		"autoScrollThreshold",
		"startReachedThreshold",
	})
	list3 = table.freeze({ "startItems", "endItems" })

	function coreScrollOptions(data, animatedScroll)
		if data == nil or data.animated ~= true or ReducedMotion.isEnabled() then
			return nil
		end
		local animatedScroll2 = animatedScroll or {}
		return {
			animated = true,
			jumpDistance = data.jumpDistance or animatedScroll2.jumpDistance,
			frequency = data.frequency or animatedScroll2.frequency,
			cruiseSpeed = data.cruiseSpeed or animatedScroll2.cruiseSpeed,
			approachDistance = data.approachDistance or animatedScroll2.approachDistance,
			landingDistance = data.landingDistance or animatedScroll2.landingDistance,
		}
	end
end

local function pick(dict) -- 2 equivalent calls inferred from this helper
	local result = {}

	for _, key in if FFlagViewRecyclerReact084 then VirtualizerConfigurationKeys elseif FFlagViewRecyclerReact08 then VirtualizerConfigurationKeys else list do
		result[key] = dict[key]
	end
	return result
end

local function samePinnedItem(item, item2) -- 2 equivalent calls inferred from this helper
	return shallowTable.equal(item or {}, item2 or {})
end

local sameThresholds
if FFlagViewRecyclerReact084 then
	function sameThresholds(a, b): boolean
		for _, key in keys do
			if not reachedThreshold.equal(a[key], b[key]) then
				return false
			end
		end
		return true
	end
end

local function samePolicy(configuration, result)
	return (if FFlagViewRecyclerReact084 then shallowTable.containsEqual(configuration, result, v) and sameThresholds(configuration, result) and shallowTable.optionalContainsEqual(
		configuration.dataPrefetch,
		result.dataPrefetch,
		list3
	) else shallowTable.containsEqual(configuration, result, v))
		and (configuration.onStartReached == nil) == (result.onStartReached == nil)
		and (configuration.onEndReached == nil) == (result.onEndReached == nil)
		and samePinnedItem(configuration.pinnedStartItem, result.pinnedStartItem) -- inferred equivalent call
		and samePinnedItem(configuration.pinnedEndItem, result.pinnedEndItem) -- inferred equivalent call
end

local function stackedSpacing(p) -- 2 equivalent calls inferred from this helper
	local layoutStackedSpacing = p.layout.stackedSpacing
	return if layoutStackedSpacing ~= nil then layoutStackedSpacing() else nil
end

local function assertPlaceable(layout) -- 2 equivalent calls inferred from this helper
	assert(
		not layout.requiresItemMeasurement() or layout.stackedSpacing ~= nil,
		"createVirtualizer: a Layout that requires Item measurement must be a Stacked layout"
	)
end

local needsOwnedOverlay
if FFlagViewRecyclerReact084 then
	function needsOwnedOverlay(data): boolean
		return data.viewportOverlay == nil
			and data.scrollingFrame ~= nil
			and (data.isItemStickyHeader ~= nil or data.pinnedStartItem ~= nil or data.pinnedEndItem ~= nil)
	end
end

if not FFlagViewRecyclerReact084 then
	needsOwnedOverlay = nil
	if FFlagViewRecyclerReact08 then
		function needsOwnedOverlay(data): boolean
			return data.viewportOverlay == nil
				and data.scrollingFrame ~= nil
				and (data.isItemStickyHeader ~= nil or data.pinnedStartItem ~= nil or data.pinnedEndItem ~= nil)
		end
	end
end

local function corePolicy(data)
	return {
		overscan = data.overscan,
		dataPrefetch = data.dataPrefetch,
		contentAlignment = data.contentAlignment,
		endThreshold = data.endReachedThreshold,
		initialScrollAlignment = data.initialScrollAlignment,
		autoScrollOnChange = data.autoScrollOnChange,
		autoScrollThreshold = data.autoScrollThreshold,
		startReachedThreshold = data.startReachedThreshold,
		startReachedEnabled = data.onStartReached ~= nil,
		endReachedEnabled = data.onEndReached ~= nil,
		pinnedItems = {
			isItemStickyHeader = data.isItemStickyHeader,
			pinnedStartItem = data.pinnedStartItem,
			pinnedEndItem = data.pinnedEndItem,
		},
		preserveScrollPositionOnChange = data.preserveScrollPositionOnChange ~= false,
	}
end

local function createVirtualizer(data)
	assert(data.axis == Axis.X or data.axis == Axis.Y, "createVirtualizer: invalid axis")
	assertPlaceable(data.layout) -- inferred equivalent call

	local result
	if FFlagViewRecyclerReact084 then
		scrollMotion.validate(data.animatedScroll, "createVirtualizer: animatedScroll")
		result = VacantHosts.forScope(data.recyclingScope)
	end
	local configuration = pick(data) -- inferred equivalent call
	local flag = false

	local active

	if FFlagViewRecyclerReact084 then
		active = data.active ~= false
	else
		active = nil
		if FFlagViewRecyclerReact08 then
			active = data.active ~= false
		end
	end
	local flag2 = false
	local flag3 = false
	local flag4 = false
	local flag5 = false
	local virtualizer
	local scrollHost

	local visibleItemsPresentation = VisibleItemsPresentation.new(function()
		return if flag then nil else configuration.onVisibleItemsPresented
	end)

	local v, syncOwnedOverlay, viewportContainer

	if FFlagViewRecyclerReact084 then
		v = nil

		function syncOwnedOverlay(player)
			local v2 = v
			if not needsOwnedOverlay(player) then
				v = nil
				return v2
			end
			local scrollingFrame = player.scrollingFrame
			if v2 ~= nil and v2.scrollingFrame == scrollingFrame and v2.axis == player.axis then
				return nil
			end
			v = {
				scrollingFrame = scrollingFrame,
				axis = player.axis,
				handle = AttachedViewportOverlay.new(scrollingFrame, player.axis),
			}
			return v2
		end
		function viewportContainer(p)
			local viewportOverlay = p.viewportOverlay
			if viewportOverlay ~= nil then
				return viewportOverlay
			end
			local v2 = v
			return if v2 ~= nil then v2.handle.overlay else nil
		end
		syncOwnedOverlay(configuration)
	else
		v = nil
		syncOwnedOverlay = nil
		viewportContainer = nil
		if FFlagViewRecyclerReact08 then
			v = nil

			function syncOwnedOverlay(player)
				local v2 = v
				if not needsOwnedOverlay(player) then
					v = nil
					return v2
				end
				local scrollingFrame = player.scrollingFrame
				if v2 ~= nil and v2.scrollingFrame == scrollingFrame and v2.axis == player.axis then
					return nil
				end
				v = {
					scrollingFrame = scrollingFrame,
					axis = player.axis,
					handle = AttachedViewportOverlay.new(scrollingFrame, player.axis),
				}
				return v2
			end
			function viewportContainer(p)
				local viewportOverlay = p.viewportOverlay
				if viewportOverlay ~= nil then
					return viewportOverlay
				end
				local v2 = v
				return if v2 ~= nil then v2.handle.overlay else nil
			end
			syncOwnedOverlay(configuration)
		end
	end

	local hostPlacement = HostPlacement.new({
		vacantHosts = if FFlagViewRecyclerReact084 then result else nil,
		container = configuration.scrollingFrame,
		viewportContainer = if FFlagViewRecyclerReact084 then viewportContainer(configuration)
			elseif FFlagViewRecyclerReact08 then viewportContainer(configuration)
			else configuration.viewportOverlay,
		axis = configuration.axis,
		selfSizing = configuration.layout.requiresItemMeasurement(),
		stackedSpacing = stackedSpacing(configuration), -- inferred equivalent call
		onItemMeasurements = function(p)
			virtualizer.submitMeasurements(p)
		end,
		onItemViewPresentationChanged = function(a, b)
			local onItemViewPresentationChanged = data.onItemViewPresentationChanged
			if onItemViewPresentationChanged ~= nil then
				onItemViewPresentationChanged(a, b)
			end
			visibleItemsPresentation.presentationChanged(a, b)
		end,
		getCanvasOriginOffset = function()
			return if scrollHost == nil then 0 else scrollHost.getCanvasOriginOffset()
		end,
	})
	local v2 = table.freeze({ apply = hostPlacement.apply })

	local presentItemView = data.presentItemView or function(p, state, flag, p2)
		local transition = data.transition
		if state == nil then
			p2.apply(p, nil)
			if flag and transition ~= nil then
				transition(p, nil)
			end
			return
		end
		local guiObject = if data.getInstance ~= nil then data.getInstance(p) else p
		assert(
			typeof(guiObject) == "Instance" and guiObject:IsA("GuiObject"),
			"createVirtualizer: ItemView host must be a GuiObject"
		)

		if flag then
			p2.apply(p, {
				host = guiObject,
				phase = HostPresentationPhase.Hidden,
				state = state,
			})
			if transition ~= nil then
				transition(p, state.assignment)
			end
		end
		p2.apply(p, {
			host = guiObject,
			phase = HostPresentationPhase.Presented,
			state = state,
		})
	end

	local object = setmetatable({}, { __mode = "k" })

	local function present(key, p) -- 3 equivalent calls inferred from this helper
		local assignment = if p ~= nil then p.assignment else nil
		local flag = object[key] ~= assignment
		if flag then
			object[key] = assignment
		end
		presentItemView(key, p, flag, v2)
	end

	local v3

	local function presentChanges()
		local v = v3
		v3 = nil
		visibleItemsPresentation.present(v, configuration.dataSource.getItemCount(), function()
			hostPlacement.setMountedWindow(v, function()
				for _, v4 in v.departed do
					present(v4) -- inferred equivalent call
				end

				for _, v4 in v.entered do
					present(v4.itemView, v4.state) -- inferred equivalent call
				end
				for _, v4 in v.updated do
					present(v4.itemView, v4.state) -- inferred equivalent call
				end
			end)
		end)
	end

	local function applyRecord(p, data)
		v3 = data
		scrollHost.applyRecord(data, presentChanges)
		if not flag2 then
			return
		end
		if p.visibleRange ~= data.visibleRange then
			if flag3 then
				flag4 = true
			end
			if configuration.onVisibleRangeChanged ~= nil then
				configuration.onVisibleRangeChanged(data.visibleRange)
			end
		end
		if p.mountedRange ~= data.mountedRange then
			if flag3 then
				flag5 = true
			end
			if configuration.onMountedRangeChanged ~= nil then
				configuration.onMountedRangeChanged(data.mountedRange)
			end
		end
		if configuration.onDataPrefetchRequested ~= nil then
			for _, dataPrefetchRequest in data.dataPrefetchRequests do
				configuration.onDataPrefetchRequested(dataPrefetchRequest)
			end
		end
	end

	local corePolicy2 = corePolicy(configuration)
	virtualizer = ViewRecycler.Adapter.createVirtualizer({
		dataSource = configuration.dataSource,
		layout = configuration.layout,
		recyclingScope = data.recyclingScope,
		getItemViewType = data.getItemViewType,
		isReadyOnAssignment = if FFlagViewRecyclerReact084 then data.isReadyOnAssignment else nil,
		overscan = corePolicy2.overscan,
		dataPrefetch = corePolicy2.dataPrefetch,
		contentAlignment = corePolicy2.contentAlignment,
		endThreshold = corePolicy2.endThreshold,
		initialScrollAlignment = corePolicy2.initialScrollAlignment,
		autoScrollOnChange = corePolicy2.autoScrollOnChange,
		autoScrollThreshold = corePolicy2.autoScrollThreshold,
		startReachedThreshold = corePolicy2.startReachedThreshold,
		startReachedEnabled = corePolicy2.startReachedEnabled,
		endReachedEnabled = corePolicy2.endReachedEnabled,
		isItemStickyHeader = corePolicy2.pinnedItems.isItemStickyHeader,
		pinnedStartItem = corePolicy2.pinnedItems.pinnedStartItem,
		pinnedEndItem = corePolicy2.pinnedItems.pinnedEndItem,
		preserveScrollPositionOnChange = corePolicy2.preserveScrollPositionOnChange,
		diagnostics = data.diagnostics,
		onTransaction = applyRecord,
	})

	scrollHost = ScrollHost.new({
		observeScrollOffset = virtualizer.observeScrollOffset,
		setViewportSize = virtualizer.setViewportSize,
		getCurrent = virtualizer.getCurrent,
		stepAnimatedScroll = if FFlagViewRecyclerReact084 then virtualizer.stepAnimatedScroll else nil,
		stopAnimatedScroll = if FFlagViewRecyclerReact084 then virtualizer.stopAnimatedScroll else nil,
		getInstance = function()
			return if flag then nil else configuration.scrollingFrame
		end,
		getConfiguration = function()
			return configuration
		end,
		onCanvasOriginMoved = hostPlacement.reposition,
	})

	local function update(p)
		if flag then
			return
		end
		local previousConfiguration = configuration
		local result = pick(p) -- inferred equivalent call
		assert(result.axis == Axis.X or result.axis == Axis.Y, "createVirtualizer: invalid axis")
		assertPlaceable(result.layout) -- inferred equivalent call

		if FFlagViewRecyclerReact084 then
			scrollMotion.validate(result.animatedScroll, "createVirtualizer: animatedScroll")
		end
		local flag6 = result.dataSource ~= previousConfiguration.dataSource
		local flag7 = result.layout ~= previousConfiguration.layout
		local flag8 = result.scrollingFrame ~= previousConfiguration.scrollingFrame
		local result2, v

		if FFlagViewRecyclerReact084 then
			local result3 = viewportContainer(previousConfiguration)
			result2 = syncOwnedOverlay(result)
			v = viewportContainer(result) ~= result3
		else
			result2 = nil
			v = nil
			if FFlagViewRecyclerReact08 then
				local result3 = viewportContainer(previousConfiguration)
				result2 = syncOwnedOverlay(result)
				v = viewportContainer(result) ~= result3
			end
		end
		local v4 = flag8
			or (if FFlagViewRecyclerReact084 then v elseif FFlagViewRecyclerReact08 then v else result.viewportOverlay ~= previousConfiguration.viewportOverlay)
			or result.axis ~= previousConfiguration.axis
			or flag7
			or (result.isItemStickyHeader == nil) ~= (previousConfiguration.isItemStickyHeader == nil)

		local destroyedHost
		if FFlagViewRecyclerReact084 then
			destroyedHost = active and (flag8 or v) and hostPlacement.hasDestroyedHost()
		end

		if if FFlagViewRecyclerReact084 then destroyedHost else FFlagViewRecyclerReact08 then
			if FFlagViewRecyclerReact084 then
				virtualizer.setActive(false)
			else
				destroyedHost = active and (flag8 or v) and hostPlacement.hasDestroyedHost()
				if destroyedHost then
					virtualizer.setActive(false)
				end
			end
		end
		configuration = result

		if flag6 then
			visibleItemsPresentation.rearm()
		end
		if flag6 or flag7 then
			hostPlacement.cancelPendingMeasurements()
			if flag6 and flag7 then
				virtualizer.setDataSourceAndLayout(result.dataSource, result.layout)
			elseif flag6 then
				virtualizer.setDataSource(result.dataSource)
			else
				virtualizer.setLayout(result.layout)
			end
		end
		if v4 then
			hostPlacement.setConfiguration({
				container = result.scrollingFrame,
				viewportContainer = if FFlagViewRecyclerReact084 then viewportContainer(result)
					elseif FFlagViewRecyclerReact08 then viewportContainer(result)
					else result.viewportOverlay,
				axis = result.axis,
				selfSizing = result.layout.requiresItemMeasurement(),
				stackedSpacing = stackedSpacing(result), -- inferred equivalent call
			})
		end
		if if FFlagViewRecyclerReact084 then result2 ~= nil else FFlagViewRecyclerReact08 then
			if FFlagViewRecyclerReact084 or result2 ~= nil then
				result2.handle.destroy()
			end
		end

		if not samePolicy(previousConfiguration, result) then
			virtualizer.setPolicy(corePolicy(result))
		end
		if not shallowTable.containsEqual(previousConfiguration, result, list2) then
			scrollHost.configurationChanged()
		end
		if flag8 then
			scrollHost.scrollingFrameChanged()
		end
		if if FFlagViewRecyclerReact084 then destroyedHost else FFlagViewRecyclerReact08 then
			if FFlagViewRecyclerReact084 or destroyedHost then
				virtualizer.setActive(true)
			end
		end
	end

	local function updateWith(callback) -- 8 equivalent calls inferred from this helper
		local clone = table.clone(configuration)
		callback(clone)
		update(clone)
	end

	local fn

	local function destroy()
		if flag then
			return
		end
		flag = true
		if fn ~= nil then
			fn()
			fn = nil
		end
		virtualizer.destroy()
		hostPlacement.destroy()

		local v4

		if FFlagViewRecyclerReact084 then
			v4 = v
			v = nil
		else
			v4 = nil
		end
		if if FFlagViewRecyclerReact084 then v4 ~= nil else FFlagViewRecyclerReact08 then
			if FFlagViewRecyclerReact084 then
				v4.handle.destroy()
			else
				local v5 = v
				v = nil
				if v5 ~= nil then
					v5.handle.destroy()
				end
			end
		end
	end

	if data.active == false then
		virtualizer.setActive(false)
	end
	fn = scrollHost.connect()
	flag2 = true
	flag3 = true
	local success, result2 = pcall(virtualizer.activate)
	flag3 = false
	if not success then
		destroy()
		error(result2, 0)
	end
	local current = virtualizer.getCurrent()
	if not flag4 and configuration.onVisibleRangeChanged ~= nil then
		configuration.onVisibleRangeChanged(current.visibleRange)
	end
	if not flag5 and configuration.onMountedRangeChanged ~= nil then
		configuration.onMountedRangeChanged(current.mountedRange)
	end

	return {
		update = update,
		setActive = if FFlagViewRecyclerReact084 then function(active2)
				if not flag then
					active = active2
					virtualizer.setActive(active2)
				end
			end
			elseif FFlagViewRecyclerReact08 then function(active2)
				if not flag then
					active = active2
					virtualizer.setActive(active2)
				end
			end
			else function(active)
				if not flag then
					virtualizer.setActive(active)
				end
			end,
		scrollToOffset = if FFlagViewRecyclerReact084
			then function(p, data)
				local scrollToOffset = virtualizer.scrollToOffset(
					p,
					coreScrollOptions(data, configuration.animatedScroll)
				)
				return scrollToOffset.animatedScrollTarget or scrollToOffset.scrollState.scrollOffset
			end
			else function(p)
				return virtualizer.scrollToOffset(p).scrollState.scrollOffset
			end,
		scrollToStart = if FFlagViewRecyclerReact084
			then function(data)
				virtualizer.scrollToStart(coreScrollOptions(data, configuration.animatedScroll))
			end
			else function()
				virtualizer.scrollToStart()
			end,
		scrollToEnd = if FFlagViewRecyclerReact084
			then function(data)
				virtualizer.scrollToEnd(coreScrollOptions(data, configuration.animatedScroll))
			end
			else function()
				virtualizer.scrollToEnd()
			end,
		scrollBy = function(p)
			return virtualizer.scrollBy(p).scrollState.scrollOffset
		end,
		scrollToIndex = function(p, data)
			if scrollHost.isReady() then
				if FFlagViewRecyclerReact084 then
					virtualizer.scrollToIndex(
						p,
						data and data.alignment,
						coreScrollOptions(data, configuration.animatedScroll)
					)
				else
					virtualizer.scrollToIndex(p, data and data.alignment)
				end
			end
		end,
		setDataSource = function(dataSource)
			updateWith(function(p) -- inferred equivalent call
				p.dataSource = dataSource
			end)
		end,
		setLayout = function(layout)
			updateWith(function(p) -- inferred equivalent call
				p.layout = layout
			end)
		end,
		setDataSourceAndLayout = function(dataSource, layout)
			updateWith(function(state) -- inferred equivalent call
				state.dataSource = dataSource
				state.layout = layout
			end)
		end,
		setOverscan = function(overscan)
			updateWith(function(p) -- inferred equivalent call
				p.overscan = overscan
			end)
		end,
		setDataPrefetch = function(dataPrefetch)
			updateWith(function(p) -- inferred equivalent call
				p.dataPrefetch = dataPrefetch
			end)
		end,
		setContentAlignment = function(contentAlignment)
			updateWith(function(p) -- inferred equivalent call
				p.contentAlignment = contentAlignment
			end)
		end,
		setPinnedItems = function(data)
			updateWith(function(state) -- inferred equivalent call
				state.isItemStickyHeader = data.isItemStickyHeader
				state.pinnedStartItem = data.pinnedStartItem
				state.pinnedEndItem = data.pinnedEndItem
			end)
		end,
		setPreserveScrollPositionOnChange = function(preserveScrollPositionOnChange)
			updateWith(function(p) -- inferred equivalent call
				p.preserveScrollPositionOnChange = preserveScrollPositionOnChange
			end)
		end,
		refreshItemViews = function()
			virtualizer.refresh()
		end,
		isReady = scrollHost.isReady,
		getVisibleRange = function()
			return virtualizer.getCurrent().visibleRange
		end,
		getMountedRange = function()
			return virtualizer.getCurrent().mountedRange
		end,
		getScrollState = function()
			return virtualizer.getCurrent().scrollState
		end,
		captureScrollAnchorSnapshot = function()
			return virtualizer.captureScrollAnchorSnapshot()
		end,
		restoreScrollAnchorSnapshot = function(p)
			return virtualizer.restoreScrollAnchorSnapshot(p).scrollState.scrollOffset
		end,
		destroy = destroy,
		setScrollOffset = if FFlagViewRecyclerReact084 then nil
			elseif FFlagViewRecyclerReact08 then nil
			else function(scrollOffset)
				virtualizer.setScrollOffset(scrollOffset)
			end,
	}
end

return createVirtualizer