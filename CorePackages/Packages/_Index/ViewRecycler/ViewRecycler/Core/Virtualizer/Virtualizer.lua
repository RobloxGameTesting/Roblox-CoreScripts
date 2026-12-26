local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecycler").Flags).FFlagViewRecyclerReact084
local FFlagViewRecyclerReact08 = require(script:FindFirstAncestor("ViewRecycler").Flags).FFlagViewRecyclerReact08
local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local AutoScroll = require(ViewRecycler.Core.ViewportBehavior.AutoScroll)

local AutoScrollPolicy = require(ViewRecycler.Core.Enums.AutoScrollPolicy)

local AutoScrollTarget = require(ViewRecycler.Core.Enums.AutoScrollTarget)
local DataPrefetch = require(ViewRecycler.Core.DataPrefetch)
local DataSource = require(ViewRecycler.Core.DataSource)
local DataSourceChangeType = require(ViewRecycler.Core.Enums.DataSourceChangeType)
local Diagnostics = require(ViewRecycler.Core.Diagnostics)
local Layout = require(ViewRecycler.Core.Layout)
local PaginationEdges = require(ViewRecycler.Core.ViewportBehavior.PaginationEdges)
local PinnedItems = require(ViewRecycler.Core.PinnedItems)
local PlacementTypes = require(ViewRecycler.Core.Placement.PlacementTypes)
local ReachedThreshold = require(ViewRecycler.Core.ViewportBehavior.ReachedThreshold)
local ScrollAlignment = require(ViewRecycler.Core.Enums.ScrollAlignment)

local ScrollMotion = require(ViewRecycler.Core.Virtualizer.ScrollMotion)
local ScrollObservationKind = require(ViewRecycler.Core.Enums.ScrollObservationKind)
local Types = require(ViewRecycler.Core.Types)
local DataPrefetchController = require(ViewRecycler.Core.Virtualizer.DataPrefetchController)
local ListRows = require(ViewRecycler.Core.Virtualizer.ListRows)
local createPinnedItemPlanner = require(ViewRecycler.Core.PinnedItems.createPinnedItemPlanner)
local RecyclingScope = require(ViewRecycler.Core.Recycling.RecyclingScope)
local ScrollAnchor = require(ViewRecycler.Core.Virtualizer.ScrollAnchor)

local ScrollPolicy = require(ViewRecycler.Core.ViewportBehavior.ScrollPolicy)
local SlotBinder = require(ViewRecycler.Core.Recycling.SlotBinder)
local Viewport = require(ViewRecycler.Core.Virtualizer.Viewport)

local v = table.freeze({})
local anchorConfig, paginationConfig
local plannerItem, policyConfig, keyOnly
if FFlagViewRecyclerReact084 then
	function anchorConfig(data)
		return {
			preserveScrollPositionOnChange = data.preserveScrollPositionOnChange ~= false,
			initialScrollAlignment = data.initialScrollAlignment,
			autoScrollOnChange = data.autoScrollOnChange,
			autoScrollThreshold = data.autoScrollThreshold,
		}
	end

	function paginationConfig(data)
		return {
			startReachedThreshold = data.startReachedThreshold,
			startReachedEnabled = data.startReachedEnabled == true,
			endReachedEnabled = data.endReachedEnabled == true,
		}
	end

	function plannerItem(item)
		return if item ~= nil then { key = item.key, estimatedLength = item.estimatedLength } else nil
	end
else
	anchorConfig = nil
	paginationConfig = nil
	policyConfig = nil
	if FFlagViewRecyclerReact08 then
		function anchorConfig(data)
			return {
				preserveScrollPositionOnChange = data.preserveScrollPositionOnChange ~= false,
				initialScrollAlignment = data.initialScrollAlignment,
				autoScrollOnChange = data.autoScrollOnChange,
				autoScrollThreshold = data.autoScrollThreshold,
			}
		end

		function paginationConfig(data)
			return {
				startReachedThreshold = data.startReachedThreshold,
				startReachedEnabled = data.startReachedEnabled == true,
				endReachedEnabled = data.endReachedEnabled == true,
			}
		end
	else
		function policyConfig(data)
			return {
				initialScrollAlignment = data.initialScrollAlignment,
				autoScrollOnChange = data.autoScrollOnChange,
				autoScrollThreshold = data.autoScrollThreshold,
				startReachedThreshold = data.startReachedThreshold,
				startReachedEnabled = data.startReachedEnabled == true,
				endReachedEnabled = data.endReachedEnabled == true,
			}
		end
	end

	function keyOnly(item)
		return if item ~= nil then { key = item.key } else nil
	end
end

