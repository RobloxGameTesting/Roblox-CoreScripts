local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecycler").Flags).FFlagViewRecyclerReact084
local FFlagViewRecyclerReact085 = require(script:FindFirstAncestor("ViewRecycler").Flags).FFlagViewRecyclerReact085
local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local DataSource = require(ViewRecycler.Core.DataSource)
local DataSourceChangeType = require(ViewRecycler.Core.Enums.DataSourceChangeType)
local Diagnostics = require(ViewRecycler.Core.Diagnostics)
local Layout = require(ViewRecycler.Core.Layout)
local PlacementTypes = require(ViewRecycler.Core.Placement.PlacementTypes)
local ShallowTable = require(ViewRecycler.Internal.ShallowTable)
local Types = require(ViewRecycler.Core.Types)
local SlotBinder = require(ViewRecycler.Core.Recycling.SlotBinder)

local cloneFrozen = ShallowTable.cloneFrozen
local containsEqual = ShallowTable.containsEqual
local optionalContainsEqual = ShallowTable.optionalContainsEqual

local ITEM_LAYOUT_KEYS = Types.ITEM_LAYOUT_KEYS
local ITEM_PLACEMENT_KEYS = PlacementTypes.ITEM_PLACEMENT_KEYS
local v = table.freeze({ firstIndex = 1, lastIndex = 0 })
local placements = table.freeze({})
local v2 = table.freeze({})
local v3 = table.freeze({
	retainedItems = v2,
	additionalItems = v2,
	placements = placements,
	hasViewportRelativePlacements = false,
})

local function sameRange(mountedRange, p): boolean -- 1 equivalent call inferred from this helper
	return mountedRange.firstIndex == p.firstIndex and mountedRange.lastIndex == p.lastIndex
end

local function measuresSameContent(state, state2): boolean -- 1 equivalent call inferred from this helper
	if state == state2 then
		return true
	end
	local itemLayout = state.itemLayout
	local stateItemLayout = state2.itemLayout
	return state.assignment == state2.assignment
		and state.pinnedPosition == state2.pinnedPosition
		and itemLayout.crossAxisIndex == stateItemLayout.crossAxisIndex
		and itemLayout.crossAxisCount == stateItemLayout.crossAxisCount
		and itemLayout.crossAxisSpacing == stateItemLayout.crossAxisSpacing
end

local function resolveLayout(p, itemLayout, flag: boolean?)
	if itemLayout ~= nil and containsEqual(itemLayout, p, ITEM_LAYOUT_KEYS) then
		return itemLayout
	end
	if table.isfrozen(p) then
		return p
	end
	return if flag then table.freeze(p) else cloneFrozen(p)
end

local function resolvePlacement(placement, scrollOffset: number, state)
	local currentPlacements = placements
	local viewportPlacement
	if placement ~= nil and placement.viewportRelative then
		local mainAxisEndLimit = placement.mainAxisEndLimit
		currentPlacements = {
			mainAxisOffset = scrollOffset + (placement.mainAxisOffset or 0),
			mainAxisLength = placement.mainAxisLength,
			mainAxisEndLimit = if mainAxisEndLimit ~= nil then scrollOffset + mainAxisEndLimit else nil,
			zIndex = placement.zIndex,
		}
		viewportPlacement = {
			mainAxisOffset = placement.mainAxisOffset,
			mainAxisLength = placement.mainAxisLength,
			mainAxisEndLimit = mainAxisEndLimit,
			viewportRelative = true,
			zIndex = placement.zIndex,
		}
	elseif placement ~= nil then
		currentPlacements = {
			mainAxisOffset = placement.mainAxisOffset,
			mainAxisLength = placement.mainAxisLength,
			mainAxisEndLimit = placement.mainAxisEndLimit,
			zIndex = placement.zIndex,
		}
	end
	if state ~= nil and containsEqual(state.canvasPlacement, currentPlacements, ITEM_PLACEMENT_KEYS) then
		currentPlacements = state.canvasPlacement
	elseif currentPlacements ~= placements then
		table.freeze(currentPlacements)
	end
	if state ~= nil and optionalContainsEqual(state.viewportPlacement, viewportPlacement, ITEM_PLACEMENT_KEYS) then
		viewportPlacement = state.viewportPlacement
	elseif viewportPlacement ~= nil then
		table.freeze(viewportPlacement)
	end
	return currentPlacements, viewportPlacement
