local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecycler").Flags).FFlagViewRecyclerReact084
local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local ItemSequence = require(ViewRecycler.Core.Virtualizer.ItemSequence)
local Layout = require(ViewRecycler.Core.Layout)
local PlacementTypes = require(ViewRecycler.Core.Placement.PlacementTypes)
local ShallowTable = require(ViewRecycler.Internal.ShallowTable)
local Types = require(ViewRecycler.Core.Types)
local buildPlacementPlan = require(ViewRecycler.Core.PinnedItems.buildPlacementPlan)
local StickyIndexResolver = require(ViewRecycler.Core.PinnedItems.StickyIndexResolver)

local list = table.freeze({ "key" })

local function sameItem(item, item2) -- 1 equivalent call inferred from this helper
	return item == item2 or item ~= nil and item2 ~= nil and ShallowTable.containsEqual(item, item2, list)
end

local estimatedLength, lengthOf
if FFlagViewRecyclerReact084 then
	function estimatedLength(item)
		local estimatedLength2 = if item ~= nil then item.estimatedLength else nil
		if estimatedLength2 == nil then
			return 0
		end
		assert(
			estimatedLength2 >= 0 and estimatedLength2 < math.huge,
			"PinnedItems: estimated length must be finite and non-negative"
		)
		return estimatedLength2
	end

	function lengthOf(p)
		if p.item == nil then
			return 0
		end
		return p.measuredLength or estimatedLength(p.item)
	end
end

local function createPinnedItemPlanner(p, p2)
	local v = p2
	local stickyIndexResolver = StickyIndexResolver(p, v.isItemStickyKey)

	if FFlagViewRecyclerReact084 then
		estimatedLength(v.pinnedStartItem)
		estimatedLength(v.pinnedEndItem)
	end
	local v2 = {
		item = v.pinnedStartItem,
		revision = 1,
		measuredLength = if FFlagViewRecyclerReact084 then nil else nil,
		length = if FFlagViewRecyclerReact084 then nil else 0,
	}
	local v3 = {
		item = v.pinnedEndItem,
		revision = 1,
		measuredLength = if FFlagViewRecyclerReact084 then nil else nil,
		length = if FFlagViewRecyclerReact084 then nil else 0,
	}

	local function setItem(state, item): boolean -- 2 equivalent calls inferred from this helper
		if sameItem(state.item, item) then -- inferred equivalent call
			local length
			if FFlagViewRecyclerReact084 then
				length = lengthOf(state)
				state.item = item
			end
			return if FFlagViewRecyclerReact084 then lengthOf(state) ~= length else false
		end
		state.item = item
		state.revision += 1

		if FFlagViewRecyclerReact084 then
			state.measuredLength = nil
		else
			state.length = 0
		end
		return true
	end

	local function getContentInsets()
		return {
			start = if FFlagViewRecyclerReact084 then lengthOf(v2) elseif v2.item == nil then 0 else v2.length,
			finish = if FFlagViewRecyclerReact084 then lengthOf(v3) elseif v3.item == nil then 0 else v3.length,
		}
	end

	local function resolvedItem(data, position) -- 2 equivalent calls inferred from this helper
		local item = data.item
		if item == nil then
			return nil
		end
		return {
			key = item.key,
			revision = data.revision,
			length = if FFlagViewRecyclerReact084 then lengthOf(data) else data.length,
			position = position,
		}
	end

	return {
		getContentInsets = getContentInsets,
		update = function(data)
			stickyIndexResolver.setItemSequence(data.itemSequence)

			local v = if FFlagViewRecyclerReact084 then lengthOf(v2) elseif v2.item == nil then 0 else v2.length

			local active, nextStickyIndex = stickyIndexResolver.resolveActive(function(p)
				return data.layout.getItemLayout(p).startOffset + data.contentStartOffset - data.scrollOffset < v
			end)
			return buildPlacementPlan({
				itemSequence = data.itemSequence,
				layout = data.layout,
				activeStickyIndex = active,
				nextStickyIndex = nextStickyIndex,
				scrollOffset = data.scrollOffset,
				viewportLength = data.viewportLength,
				contentStartOffset = data.contentStartOffset,
				pinnedStartItem = resolvedItem(v2, PlacementTypes.PinnedPosition.Start), -- inferred equivalent call
				pinnedEndItem = resolvedItem(v3, PlacementTypes.PinnedPosition.Finish), -- inferred equivalent call
			})
		end,
		applyDataSourceChange = function(p)
			stickyIndexResolver.applyDataSourceChange(p)
		end,
		updatePinnedMeasurement = function(p, key, revision, length)
			assert(length >= 0 and length < math.huge, "PinnedItems: measured length must be finite and non-negative")
			local v = if p == PlacementTypes.PinnedPosition.Start then v2 else v3
			local item = v.item
			local flag = false

			if not (if FFlagViewRecyclerReact084 then item == nil else item == nil or item.key ~= key) then
				local v4 = if FFlagViewRecyclerReact084 then item.key else v.revision

				if
					v4 == (if FFlagViewRecyclerReact084 then key else revision)
					and not (if FFlagViewRecyclerReact084 then v.revision ~= revision else v.length == length)
				then
					flag = true
				end
			end
			if not flag then
				if FFlagViewRecyclerReact084 then
					return nil, false
				end
				return nil
			end

			if FFlagViewRecyclerReact084 then
				local length2 = lengthOf(v)
				v.measuredLength = length
				if length == length2 then
					return nil, true
				end
				return getContentInsets(), true
			end
			v.length = length
			return getContentInsets()
		end,

		setOptions = function(data)
			if FFlagViewRecyclerReact084 then
				estimatedLength(data.pinnedStartItem)
				estimatedLength(data.pinnedEndItem)
			end
			v = data
			local result = stickyIndexResolver.setPredicate(data.isItemStickyKey)
			local v4 = setItem(v2, data.pinnedStartItem) or result -- inferred equivalent call
			return setItem(v3, data.pinnedEndItem) or v4 -- inferred equivalent call
		end,

		setItemSequence = stickyIndexResolver.setItemSequence,
		destroy = function() end,
	}
end

return createPinnedItemPlanner