local function createVirtualizer(data)
	local lastValue = data.dataSource
	local layout = data.layout
	local isItemStickyHeader = data.isItemStickyHeader
	local pinnedStartItem = data.pinnedStartItem
	local pinnedEndItem = data.pinnedEndItem

	local preserveScrollPositionOnChange
	if not FFlagViewRecyclerReact084 then
		preserveScrollPositionOnChange = nil
		if not FFlagViewRecyclerReact08 then
			preserveScrollPositionOnChange = data.preserveScrollPositionOnChange ~= false
		end
	end
	local dataPrefetch = data.dataPrefetch
	local flag = isItemStickyHeader ~= nil or pinnedStartItem ~= nil or pinnedEndItem ~= nil

	local viewport = Viewport({
		layout = layout,
		overscan = data.overscan,
		contentAlignment = data.contentAlignment,
		endThreshold = data.endThreshold,
	})
	local flag2, isLaidOut

	if FFlagViewRecyclerReact084 then
		flag2 = false

		function isLaidOut()
			return flag2
				and viewport.getLength() > 0
				and (lastValue.getItemCount() == 0 or viewport.getContentLength() > 0)
		end
	else
		flag2 = nil
		isLaidOut = nil
		if FFlagViewRecyclerReact08 then
			flag2 = false

			function isLaidOut()
				return flag2
					and viewport.getLength() > 0
					and (lastValue.getItemCount() == 0 or viewport.getContentLength() > 0)
			end
		end
	end

	local pinnedItemPlanner = createPinnedItemPlanner(lastValue, {
		isItemStickyKey = isItemStickyHeader,
		pinnedStartItem = (if FFlagViewRecyclerReact084 then plannerItem else keyOnly)(pinnedStartItem),
		pinnedEndItem = (if FFlagViewRecyclerReact084 then plannerItem else keyOnly)(pinnedEndItem),
	})

	if FFlagViewRecyclerReact084 then
		local contentInsets = pinnedItemPlanner.getContentInsets()
		viewport.setInsets(contentInsets.start, contentInsets.finish)
	end
	local dataPrefetchController = DataPrefetchController(dataPrefetch)
	local scrollAnchor = ScrollAnchor({
		viewport = viewport,
		getItemSequence = function()
			return lastValue
		end,
		isLaidOut = if FFlagViewRecyclerReact084 then isLaidOut elseif FFlagViewRecyclerReact08 then isLaidOut else nil,

		config = if FFlagViewRecyclerReact084 then anchorConfig(data)
			elseif FFlagViewRecyclerReact08 then anchorConfig(data)
			else nil,

		shouldPreserveUserPosition = if FFlagViewRecyclerReact084 then nil
			elseif FFlagViewRecyclerReact08 then nil
			else function()
				return preserveScrollPositionOnChange
			end,
	})

	local paginationEdges, prepareDesiredAssignment
	local scrollPolicy
	if FFlagViewRecyclerReact084 then
		paginationEdges = PaginationEdges.create(paginationConfig(data))
		prepareDesiredAssignment = data.prepareDesiredAssignment
	else
		paginationEdges = nil
		prepareDesiredAssignment = nil
		scrollPolicy = nil
		if FFlagViewRecyclerReact08 then
			paginationEdges = PaginationEdges.create(paginationConfig(data))
			prepareDesiredAssignment = data.prepareDesiredAssignment
		else
			scrollPolicy = ScrollPolicy(policyConfig(data))
		end
	end
	local listRows = ListRows({
		slotBinder = SlotBinder({
			recyclingScope = data.recyclingScope,
			name = FFlagViewRecyclerReact084 and "Virtualizer" or FFlagViewRecyclerReact08 and "Virtualizer" or nil,

			prepareDesiredAssignment = if FFlagViewRecyclerReact084
				then (if prepareDesiredAssignment ~= nil then function(p)
					return prepareDesiredAssignment({ key = p.key, value = p.value })
				end else nil)
				elseif FFlagViewRecyclerReact08 then (if prepareDesiredAssignment ~= nil then function(p)
					return prepareDesiredAssignment({ key = p.key, value = p.value })
				end else nil)
				else data.prepareDesiredAssignment,
		}),
		getItemViewType = data.getItemViewType,
		isReadyOnAssignment = if FFlagViewRecyclerReact084 then data.isReadyOnAssignment else nil,
		getPinnedItem = function(p)
			return if p == PlacementTypes.PinnedPosition.Start then pinnedStartItem else pinnedEndItem
		end,
	})

	if not FFlagViewRecyclerReact084 and not FFlagViewRecyclerReact08 then
		flag2 = false
	end

	local currentActiveMutation = true
	local flag3 = false
	local flag4 = false
	local fn
	local record

	local result, v2, findMotionIndex, resolveMotionTarget, stopMotion
	if FFlagViewRecyclerReact084 then
		result = nil
		v2 = nil

		function findMotionIndex(state)
			local indexHint = state.indexHint
			if lastValue.getItemCount() >= indexHint and lastValue.getItemKey(indexHint) == state.key then
				return indexHint
			end
			for i = 1, lastValue.getItemCount() do
				if lastValue.getItemKey(i) == state.key then
					state.indexHint = i
					return i
				end
			end
			return nil
		end

		function resolveMotionTarget()
			local state = v2
			if state == nil then
				return nil
			elseif state.kind == "index" then
				local motionIndex = findMotionIndex(state)
				return if motionIndex ~= nil then viewport.offsetForItem(motionIndex, state.alignment) else nil
			elseif state.kind == "edge" then
				if state.edge == ScrollAlignment.Start then
					return 0
				end
				return (viewport.clamp(viewport.getContentLength() - viewport.getLength()))
			end
			return viewport.clamp(state.offset)
		end

		function stopMotion()
			if result ~= nil then
				result = nil
				v2 = nil
				scrollAnchor.endMotion()
			end
		end
	end

	local function addDiagnostic(state, diagnostic) -- 6 equivalent calls inferred from this helper
		if table.isfrozen(state.diagnostics) then
			state.diagnostics = {}
		end
		table.insert(state.diagnostics, diagnostic)
	end

	local function applyCorrection(state, preserve)
		if preserve == nil then
			return
		end
		local scrollOffset = viewport.getScrollOffset()
		viewport.setScrollOffset(scrollOffset + preserve.delta)
		local delta = viewport.getScrollOffset() - scrollOffset
		state.scrollCorrection += delta
		state.scrollPositionChanged = true
		state.scrollPositionFollowsCorrection = true
		if data.diagnostics ~= nil then
			addDiagnostic(state, { -- inferred equivalent call
				kind = Diagnostics.EventKind.ScrollCorrection,
				source = preserve.source,
				delta = delta,
			})
		end
	end

	local function moveScrollPosition(state) -- 11 equivalent calls inferred from this helper
		state.scrollPositionChanged = true
		state.scrollPositionFollowsCorrection = false
	end
	local moveTo
	local applyPolicyTarget
	if FFlagViewRecyclerReact084 then
		function moveTo(state, p: number)
			local scrollOffset = viewport.getScrollOffset()
			local viewport2 = viewport.scrollTo(p)
			scrollAnchor.setViewport(viewport2)
			if viewport2 ~= scrollOffset then
				moveScrollPosition(state) -- inferred equivalent call
			end
		end
	else
		moveTo = nil
		applyPolicyTarget = nil
		if FFlagViewRecyclerReact08 then
			function moveTo(state, p: number)
				local scrollOffset = viewport.getScrollOffset()
				local viewport2 = viewport.scrollTo(p)
				scrollAnchor.setViewport(viewport2)
				if viewport2 ~= scrollOffset then
					moveScrollPosition(state) -- inferred equivalent call
				end
			end
		else
			function applyPolicyTarget(state, p: number?)
				if p == nil or not scrollAnchor.allowsPolicyOffset() then
					return
				end
				local scrollOffset = viewport.getScrollOffset()
				if viewport.scrollTo(p) ~= scrollOffset then
					moveScrollPosition(state) -- inferred equivalent call
				end
			end
		end
	end

	local function readKeys()
		local itemCount = lastValue.getItemCount()
		local itemKeys = table.create(itemCount)
		for i = 1, itemCount do
			itemKeys[i] = lastValue.getItemKey(i)
		end
		return itemKeys
	end

	local resolveItemEstimates
	if FFlagViewRecyclerReact084 then
		function resolveItemEstimates()
			local resolveItemEstimates2 = layout.resolveItemEstimates
			return resolveItemEstimates2 ~= nil and resolveItemEstimates2(lastValue.getItem)
		end
	end

	local function resetLayout(keys) -- 3 equivalent calls inferred from this helper
		layout.applyDataSourceChange({ type = DataSourceChangeType.Reset, keys = keys })

		if FFlagViewRecyclerReact084 then
			resolveItemEstimates()
		end
		viewport.refresh()
	end

	local function unsubscribe() -- 2 equivalent calls inferred from this helper
		if fn ~= nil then
			fn()
			fn = nil
		end
	end

	local v3 = ({})

	local function beginTransaction()
		if FFlagViewRecyclerReact084 or FFlagViewRecyclerReact08 then
			v3.settlesScroll = true
		else
			v3.policyEligible = true
		end

		v3.dataChange = nil

		if not FFlagViewRecyclerReact084 and not FFlagViewRecyclerReact08 then
			v3.before = nil
		end

		v3.replaced = false
		v3.viewportChanged = false
		v3.scrollMoved = false

		if FFlagViewRecyclerReact084 or FFlagViewRecyclerReact08 then
			v3.keptDistanceFromEnd = nil
		end

		v3.contentLengthBefore = viewport.getContentLength()
		v3.scrollCorrection = 0
		v3.scrollPositionChanged = false
		v3.scrollPositionFollowsCorrection = false

		if FFlagViewRecyclerReact084 then
			v3.animatedScrollTarget = nil
		end
		v3.contentLengthChanged = false
		v3.startReached = false
		v3.endReached = false
		v3.entered = v
		v3.updated = v
		v3.departed = v
		v3.dataPrefetchRequests = v
		v3.diagnostics = v
		return v3
	end

	local function checkEdges(state, flag: boolean)
		local v, v4

		if FFlagViewRecyclerReact084 then
			if not paginationEdges.isEnabled() or not isLaidOut() then
				return
			end
			v, v4 = paginationEdges.check(viewport.scrollState(), flag)
		elseif FFlagViewRecyclerReact08 then
			if not paginationEdges.isEnabled() or not isLaidOut() then
				return
			end
			v, v4 = paginationEdges.check(viewport.scrollState(), flag)
		else
			v, v4 = scrollPolicy.checkEdges(viewport.scrollState(), lastValue.getItemCount(), flag)
		end

		state.startReached = state.startReached or v
		state.endReached = state.endReached or v4
	end

	local moveSettled, settleScroll
	local settlePolicy
	if FFlagViewRecyclerReact084 then
		function moveSettled(p: number)
			moveTo(v3, p)
		end

		function settleScroll(state)
			state.contentLengthChanged = viewport.getContentLength() ~= state.contentLengthBefore
			scrollAnchor.settle(state, moveSettled)
			local dataChange = state.dataChange
			checkEdges(state, dataChange ~= nil and PaginationEdges.hasStructuralChange(dataChange))
		end
	else
		settleScroll = nil
		settlePolicy = nil
		if FFlagViewRecyclerReact08 then
			function moveSettled(p: number)
				moveTo(v3, p)
			end

			function settleScroll(state)
				state.contentLengthChanged = viewport.getContentLength() ~= state.contentLengthBefore
				scrollAnchor.settle(state, moveSettled)
				local dataChange = state.dataChange
				checkEdges(state, dataChange ~= nil and PaginationEdges.hasStructuralChange(dataChange))
			end
		else
			local function policyContext()
				return {
					itemCount = lastValue.getItemCount(),
					scrollState = viewport.scrollState(),
					getScrollOffsetForItem = viewport.offsetForItem,
				}
			end

			function settlePolicy(state)
				if viewport.getContentLength() ~= state.contentLengthBefore then
					state.contentLengthChanged = true
					applyPolicyTarget(state, scrollPolicy.contentLengthChanged(viewport.scrollState()))
				end
				local dataChange = state.dataChange
				if dataChange ~= nil then
					applyPolicyTarget(state, scrollPolicy.dataChanged(policyContext(), state.before))
					checkEdges(state, PaginationEdges.hasStructuralChange(dataChange))
					return
				end
				if state.replaced then
					applyPolicyTarget(state, scrollPolicy.dataReplaced(policyContext()))
					scrollPolicy.observe(viewport.scrollState())
				end
				if state.viewportChanged then
					applyPolicyTarget(state, scrollPolicy.viewportChanged(policyContext()))
					scrollPolicy.observe(viewport.scrollState())
				elseif state.scrollMoved then
					scrollPolicy.observe(viewport.scrollState())
				end
				if scrollPolicy.reachesEdges() then
					checkEdges(state, false)
				end
			end
		end
	end

	local v4 = ({})
	local v5 = {}

	local function settle(state)
		viewport.refresh()

		if if FFlagViewRecyclerReact084 then state.settlesScroll elseif FFlagViewRecyclerReact08 then state.settlesScroll else state.policyEligible then
			if FFlagViewRecyclerReact084 or FFlagViewRecyclerReact08 then
				settleScroll(state)
			else
				settlePolicy(state)
			end
		end

		local success, result = viewport.updateRanges()
		if data.diagnostics ~= nil then
			if success then
				local visibleRange = viewport.getVisibleRange()
				addDiagnostic(state, { -- inferred equivalent call
					kind = Diagnostics.EventKind.RangeChanged,
					rangeKind = Diagnostics.RangeKind.Visible,
					firstIndex = visibleRange.firstIndex,
					lastIndex = visibleRange.lastIndex,
				})
			end
			if result then
				local mountedRange = viewport.getMountedRange()
				addDiagnostic(state, { -- inferred equivalent call
					kind = Diagnostics.EventKind.RangeChanged,
					rangeKind = Diagnostics.RangeKind.Rendered,
					firstIndex = mountedRange.firstIndex,
					lastIndex = mountedRange.lastIndex,
				})
			end
		end

		if flag3 then
			return
		end
		if currentActiveMutation then
			local scrollOffset = viewport.getScrollOffset()
			local contentStartOffset = viewport.getContentStartOffset()
			v4.dataSource = lastValue
			v4.layout = layout
			v4.mountedRange = viewport.getMountedRange()

			if FFlagViewRecyclerReact084 then
				v4.visibleRange = viewport.getVisibleRange()
			end
			v4.scrollOffset = scrollOffset
			v4.contentStartOffset = contentStartOffset
			if flag then
				v4.plan = pinnedItemPlanner.update({
					itemSequence = lastValue,
					layout = layout,
					scrollOffset = scrollOffset,
					viewportLength = viewport.getLength(),
					contentStartOffset = contentStartOffset,
				})
			else
				v4.plan = nil
			end

			local v, diagnostic = listRows.apply(v4)
			if v ~= nil then
				state.entered = v.entered
				state.updated = v.updated
				state.departed = v.departed
			end
			if diagnostic ~= nil then
				addDiagnostic(state, diagnostic) -- inferred equivalent call
			end
		elseif listRows.isApplied() then
			state.departed = listRows.release()
		end
		v5.itemSequence = lastValue
		v5.mountedRange = viewport.getMountedRange()
		v5.options = dataPrefetch
		state.dataPrefetchRequests = dataPrefetchController.reconcile(v5)
	end

	local function frozen(p) -- 4 equivalent calls inferred from this helper
		return if table.isfrozen(p) then p else table.freeze(p)
	end

	local function makeRecord(data)
		local currentRecord = record
		return table.freeze({
			mountedViews = listRows.getMountedViews(),
			entered = frozen(data.entered), -- inferred equivalent call
			updated = frozen(data.updated), -- inferred equivalent call
			departed = frozen(data.departed), -- inferred equivalent call
			visibleRange = viewport.getVisibleRange(),
			mountedRange = viewport.getMountedRange(),
			scrollState = viewport.scrollState(if currentRecord ~= nil then currentRecord.scrollState else nil),
			contentStartOffset = viewport.getContentStartOffset(),
			contentLength = viewport.getContentLength(),
			requiresItemMeasurement = layout.requiresItemMeasurement(),
			scrollCorrection = data.scrollCorrection,
			scrollPositionChanged = data.scrollPositionChanged,
			scrollPositionFollowsCorrection = data.scrollPositionFollowsCorrection,
			scrollAnchor = scrollAnchor.getAnchoredItem(),
			animatedScrollTarget = if FFlagViewRecyclerReact084 then data.animatedScrollTarget else nil,
			contentLengthChanged = data.contentLengthChanged,
			startReached = data.startReached,
			endReached = data.endReached,
			dataPrefetchRequests = data.dataPrefetchRequests,
			diagnostics = frozen(data.diagnostics), -- inferred equivalent call
		})
	end

	local mutateAndSettle, transact

	if FFlagViewRecyclerReact084 then
		function mutateAndSettle(callback, state, p, p2, p3)
			callback(state, p, p2, p3)
			if result ~= nil and resolveMotionTarget() == nil then
				stopMotion()
			end
			settle(state)
			if result ~= nil then
				state.animatedScrollTarget = resolveMotionTarget()
			end
		end

		function transact(callback, p, p2, p3)
			assert(not flag4, "Virtualizer: cannot mutate during a transaction")
			assert(not flag3, "Virtualizer: cannot dispatch after destruction")
			flag4 = true
			local data2 = beginTransaction()
			local success, result = pcall(mutateAndSettle, callback, data2, p, p2, p3)
			flag4 = false
			if not success then
				error(result, 0)
			end
			local previousRecord = record
			local record2 = makeRecord(data2)
			record = record2
			if data.diagnostics ~= nil then
				for _, diagnostic in record2.diagnostics do
					data.diagnostics(diagnostic)
				end
			end
			if data.onTransaction ~= nil then
				data.onTransaction(previousRecord, record2)
			end
			return record2
		end
	else
		function mutateAndSettle(callback, state, p, p2)
			callback(state, p, p2)
			settle(state)
		end

		function transact(callback, p, p2)
			assert(not flag4, "Virtualizer: cannot mutate during a transaction")
			assert(not flag3, "Virtualizer: cannot dispatch after destruction")
			flag4 = true
			local data2 = beginTransaction()
			local success, result = pcall(mutateAndSettle, callback, data2, p, p2)
			flag4 = false
			if not success then
				error(result, 0)
			end
			local previousRecord = record
			local record2 = makeRecord(data2)
			record = record2
			if data.diagnostics ~= nil then
				for _, diagnostic in record2.diagnostics do
					data.diagnostics(diagnostic)
				end
			end
			if data.onTransaction ~= nil then
				data.onTransaction(previousRecord, record2)
			end
			return record2
		end
	end

	local function applyDataChange(state, p)
		if not FFlagViewRecyclerReact084 and not FFlagViewRecyclerReact08 then
			state.before = viewport.scrollState()
		end

		state.dataChange = p
		listRows.noteDataChange(p)
		local v = false
		applyCorrection(
			state,
			scrollAnchor.preserve({
				source = Diagnostics.ScrollCorrectionSource.Data,
				dataSourceChange = p,
			}, function()
				for _, change in p.changes do
					v = layout.applyDataSourceChange(change) or v
				end

				if FFlagViewRecyclerReact084 then
					v = resolveItemEstimates() or v
				end
				pinnedItemPlanner.applyDataSourceChange(p)
				viewport.refresh()
			end)
		)
		if v then
			listRows.invalidateLayout()
		end
	end

	local function fn2(p)
		transact(applyDataChange, p)
	end

	local function fn3()
		if fn == nil and flag2 and not flag3 then
			fn = lastValue.subscribe(fn2)
		end
	end

	local function replaceDataSource(p) -- 2 equivalent calls inferred from this helper
		if p ~= lastValue then
			unsubscribe() -- inferred equivalent call
			lastValue = p
		end
		pinnedItemPlanner.setItemSequence(lastValue)
	end

	local function replaceLayout(layout2) -- 2 equivalent calls inferred from this helper
		layout = layout2
		viewport.setLayout(layout2)
		local crossAxisLength = viewport.getCrossAxisLength()
		if crossAxisLength > 0 then
			layout2.setViewportCrossAxisLength(crossAxisLength)
		end
		listRows.invalidateLayout()
	end

	local function resetData()
		if FFlagViewRecyclerReact084 or FFlagViewRecyclerReact08 then
			scrollAnchor.dataSourceReplaced()
		else
			scrollAnchor.reset()
		end

		resetLayout(readKeys()) -- inferred equivalent call
		listRows.invalidateKeys()
		listRows.invalidatePayloads()
		fn3()
	end

	local function submitMeasurements(state, p)
		local ok, v = listRows.validate(p)
		if #ok > 0 and data.diagnostics ~= nil then
			addDiagnostic(state, { -- inferred equivalent call
				kind = Diagnostics.EventKind.MeasurementsProcessingStarted,
				submitted = #ok,
				boundaryDropped = v,
			})
		end
		local accepted = 0
		local v6 = false
		local v7
		local state2 = {
			source = Diagnostics.ScrollCorrectionSource.Measurement,
			preserveStartAnchor = true,
			startInsetDelta = 0,
		}
		local start = pinnedItemPlanner.getContentInsets().start
		applyCorrection(
			state,
			scrollAnchor.preserve(state2, function()
				for _, v8 in ok do
					local itemIndex = v8.index
					if itemIndex ~= nil then
						local result = layout.updateItemMeasurement({
							itemIndex = itemIndex,
							itemKey = v8.key,
							length = v8.length,
						})
						if result.accepted then
							accepted += 1
						else
							v += 1
						end
						v6 = v6 or result.geometryChanged
					elseif v8.pinnedPosition ~= nil then
						local v9
						local v10
						if FFlagViewRecyclerReact084 then
							v9, v10 = pinnedItemPlanner.updatePinnedMeasurement(
								v8.pinnedPosition,
								v8.key,
								v8.pinnedRevision,
								v8.length
							)
						else
							v9 = pinnedItemPlanner.updatePinnedMeasurement(
								v8.pinnedPosition,
								v8.key,
								v8.pinnedRevision,
								v8.length
							)
						end
						if if FFlagViewRecyclerReact084 then v10 else v9 == nil then
							if FFlagViewRecyclerReact084 then
								accepted += 1
							else
								v += 1
							end
						elseif FFlagViewRecyclerReact084 then
							v += 1
						else
							accepted += 1
							v7 = v9
						end

						if FFlagViewRecyclerReact084 and v9 ~= nil then
							v7 = v9
						end
					else
						v += 1
					end
				end
				if v7 ~= nil then
					state2.startInsetDelta = v7.start - start
					viewport.setInsets(v7.start, v7.finish)
					v6 = true
				end
				viewport.refresh()
			end)
		)
		if data.diagnostics ~= nil and #ok > 0 then
			addDiagnostic(state, { -- inferred equivalent call
				kind = Diagnostics.EventKind.MeasurementsProcessed,
				accepted = accepted,
				dropped = v,
			})
		end
		if v6 then
			listRows.invalidateLayout()
		end
	end

	local setPolicy = if FFlagViewRecyclerReact084
		then function(state, data)
			DataPrefetch.resolve(data.dataPrefetch)
			local pinnedItems = data.pinnedItems
			viewport.setOverscan(data.overscan)
			viewport.setContentAlignment(data.contentAlignment)
			viewport.setEndThreshold(data.endThreshold)
			dataPrefetch = data.dataPrefetch
			scrollAnchor.configure(anchorConfig(data))
			paginationEdges.configure(paginationConfig(data))
			local contentInsets = pinnedItemPlanner.getContentInsets()

			pinnedItemPlanner.setOptions({
				isItemStickyKey = pinnedItems.isItemStickyHeader,
				pinnedStartItem = plannerItem(pinnedItems.pinnedStartItem),
				pinnedEndItem = plannerItem(pinnedItems.pinnedEndItem),
			})
			isItemStickyHeader = pinnedItems.isItemStickyHeader
			pinnedStartItem = pinnedItems.pinnedStartItem
			pinnedEndItem = pinnedItems.pinnedEndItem
			flag = isItemStickyHeader ~= nil or pinnedStartItem ~= nil or pinnedEndItem ~= nil
			local contentInsets2 = pinnedItemPlanner.getContentInsets()
			if contentInsets2.start ~= contentInsets.start or contentInsets2.finish ~= contentInsets.finish then
				applyCorrection(
					state,
					scrollAnchor.preserve({
						source = Diagnostics.ScrollCorrectionSource.Policy,
						preserveStartAnchor = true,
						startInsetDelta = contentInsets2.start - contentInsets.start,
					}, function()
						viewport.setInsets(contentInsets2.start, contentInsets2.finish)
					end)
				)
			end
		end
		else function(data)
			DataPrefetch.resolve(data.dataPrefetch)
			local pinnedItems = data.pinnedItems
			viewport.setOverscan(data.overscan)
			viewport.setContentAlignment(data.contentAlignment)
			viewport.setEndThreshold(data.endThreshold)

			if not FFlagViewRecyclerReact08 then
				preserveScrollPositionOnChange = data.preserveScrollPositionOnChange ~= false
			end
			dataPrefetch = data.dataPrefetch
			isItemStickyHeader = pinnedItems.isItemStickyHeader
			pinnedStartItem = pinnedItems.pinnedStartItem
			pinnedEndItem = pinnedItems.pinnedEndItem

			if pinnedItemPlanner.setOptions({
				isItemStickyKey = isItemStickyHeader,
				pinnedStartItem = keyOnly(pinnedStartItem),
				pinnedEndItem = keyOnly(pinnedEndItem),
			}) then
				local contentInsets = pinnedItemPlanner.getContentInsets()
				viewport.setInsets(contentInsets.start, contentInsets.finish)
			end
			flag = isItemStickyHeader ~= nil or pinnedStartItem ~= nil or pinnedEndItem ~= nil

			if FFlagViewRecyclerReact08 then
				scrollAnchor.configure(anchorConfig(data))
				paginationEdges.configure(paginationConfig(data))
			else
				scrollPolicy.configure(policyConfig(data))
			end
		end

	local function setActiveMutation(state, activeMutation: boolean)
		if FFlagViewRecyclerReact084 or FFlagViewRecyclerReact08 then
			state.settlesScroll = false
		else
			state.policyEligible = false
		end

		if activeMutation and not currentActiveMutation then
			listRows.invalidatePayloads()
		end
		currentActiveMutation = activeMutation
	end

	local setScrollOffsetMutation
	if not FFlagViewRecyclerReact084 then
		setScrollOffsetMutation = nil
		if not FFlagViewRecyclerReact08 then
			function setScrollOffsetMutation(_, scrollOffsetMutation: number)
				if viewport.setScrollOffset(scrollOffsetMutation) then
					scrollAnchor.setViewport(scrollOffsetMutation)
				end
			end
		end
	end

	local function observeScrollOffsetMutation(p, p2)
		if FFlagViewRecyclerReact084 and p2.kind == ScrollObservationKind.User then
			stopMotion()
		end

		local result = viewport.setScrollOffset(p2.offset)
		if p2.kind == ScrollObservationKind.Programmatic then
			scrollAnchor.observeHost(p2.offset)
		elseif result then
			scrollAnchor.setViewport(p2.offset)
		end
		if p2.kind == ScrollObservationKind.User then
			p.scrollMoved = true
		end
	end
	local finishProgrammaticScroll
	local animate
	local scrollToIndexMutation, scrollToOffsetMutation

	if FFlagViewRecyclerReact084 then
		function finishProgrammaticScroll(state, p)
			scrollAnchor.scrolledProgrammatically(p)
			moveScrollPosition(state) -- inferred equivalent call
			if p == nil then
				state.scrollMoved = true
			end
		end

		function animate(p, p2): boolean
			if p == nil or p.animated ~= true then
				return false
			end
			ScrollMotion.validate(p, "Virtualizer")
			local velocity = if result == nil then 0 else result.velocity
			stopMotion()
			if not isLaidOut() then
				return false
			end
			v2 = p2
			local motionTarget = resolveMotionTarget()
			local scrollOffset = viewport.getScrollOffset()
			if motionTarget == nil or ScrollMotion.isAtRest(scrollOffset, motionTarget, velocity) then
				v2 = nil
				return false
			end
			result = ScrollMotion.start(
				scrollOffset,
				motionTarget,
				viewport.getLength(),
				velocity,
				ScrollMotion.resolve(p)
			)
			scrollAnchor.beginMotion()
			return true
		end

		function scrollToIndexMutation(p, value: number, alignment, p2)
			local itemCount = lastValue.getItemCount()
			if itemCount > 0 then
				local indexHint = math.clamp(value, 1, itemCount)

				local v = {
					kind = "index",
					key = lastValue.getItemKey(indexHint),
					indexHint = indexHint,
					alignment = alignment,
				}
				if animate(p2, v) then
					return
				end
			end
			stopMotion()
			moveTo(p, viewport.offsetForItem(value, alignment))
			scrollAnchor.setItemTarget(value, alignment)
			finishProgrammaticScroll(p, nil)
		end

		function scrollToOffsetMutation(p, offset: number, p2)
			if animate(p2, { kind = "offset", offset = offset }) then
				return
			end
			stopMotion()
			moveTo(p, offset)
			finishProgrammaticScroll(p, nil)
		end
	else
		finishProgrammaticScroll = nil
		if FFlagViewRecyclerReact08 then
			function finishProgrammaticScroll(state, p)
				scrollAnchor.scrolledProgrammatically(p)
				moveScrollPosition(state) -- inferred equivalent call
				if p == nil then
					state.scrollMoved = true
				end
			end
		end

		function scrollToIndexMutation(state, p: number, p2)
			if FFlagViewRecyclerReact08 then
				moveTo(state, viewport.offsetForItem(p, p2))
			end
			scrollAnchor.setItemTarget(p, p2)

			if FFlagViewRecyclerReact08 then
				finishProgrammaticScroll(state, nil)
			else
				viewport.scrollTo(viewport.offsetForItem(p, p2))
				moveScrollPosition(state) -- inferred equivalent call
				state.scrollMoved = true
			end
		end

		function scrollToOffsetMutation(state, p: number)
			if FFlagViewRecyclerReact08 then
				moveTo(state, p)
				finishProgrammaticScroll(state, nil)
			else
				scrollAnchor.setViewport(viewport.scrollTo(p))
				moveScrollPosition(state) -- inferred equivalent call
				state.scrollMoved = true
			end
		end
	end

	local function scrollByMutation(state, value: number)
		if FFlagViewRecyclerReact084 then
			assert(math.abs(value) < math.huge, "Virtualizer: scroll delta must be finite")
			stopMotion()
			moveTo(state, viewport.getScrollOffset() + value)
			finishProgrammaticScroll(state, nil)
		elseif FFlagViewRecyclerReact08 then
			assert(math.abs(value) < math.huge, "Virtualizer: scroll delta must be finite")
			moveTo(state, viewport.getScrollOffset() + value)
			finishProgrammaticScroll(state, nil)
		else
			scrollAnchor.setViewport(viewport.scrollBy(value))
			moveScrollPosition(state) -- inferred equivalent call
			state.scrollMoved = true
		end
	end
	local scrollToEdgeMutation
	local stepAnimatedScrollMutation
	if FFlagViewRecyclerReact084 then
		function scrollToEdgeMutation(p, edge, p2)
			if animate(p2, { kind = "edge", edge = edge }) then
				return
			end
			stopMotion()
			moveTo(
				p,
				if edge == ScrollAlignment.Start then 0 else viewport.getContentLength() - viewport.getLength()
			)
			finishProgrammaticScroll(p, edge)
		end

		local function landMotion(p)
			local state = v2
			stopMotion()
			if state.kind == "index" then
				local motionIndex = findMotionIndex(state)
				if motionIndex ~= nil then
					scrollToIndexMutation(p, motionIndex, state.alignment, nil)
				end
			elseif state.kind == "edge" then
				scrollToEdgeMutation(p, state.edge, nil)
			else
				scrollToOffsetMutation(p, state.offset, nil)
			end
		end

		function stepAnimatedScrollMutation(p, p2: number)
			local v = result
			local motionTarget = resolveMotionTarget()
			if motionTarget == nil then
				stopMotion()
				return
			end
			if not isLaidOut() then
				landMotion(p)
				return
			end

			local v6, v7 = ScrollMotion.step(v, viewport.getScrollOffset(), motionTarget, viewport.getLength(), p2)
			if v7 then
				landMotion(p)
			else
				moveTo(p, v6)
			end
		end
	else
		function scrollToEdgeMutation(state, p)
			if FFlagViewRecyclerReact08 then
				moveTo(
					state,
					if p == ScrollAlignment.Start then 0 else viewport.getContentLength() - viewport.getLength()
				)
				finishProgrammaticScroll(state, p)
			else
				scrollAnchor.setViewport(
					viewport.scrollTo(
						AutoScroll.getTargetOffset(p, viewport.getContentLength(), viewport.getLength())
					)
				)
				scrollPolicy.pin(p)
				moveScrollPosition(state) -- inferred equivalent call
			end
		end
	end

	local function setViewportSizeMutation(state, p: number, viewportCrossAxisLength: number)
		local length = viewport.getLength()
		local difference = viewport.getContentLength() - length - viewport.getScrollOffset()
		if viewport.setSize(p, viewportCrossAxisLength) then
			if layout.setViewportCrossAxisLength(viewportCrossAxisLength) then
				listRows.invalidateLayout()
			end

			local v
			if FFlagViewRecyclerReact084 then
				v = length > 0
			elseif FFlagViewRecyclerReact08 then
				v = length > 0
			else
				v = length > 0 and p ~= length
			end
			if v then
				local v6
				if FFlagViewRecyclerReact084 then
					v6 = p ~= length
				elseif FFlagViewRecyclerReact08 then
					v6 = p ~= length
				else
					v6 = viewport.getContentAlignment() == ScrollAlignment.End
				end
				if
					v6
					and (if FFlagViewRecyclerReact084 then viewport.getContentAlignment() == ScrollAlignment.End elseif FFlagViewRecyclerReact08 then viewport.getContentAlignment() == ScrollAlignment.End else scrollAnchor.allowsPolicyOffset())
				then
					if FFlagViewRecyclerReact084 or FFlagViewRecyclerReact08 then
						state.keptDistanceFromEnd = math.max(0, difference)
					else
						viewport.refresh()
						local scrollOffset = viewport.getScrollOffset()
						local viewport2 = viewport.scrollTo(
							viewport.getContentLength() - p - math.max(0, difference)
						)
						if viewport2 ~= scrollOffset then
							scrollAnchor.setViewport(viewport2)
							moveScrollPosition(state) -- inferred equivalent call
						end
					end
				end
			end
		end

		state.viewportChanged = true
	end

	record = makeRecord(beginTransaction())

	return {
		activate = function()
			return transact(function(p)
				if not flag2 then
					flag2 = true
					local keys = readKeys()
					resetLayout(keys) -- inferred equivalent call
					pinnedItemPlanner.applyDataSourceChange({
						changes = { { type = DataSourceChangeType.Reset, keys = keys } },
						previousItemCount = #keys,
						itemCount = #keys,
					})
					listRows.invalidateKeys()
					fn3()
				end
				p.viewportChanged = true
			end)
		end,
		setActive = function(active)
			return transact(setActiveMutation, active)
		end,
		observeScrollOffset = function(p)
			return transact(observeScrollOffsetMutation, p)
		end,
		scrollToIndex = if FFlagViewRecyclerReact084
			then function(p, p2, p3)
				return transact(scrollToIndexMutation, p, p2, p3)
			end
			else function(a, b)
				return transact(scrollToIndexMutation, a, b)
			end,
		scrollToOffset = if FFlagViewRecyclerReact084
			then function(a, b)
				return transact(scrollToOffsetMutation, a, b)
			end
			else function(p)
				return transact(scrollToOffsetMutation, p)
			end,
		scrollToStart = if FFlagViewRecyclerReact084
			then function(p)
				return transact(scrollToEdgeMutation, ScrollAlignment.Start, p)
			end
			else function()
				return transact(
					scrollToEdgeMutation,
					(if FFlagViewRecyclerReact08 then ScrollAlignment else AutoScrollTarget).Start
				)
			end,
		scrollToEnd = if FFlagViewRecyclerReact084
			then function(p)
				return transact(scrollToEdgeMutation, ScrollAlignment.End, p)
			end
			else function()
				return transact(
					scrollToEdgeMutation,
					(if FFlagViewRecyclerReact08 then ScrollAlignment else AutoScrollTarget).End
				)
			end,
		scrollBy = function(p)
			return transact(scrollByMutation, p)
		end,
		stepAnimatedScroll = if FFlagViewRecyclerReact084
			then function(p)
				if result == nil then
					return record
				end
				return transact(stepAnimatedScrollMutation, p)
			end
			else nil,

		stopAnimatedScroll = if FFlagViewRecyclerReact084
			then function()
				if result == nil then
					return record
				end
				return transact(function()
					stopMotion()
				end)
			end
			else nil,

		restoreScrollAnchorSnapshot = function(p)
			return transact(function(state)
				if FFlagViewRecyclerReact084 then
					stopMotion()
					moveTo(state, scrollAnchor.snapshotOffset(p))
					scrollAnchor.restore(p, viewport.getScrollOffset())
					finishProgrammaticScroll(state, nil)
				elseif FFlagViewRecyclerReact08 then
					moveTo(state, scrollAnchor.snapshotOffset(p))
					scrollAnchor.restore(p, viewport.getScrollOffset())
					finishProgrammaticScroll(state, nil)
				else
					scrollAnchor.restore(p, viewport.scrollTo(scrollAnchor.snapshotOffset(p)))
					moveScrollPosition(state) -- inferred equivalent call
					state.scrollMoved = true
				end
			end)
		end,
		setViewportSize = function(a, b)
			return transact(setViewportSizeMutation, a, b)
		end,
		setPolicy = function(policy)
			if FFlagViewRecyclerReact084 then
				return transact(setPolicy, policy)
			end
			return transact(function()
				setPolicy(policy)
			end)
		end,

		setDataSource = function(dataSource)
			return transact(function(p)
				if FFlagViewRecyclerReact084 then
					stopMotion()
				end
				replaceDataSource(dataSource) -- inferred equivalent call
				resetData()
				p.replaced = true
			end)
		end,
		setLayout = function(layout)
			return transact(function()
				if FFlagViewRecyclerReact084 then
					stopMotion()
				end
				replaceLayout(layout) -- inferred equivalent call
				scrollAnchor.reset()
				resetLayout(readKeys()) -- inferred equivalent call
			end)
		end,
		setDataSourceAndLayout = function(p, layout)
			return transact(function(p2)
				if FFlagViewRecyclerReact084 then
					stopMotion()
				end
				replaceDataSource(p) -- inferred equivalent call
				replaceLayout(layout) -- inferred equivalent call
				resetData()
				p2.replaced = true
			end)
		end,
		refresh = function()
			return transact(function()
				listRows.invalidateKeys()
				listRows.invalidatePayloads()
			end)
		end,
		submitMeasurements = function(p)
			return transact(submitMeasurements, p)
		end,
		getCurrent = function()
			return record
		end,
		getItemLayout = function(firstIndex)
			return layout.getItemLayout(firstIndex)
		end,
		getScrollOffsetForItem = function(a, b)
			return viewport.offsetForItem(a, b)
		end,
		captureScrollAnchorSnapshot = function()
			local currentRecord = record
			local visibleRange = currentRecord.visibleRange
			local scrollOffset = currentRecord.scrollState.scrollOffset
			if visibleRange.firstIndex <= visibleRange.lastIndex then
				local firstIndex = visibleRange.firstIndex
				return {
					anchorKey = lastValue.getItemKey(firstIndex),
					anchorIndex = firstIndex,
					offsetWithinItem = scrollOffset
						- currentRecord.contentStartOffset
						- layout.getItemLayout(firstIndex).startOffset,
					fallbackScrollOffset = scrollOffset,
				}
			end
			return {
				anchorKey = nil,
				anchorIndex = nil,
				offsetWithinItem = 0,
				fallbackScrollOffset = scrollOffset,
			}
		end,
		destroy = function()
			if flag3 then
				return
			end
			transact(function(state)
				if FFlagViewRecyclerReact084 then
					state.settlesScroll = false
					stopMotion()
				elseif FFlagViewRecyclerReact08 then
					state.settlesScroll = false
				else
					state.policyEligible = false
				end
				unsubscribe() -- inferred equivalent call

				state.departed = listRows.release()
				listRows.destroy()
				dataPrefetchController.destroy()
				pinnedItemPlanner.destroy()
				flag3 = true
			end)
		end,

		setScrollOffset = if FFlagViewRecyclerReact084 then nil
			elseif FFlagViewRecyclerReact08 then nil
			else function(p)
				return transact(setScrollOffsetMutation, p)
			end,
	}
end

return createVirtualizer