end

local distanceFrom, prioritizeSlots
if FFlagViewRecyclerReact084 then
	function distanceFrom(visibleRange, row)
		local index = row.index
		if index == nil or row.side then
			return 0
		elseif index < visibleRange.firstIndex then
			return visibleRange.firstIndex - index
		end
		return math.max(0, index - visibleRange.lastIndex)
	end

	local function sortByIndex(list)
		for i = 2, #list do
			local item = list[i]
			local currentIndex = i
			while currentIndex > 1 and list[currentIndex - 1].index > item.index do
				list[currentIndex] = list[currentIndex - 1]
				currentIndex -= 1
			end
			list[currentIndex] = item
		end
	end

	function prioritizeSlots(list, visibleRange, list2, list3)
		local firstIndex = visibleRange.firstIndex
		local lastIndex = visibleRange.lastIndex
		local index = 0
		for _, item in list do
			local index2 = item.index
			if index2 == nil or item.side or index2 >= firstIndex and index2 <= lastIndex then
				index += 1
				list[index] = item
			elseif index2 < firstIndex then
				table.insert(list2, item)
			else
				table.insert(list3, item)
			end
		end
		sortByIndex(list2)
		sortByIndex(list3)
		local count = #list2
		local index2 = 1
		for i = index + 1, #list do
			local item

			if
				count >= 1
				and (list3[index2] == nil or firstIndex - list2[count].index <= list3[index2].index - lastIndex)
			then
				item = list2[count]
				count -= 1
			else
				item = list3[index2]
				index2 += 1
			end
			list[i] = item
		end
		table.clear(list2)
		table.clear(list3)
	end
end

local function createListRows(data)
	local slotBinder = data.slotBinder

	local isReadyOnAssignment
	if FFlagViewRecyclerReact084 then
		isReadyOnAssignment = data.isReadyOnAssignment
	end
	local flag = false

	local v4 = {}
	local list = {}
	local flag2 = true
	local entries = {}
	local dict = {}
	local isApplied = false
	local v5 = v

	local lastScrollOffset
	if FFlagViewRecyclerReact084 then
		lastScrollOffset = nil
	end
	local lastContentStartOffset = 0
	local lastLayout
	local v6 = v3
	local count = 0
	local mountedViews = v2

	local flag3 = false
	local flag4 = false
	local v7 = false
	local set = {}

	local arriving = false

	local v8
	local v9 = v

	local function knownRange() -- 3 equivalent calls inferred from this helper
		if isApplied then
			return v5
		end
		return if v8 == nil then v else v9
	end

	local function noteDataChange(p)
		if FFlagViewRecyclerReact085 then
			arriving = isApplied and #v4 > 0
		end
		for _, change in p.changes do
			local kind = change.type
			if kind == DataSourceChangeType.Reset then
				flag3 = true
				flag4 = true
			elseif kind == DataSourceChangeType.Reorder then
				flag3 = true
			elseif kind == DataSourceChangeType.Update then
				for _, key in change.keys do
					set[key] = true
				end
			elseif kind == DataSourceChangeType.Insert then
				for _, key in change.keys do
					set[key] = true
				end
				local knownRange2 = knownRange() -- inferred equivalent call
				if not flag3 and not Types.isIndexRangeEmpty(knownRange2) and change.index <= knownRange2.lastIndex then
					flag3 = true
				end
			elseif kind == DataSourceChangeType.Remove then
				local knownRange2 = knownRange() -- inferred equivalent call
				if not flag3 and not Types.isIndexRangeEmpty(knownRange2) and change.index <= knownRange2.lastIndex then
					flag3 = true
				end
			elseif kind == DataSourceChangeType.Move then
				local knownRange2 = knownRange() -- inferred equivalent call
				if
					not flag3
					and not Types.isIndexRangeEmpty(knownRange2)
					and math.min(change.fromIndex, change.toIndex) <= knownRange2.lastIndex
					and math.max(change.fromIndex, change.toIndex) >= knownRange2.firstIndex
				then
					flag3 = true
				end
			end
		end
	end

	local function publish(
		object,
		itemLayout,
		canvasPlacement,
		viewportPlacement,
		contentStartOffset: number,
		arriving: boolean
	): boolean
		local state = object.state
		local assignment = object.assignment
		if
			state ~= nil
			and state.assignment == assignment
			and state.index == object.index
			and state.pinnedPosition == object.pinnedPosition
			and state.itemLayout == itemLayout
			and state.canvasPlacement == canvasPlacement
			and state.viewportPlacement == viewportPlacement
			and state.contentStartOffset == contentStartOffset
			and state.arriving == arriving
			and object.record.itemView == object.view
		then
			return false
		end
		local state2 = table.freeze({
			assignment = assignment,
			index = object.index,
			pinnedPosition = object.pinnedPosition,
			itemLayout = itemLayout,
			canvasPlacement = canvasPlacement,
			viewportPlacement = viewportPlacement,
			contentStartOffset = contentStartOffset,
			arriving = arriving,
		})
		object.state = state2
		object.record = table.freeze({ itemView = object.view, state = state2 })
		return true
	end

	local epoch = 0
	local dataSource
	local layout
	local scrollOffset = 0
	local contentStartOffset = 0
	local v10 = false
	local firstIndex = 0
	local limit = 0
	local list2 = {}
	local list3 = {}
	local count2 = 0

	local list4, list5
	if FFlagViewRecyclerReact084 then
		list4 = {}
		list5 = {}
	end
	local entered = v2
	local updated = v2
	local v11
	local placements2 = {}

	local function enter(key: string, index: number?, value, viewType) -- 5 equivalent calls inferred from this helper
		local v = {
			key = key,
			value = value,
			viewType = viewType,
			index = index,
			side = false,
			epoch = epoch,
			entered = true,
			changed = true,
			arriving = arriving,
		}
		count2 += 1
		table.insert(list2, v)
		return v
	end

	local function replace(data, value, itemViewType) -- 2 equivalent calls inferred from this helper
		table.insert(list3, data.key)
		local enter2 = enter(data.key, data.index, value, itemViewType) -- inferred equivalent call
		enter2.side = data.side
		return enter2
	end

	local function claim(entry, key: string) -- 4 equivalent calls inferred from this helper
		assert(entry.epoch ~= epoch, `Virtualizer: duplicate key "{key}"`)
		entry.epoch = epoch
		entry.entered = false
		entry.changed = false
	end

	local function enterIndex(index: number)
		local itemKey = dataSource.getItemKey(index)
		local entry = entries[itemKey]
		if entry ~= nil then
			claim(entry, itemKey) -- inferred equivalent call
			entry.index = index
			entry.side = false
			return entry
		end
		local item = dataSource.getItem(index)
		return enter(itemKey, index, item, data.getItemViewType(item, index)) -- inferred equivalent call
	end

	local function reread(data2, changed: boolean)
		local index = data2.index
		if index == nil or data2.entered then
			return nil
		end
		local item = dataSource.getItem(index)
		local itemViewType = data.getItemViewType(item, index)
		if itemViewType ~= data2.viewType then
			return replace(data2, item, itemViewType) -- inferred equivalent call
		end

		table.insert(list2, {
			key = data2.key,
			value = item,
			viewType = itemViewType,
			changed = changed,
		})
		return nil
	end

	local function restate(object)
		local state = object.state
		local itemLayout = if state ~= nil then state.itemLayout else nil

		local placement = placements2[object.key]
		local index = object.index
		local layout2
		if index == nil then
			layout2 = resolveLayout({
				startOffset = 0,
				length = if placement == nil then 0 else placement.mainAxisLength or 0,
			}, itemLayout, true)
		elseif itemLayout ~= nil and not v10 and state.index == index then
			layout2 = itemLayout
		elseif v11 ~= nil and index >= firstIndex and index <= limit then
			layout2 = resolveLayout(v11[index - firstIndex + 1], itemLayout, true)
		else
			layout2 = resolveLayout(layout.getItemLayout(index), itemLayout)
		end

		local currentPlacements = placements
		local viewportPlacement
		if placement ~= nil or state ~= nil and state.canvasPlacement ~= placements then
			currentPlacements, viewportPlacement = resolvePlacement(placement, scrollOffset, state)
		end
		if object.arriving then
			local isItemMeasured = layout.isItemMeasured
			object.arriving = index ~= nil and not object.side and isItemMeasured ~= nil and not isItemMeasured(index)
		end
		if publish(object, layout2, currentPlacements, viewportPlacement, contentStartOffset, object.arriving) then
			if object.entered then
				entered = if table.isfrozen(entered) then {} else entered
				table.insert(entered, object.record)
			else
				updated = if table.isfrozen(updated) then {} else updated
				table.insert(updated, object.record)
			end
		end
	end

	local keepReadyViewsAhead
	if FFlagViewRecyclerReact084 then
		function keepReadyViewsAhead(rows, visibleRange, p: number)
			local currentIsReadyOnAssignment = isReadyOnAssignment
			local list = {}
			local list6 = {}
			for _, row in rows do
				local index = row.index
				local flag = p > 0 and index < visibleRange.firstIndex or p < 0 and index > visibleRange.lastIndex
				local flag5 = index < visibleRange.firstIndex or index > visibleRange.lastIndex
				if currentIsReadyOnAssignment(row.view) then
					if flag or p == 0 and flag5 then
						table.insert(list6, { row = row, distance = distanceFrom(visibleRange, row) })
					end
				elseif not flag then
					table.insert(list, { row = row, distance = distanceFrom(visibleRange, row) })
				end
			end
			if #list == 0 or #list6 == 0 then
				return
			end
			table.sort(list, function(a, b)
				return a.distance < b.distance
			end)
			table.sort(list6, function(a, b)
				return a.distance > b.distance
			end)
			local set = {}
			for _, item in list do
				local row = item.row
				for k, item2 in list6 do
					if not set[k] and item2.row.viewType == row.viewType then
						if p == 0 and item2.distance <= item.distance then
							break
						end
						set[k] = true
						local row2 = item2.row
						local view = row.view
						row.view = row2.view
						row2.view = view
						dict[row.view] = row
						dict[row2.view] = row2
						row.entered = true
						row2.entered = true
						break
					end
				end
			end
		end
	end

	local function apply(data2)
		if flag then
			return nil, nil
		end
		dataSource = data2.dataSource
		layout = data2.layout
		local plan = data2.plan or v3
		local mountedRange = data2.mountedRange
		scrollOffset = data2.scrollOffset
		contentStartOffset = data2.contentStartOffset
		v10 = v7 or layout ~= lastLayout
		local flag5 = contentStartOffset ~= lastContentStartOffset
		local flag6 = not sameRange(mountedRange, v5) -- inferred equivalent call
		local hasKey = next(set) ~= nil

		if
			isApplied
			and not flag3
			and not flag4
			and not v10
			and not flag5
			and not flag6
			and not hasKey
			and plan == v6
		then
			arriving = false
			return nil, nil
		end

		count += 1
		epoch = count
		local itemCount = dataSource.getItemCount()
		firstIndex = mountedRange.firstIndex
		limit = math.min(mountedRange.lastIndex, itemCount)
		local count3 = math.max(0, limit - firstIndex + 1)
		local rows = table.create(count3)
		local list6 = {}
		table.clear(list2)
		local list7 = {}
		table.clear(list3)
		count2 = 0
		local v = not isApplied or not flag2 or flag3
		local v12 = v or v10 or flag5

		if v then
			local v13 = if flag3 or isApplied then nil else v8

			for i = firstIndex, limit do
				local key
				if v13 ~= nil and i >= v9.firstIndex and i <= v9.lastIndex then
					key = v13[i - v9.firstIndex + 1]
				else
					key = dataSource.getItemKey(i)
				end

				local entry = entries[key]
				if entry ~= nil then
					claim(entry, key) -- inferred equivalent call
					entry.index = i
					entry.side = false
					rows[i - firstIndex + 1] = entry
				else
					local item = dataSource.getItem(i)
					rows[i - firstIndex + 1] = enter(key, i, item, data.getItemViewType(item, i)) -- inferred equivalent call
				end
			end
			for _, entry in entries do
				if entry.epoch ~= epoch then
					table.insert(list7, entry)
				end
			end
		else
			local firstIndex2 = v5.firstIndex
			local lastIndex = v5.lastIndex
			local maxFirstIndex = math.max(firstIndex2, firstIndex)
			local min = math.min(lastIndex, limit)
			for i = firstIndex2, math.min(lastIndex, firstIndex - 1) do
				table.insert(list7, v4[i - firstIndex2 + 1])
			end
			for i = math.max(firstIndex2, limit + 1), lastIndex do
				table.insert(list7, v4[i - firstIndex2 + 1])
			end
			for _, item in list do
				table.insert(list7, item)
			end
			if maxFirstIndex <= min then
				table.move(
					v4,
					maxFirstIndex - firstIndex2 + 1,
					min - firstIndex2 + 1,
					maxFirstIndex - firstIndex + 1,
					rows
				)
				for i = maxFirstIndex - firstIndex + 1, min - firstIndex + 1 do
					local row = rows[i]
					row.epoch = epoch
					row.entered = false
					row.changed = false
				end
			end
			for i = firstIndex, math.min(limit, maxFirstIndex - 1) do
				rows[i - firstIndex + 1] = enterIndex(i)
			end
			for i = math.max(firstIndex, min + 1), limit do
				rows[i - firstIndex + 1] = enterIndex(i)
			end
		end

		for _, retainedItem in plan.retainedItems do
			if retainedItem.index < firstIndex or retainedItem.index > limit then
				local entry = entries[retainedItem.key]
				if entry ~= nil then
					claim(entry, retainedItem.key) -- inferred equivalent call
					entry.index = retainedItem.index
					entry.side = true
					table.insert(list6, entry)
				else
					local item = dataSource.getItem(retainedItem.index)
					local enter2 = enter( -- inferred equivalent call
						retainedItem.key,
						retainedItem.index,
						item,
						data.getItemViewType(item, retainedItem.index)
					)
					enter2.side = true
					table.insert(list6, enter2)
				end
			end
		end
		for _, additionalItem in plan.additionalItems do
			local position = additionalItem.identity.position
			local pinnedItem = data.getPinnedItem(position)
			if pinnedItem ~= nil and pinnedItem.key == additionalItem.key then
				local entry = entries[additionalItem.key]
				local v13

				if entry ~= nil then
					claim(entry, additionalItem.key) -- inferred equivalent call
					v13 = entry
					if v13.viewType ~= pinnedItem.itemViewType then
						v13 = replace(entry, pinnedItem.value, pinnedItem.itemViewType) -- inferred equivalent call
					elseif v13.value ~= pinnedItem.value then
						table.insert(list2, {
							key = additionalItem.key,
							value = pinnedItem.value,
							viewType = pinnedItem.itemViewType,
						})
					end
				else
					v13 = enter(additionalItem.key, nil, pinnedItem.value, pinnedItem.itemViewType) -- inferred equivalent call
				end
				v13.index = nil
				v13.side = true
				v13.pinnedPosition = position
				v13.pinnedRevision = additionalItem.identity.revision
				table.insert(list6, v13)
			end
		end

		if flag4 then
			for k, row in rows do
				rows[k] = reread(row, false) or row
			end
			for k, item in list6 do
				list6[k] = reread(item, false) or item
			end
		elseif hasKey then
			for k in set do
				local entry = entries[k]
				if entry ~= nil and entry.epoch == epoch then
					local reread2 = reread(entry, true)
					if reread2 ~= nil then
						if entry.side then
							list6[table.find(list6, entry)] = reread2
						else
							rows[entry.index - firstIndex + 1] = reread2
						end
					end
				end
			end
		end

		for _, item in list7 do
			if item.epoch ~= epoch then
				table.insert(list3, item.key)
			end
		end

		local visibleRange
		if FFlagViewRecyclerReact084 then
			visibleRange = data2.visibleRange
			if visibleRange ~= nil and isReadyOnAssignment ~= nil and count2 > 1 then
				prioritizeSlots(list2, visibleRange, list4, list5)
			end
		end
		local result = slotBinder.apply(list3, list2)

		for _, item in list3 do
			local entry = entries[item]
			entries[item] = nil
			dict[entry.view] = nil
		end
		for _, v13 in result.entered do
			entries[v13.key] = v13
			dict[v13.view] = v13
		end
		for _, v13 in result.updated do
			v13.changed = true
		end

		if FFlagViewRecyclerReact084 and visibleRange ~= nil and isReadyOnAssignment ~= nil then
			local v13
			if lastScrollOffset == nil then
				v13 = 0
			else
				v13 = math.sign(scrollOffset - lastScrollOffset)
			end
			keepReadyViewsAhead(rows, visibleRange, v13)
		end

		local reassigned = #list3 - #result.departed

		entered = v2
		updated = v2

		v11 = nil

		if count3 > 1 and layout.getItemLayouts ~= nil and (v12 and (v10 or not isApplied) or count3 < count2 * 2) then
			local list8 = table.create(count3)
			layout.getItemLayouts(firstIndex, limit, list8)
			v11 = list8
		end
		placements2 = plan.placements
		local placements = v6.placements

		if v12 then
			for _, row in rows do
				restate(row)
			end
		else
			for _, row in rows do
				if row.entered or row.changed then
					restate(row)
				end
			end
			for k in placements2 do
				local entry = entries[k]
				if entry ~= nil and not entry.side and not entry.entered and not entry.changed then
					restate(entry)
				end
			end
			for k in placements do
				local entry = entries[k]
				if
					entry ~= nil
					and placements2[k] == nil
					and not entry.side
					and not entry.entered
					and not entry.changed
				then
					restate(entry)
				end
			end
		end
		for _, item in list6 do
			restate(item)
		end

		local v13 = #rows ~= #v4 or #list6 ~= #list or flag6
		if not v13 and v then
			for k, row in rows do
				if v4[k] ~= row then
					v13 = true
					break
				end
			end
		end
		if not v13 then
			for k, item in list6 do
				if list[k] ~= item then
					v13 = true
					break
				end
			end
		end
		v4 = rows
		list = list6
		flag2 = count3 == math.max(0, mountedRange.lastIndex - mountedRange.firstIndex + 1)
		isApplied = true
		v5 = mountedRange

		if FFlagViewRecyclerReact084 then
			lastScrollOffset = scrollOffset
		end
		lastContentStartOffset = contentStartOffset
		lastLayout = layout
		v6 = plan
		flag3 = false
		flag4 = false
		v7 = false
		if hasKey then
			table.clear(set)
		end
		v8 = nil
		arriving = false

		local departed = result.departed
		if not v13 and #entered == 0 and #updated == 0 and #departed == 0 then
			return nil, nil
		end
		local records = table.create(#v4 + #list)
		for k, v14 in v4 do
			records[k] = v14.record
		end
		local len = #v4
		for i, item in list do
			records[len + i] = item.record
		end
		mountedViews = table.freeze(records)
		local touched = #entered + #updated + #departed
		local v14 = {
			entered = entered,
			updated = updated,
			departed = departed,
		}
		if touched == 0 then
			return v14, nil
		end
		return v14, {
			kind = Diagnostics.EventKind.ItemViewsSynchronized,
			retained = #records - #entered - #updated,
			reassigned = reassigned,
			acquired = #entered - reassigned,
			released = #departed,
			touched = touched,
		}
	end

	local function release()
		if not isApplied then
			return v2
		end
		if flag2 and #v4 > 0 and not flag3 then
			local list6 = table.create(#v4)
			for k, v12 in v4 do
				list6[k] = v12.key
			end
			v8 = list6
			v9 = v5
		else
			v8 = nil
		end
		flag3 = false
		arriving = false
		local result = slotBinder.releaseAll()
		v4 = {}
		list = {}
		flag2 = true
		entries = {}
		dict = {}
		isApplied = false
		v5 = v

		if FFlagViewRecyclerReact084 then
			lastScrollOffset = nil
		end
		v6 = v3
		lastLayout = nil
		mountedViews = v2
		return result
	end

	return {
		noteDataChange = noteDataChange,
		invalidateKeys = function()
			flag3 = true
		end,
		invalidatePayloads = function()
			flag4 = true
		end,
		invalidateLayout = function()
			v7 = true
		end,
		apply = apply,
		release = release,
		destroy = function()
			if flag then
				return
			end
			release()
			v8 = nil
			slotBinder.destroy()
			flag = true
		end,
		isApplied = function()
			return isApplied
		end,
		getMountedViews = function()
			return mountedViews
		end,
		validate = function(items)
			local result = {}
			local count = 0
			for _, item in items do
				local entry = dict[item.itemView]
				local state = item.state
				if entry ~= nil and measuresSameContent(entry.state, state) then -- inferred equivalent call
					v7 = v7 or entry.arriving
					table.insert(result, {
						index = entry.index,
						key = entry.key,
						pinnedPosition = entry.pinnedPosition,
						pinnedRevision = entry.pinnedRevision,
						length = item.length,
					})
				elseif state.index ~= nil and state.pinnedPosition == nil and entries[state.assignment.key] == nil then
					table.insert(result, {
						index = state.index,
						key = state.assignment.key,
						length = item.length,
					})
				else
					count += 1
				end
			end
			return result, count
		end,
	}
end

return createListRows