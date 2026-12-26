local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecycler").Flags).FFlagViewRecyclerReact084
local FFlagViewRecyclerReact08 = require(script:FindFirstAncestor("ViewRecycler").Flags).FFlagViewRecyclerReact08
local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local AutoScrollPolicy = require(ViewRecycler.Core.Enums.AutoScrollPolicy)
local DataSourceChangeType = require(ViewRecycler.Core.Enums.DataSourceChangeType)
local Diagnostics = require(ViewRecycler.Core.Diagnostics)
local ItemSequence = require(ViewRecycler.Core.Virtualizer.ItemSequence)
local ReachedThreshold = require(ViewRecycler.Core.ViewportBehavior.ReachedThreshold)
local ScrollAlignment = require(ViewRecycler.Core.Enums.ScrollAlignment)
local Types = require(ViewRecycler.Core.Types)
local Viewport = require(ViewRecycler.Core.Virtualizer.Viewport)

local v, followedEdge, validate

if FFlagViewRecyclerReact084 then
	v = 1

	function followedEdge(p)
		if p == AutoScrollPolicy.WhenAtStart then
			return ScrollAlignment.Start
		elseif p == AutoScrollPolicy.WhenAtEnd then
			return ScrollAlignment.End
		end
		return nil
	end

	function validate(data)
		local initialScrollAlignment = data.initialScrollAlignment
		assert(
			initialScrollAlignment == nil
				or initialScrollAlignment == ScrollAlignment.Start
				or initialScrollAlignment == ScrollAlignment.End,
			"Virtualizer: initialScrollAlignment must be ScrollAlignment.Start or ScrollAlignment.End"
		)

		assert(
			data.autoScrollOnChange == nil or followedEdge(data.autoScrollOnChange) ~= nil,
			"Virtualizer: autoScrollOnChange must be AutoScrollPolicy.WhenAtStart or AutoScrollPolicy.WhenAtEnd"
		)

		if data.autoScrollThreshold ~= nil then
			ReachedThreshold.validate(data.autoScrollThreshold, "Virtualizer: autoScrollThreshold")
		end
	end
else
	v = nil
	followedEdge = nil
	validate = nil
	if FFlagViewRecyclerReact08 then
		v = 1

		function followedEdge(p)
			if p == AutoScrollPolicy.WhenAtStart then
				return ScrollAlignment.Start
			elseif p == AutoScrollPolicy.WhenAtEnd then
				return ScrollAlignment.End
			end
			return nil
		end

		function validate(data)
			local initialScrollAlignment = data.initialScrollAlignment
			assert(
				initialScrollAlignment == nil
					or initialScrollAlignment == ScrollAlignment.Start
					or initialScrollAlignment == ScrollAlignment.End,
				"Virtualizer: initialScrollAlignment must be ScrollAlignment.Start or ScrollAlignment.End"
			)

			assert(
				data.autoScrollOnChange == nil or followedEdge(data.autoScrollOnChange) ~= nil,
				"Virtualizer: autoScrollOnChange must be AutoScrollPolicy.WhenAtStart or AutoScrollPolicy.WhenAtEnd"
			)

			if data.autoScrollThreshold ~= nil then
				ReachedThreshold.validate(data.autoScrollThreshold, "Virtualizer: autoScrollThreshold")
			end
		end
	end
end

local function projectIndex(indexHint: number?, change)
	if indexHint == nil or change.type == DataSourceChangeType.Reset or change.type == DataSourceChangeType.Reorder then
		return nil
	elseif change.type == DataSourceChangeType.Insert then
		return if change.index <= indexHint then indexHint + #change.keys else indexHint
	elseif change.type == DataSourceChangeType.Remove then
		if indexHint < change.index then
			return indexHint
		elseif indexHint >= change.index + #change.keys then
			return indexHint - #change.keys
		end
		return nil
	elseif change.type == DataSourceChangeType.Move then
		if indexHint == change.fromIndex then
			return change.toIndex
		elseif indexHint > change.fromIndex and indexHint <= change.toIndex then
			return indexHint - 1
		elseif indexHint >= change.toIndex and indexHint < change.fromIndex then
			return indexHint + 1
		end
	end
	return indexHint
end

local function createScrollAnchor(data)
	local viewport = data.viewport
	local isLaidOut, v2

	if FFlagViewRecyclerReact084 then
		isLaidOut = data.isLaidOut
		v2 = data.config
		validate(v2)
	else
		isLaidOut = nil
		v2 = nil
		if FFlagViewRecyclerReact08 then
			isLaidOut = data.isLaidOut
			v2 = data.config
			validate(v2)
		end
	end
	local v3
	local v4, v5, flag
	local flag2
	local hasItems, distanceFrom, edgeOffset, followThreshold, hold, holdsItemTarget, edgeHolds
	local opensAtInitialEdge, observe

	if FFlagViewRecyclerReact084 then
		v4 = nil
		v5 = false

		flag = true
		flag2 = false

		function hasItems(): boolean
			return data.getItemSequence().getItemCount() > 0
		end

		function distanceFrom(p)
			local scrollOffset = viewport.getScrollOffset()
			if p == ScrollAlignment.Start then
				return scrollOffset
			end
			return math.max(0, viewport.getContentLength() - viewport.getLength() - scrollOffset)
		end

		function edgeOffset(p): number
			if p == ScrollAlignment.Start then
				return 0
			end
			return math.max(0, viewport.getContentLength() - viewport.getLength())
		end

		function followThreshold()
			return ReachedThreshold.resolve(v2.autoScrollThreshold, viewport.getLength(), v)
		end

		function hold(p)
			v5 = v5 and p == v4
			v4 = p
		end

		function holdsItemTarget(): boolean
			return v3 ~= nil and v3.kind == "itemTarget"
		end

		function edgeHolds(): boolean
			return v4 ~= nil and not holdsItemTarget()
		end

		function opensAtInitialEdge()
			return flag and v2.initialScrollAlignment ~= nil and hasItems() and isLaidOut()
		end

		function observe()
			local result = followThreshold()
			local v = v4
			if v ~= nil and distanceFrom(v) <= result then
				return
			end
			local result2 = followedEdge(v2.autoScrollOnChange)
			hold(if result2 ~= nil and distanceFrom(result2) <= result then result2 else nil)
		end
	else
		v4 = nil
		v5 = nil
		flag = nil
		hasItems = nil
		distanceFrom = nil
		edgeOffset = nil
		followThreshold = nil
		hold = nil
		holdsItemTarget = nil
		edgeHolds = nil
		opensAtInitialEdge = nil
		observe = nil
		if FFlagViewRecyclerReact08 then
			v4 = nil
			v5 = false

			flag = true

			function hasItems(): boolean
				return data.getItemSequence().getItemCount() > 0
			end

			function distanceFrom(p)
				local scrollOffset = viewport.getScrollOffset()
				if p == ScrollAlignment.Start then
					return scrollOffset
				end
				return math.max(0, viewport.getContentLength() - viewport.getLength() - scrollOffset)
			end

			function edgeOffset(p): number
				if p == ScrollAlignment.Start then
					return 0
				end
				return math.max(0, viewport.getContentLength() - viewport.getLength())
			end

			function followThreshold()
				return ReachedThreshold.resolve(
					v2.autoScrollThreshold,
					viewport.getLength(),
					v
				)
			end

			function hold(p)
				v5 = v5 and p == v4
				v4 = p
			end

			function holdsItemTarget(): boolean
				return v3 ~= nil and v3.kind == "itemTarget"
			end

			function edgeHolds(): boolean
				return v4 ~= nil and not holdsItemTarget()
			end

			function opensAtInitialEdge()
				return flag and v2.initialScrollAlignment ~= nil and hasItems() and isLaidOut()
			end

			function observe()
				local result = followThreshold()
				local v = v4
				if v ~= nil and distanceFrom(v) <= result then
					return
				end
				local result2 = followedEdge(v2.autoScrollOnChange)
				hold(if result2 ~= nil and distanceFrom(result2) <= result then result2 else nil)
			end
		end
	end

	local function findKeyIndex(key: string, p: number?): number? -- 1 equivalent call inferred from this helper
		local itemSequence = data.getItemSequence()
		local itemCount = itemSequence.getItemCount()
		if p ~= nil and p >= 1 and p <= itemCount and itemSequence.getItemKey(p) == key then
			return p
		end
		for i = 1, itemCount do
			if itemSequence.getItemKey(i) == key then
				return i
			end
		end
		return nil
	end

	local function captureViewport(scrollOffset: number, p: number?)
		local itemSequence = data.getItemSequence()
		local itemCount = itemSequence.getItemCount()
		local length = viewport.getLength()
		if itemCount == 0 or length <= 0 then
			return nil
		end
		local value = p
		if value == nil then
			local visibleRangeAt = viewport.visibleRangeAt(scrollOffset, scrollOffset + length)
			if Types.isIndexRangeEmpty(visibleRangeAt) then
				return nil
			end
			value = visibleRangeAt.firstIndex

			local isItemMeasured = viewport.getLayout().isItemMeasured
			if isItemMeasured ~= nil then
				for i = visibleRangeAt.firstIndex, math.min(visibleRangeAt.lastIndex, itemCount) do
					if isItemMeasured(i) then
						value = i
						break
					end
				end
			end
		end
		local indexHint = math.clamp(value, 1, itemCount)
		local placedItemLayout = viewport.placedItemLayout(indexHint)
		return {
			kind = "viewport",
			key = itemSequence.getItemKey(indexHint),
			indexHint = indexHint,
			viewportCoordinate = placedItemLayout.startOffset - scrollOffset,
			itemLength = placedItemLayout.length,
			scrollOffset = scrollOffset,
			viewportLength = length,
		}
	end

	local function captureEvidence()
		local scrollOffset = viewport.getScrollOffset()
		local length = viewport.getLength()
		local visibleRange = viewport.getVisibleRange()
		if Types.isIndexRangeEmpty(visibleRange) then
			return nil
		end
		local itemSequence = data.getItemSequence()
		local itemCount = itemSequence.getItemCount()
		local items = {}
		for i = visibleRange.firstIndex, math.min(visibleRange.lastIndex, itemCount) do
			local placedItemLayout = viewport.placedItemLayout(i)
			table.insert(items, {
				key = itemSequence.getItemKey(i),
				viewportCoordinate = placedItemLayout.startOffset - scrollOffset,
				itemLength = placedItemLayout.length,
			})
		end
		return { scrollOffset = scrollOffset, viewportLength = length, items = items }
	end

	local function prepareDataChange(dataSourceChange, data)
		local v = v3
		if v == nil then
			return
		end
		local indexHint = v.indexHint
		for _, change in dataSourceChange.changes do
			indexHint = projectIndex(indexHint, change)
		end
		v.indexHint = indexHint
		if v.kind == "itemTarget" or findKeyIndex(v.key, indexHint) ~= nil then
			return
		end

		if data ~= nil and data.viewportLength > 0 then
			for _, item in data.items do
				local keyIndex = findKeyIndex(item.key) -- inferred equivalent call
				if keyIndex ~= nil then
					v3 = {
						kind = "viewport",
						key = item.key,
						indexHint = keyIndex,
						viewportCoordinate = item.viewportCoordinate,
						itemLength = item.itemLength,
						scrollOffset = data.scrollOffset,
						viewportLength = data.viewportLength,
					}
					return
				end
			end
		end
		v3 = nil
	end

	local function resolve(data2)
		local v = v3
		if v == nil then
			v3 = captureViewport(viewport.getScrollOffset(), nil)
			return nil
		end
		local keyIndex = findKeyIndex(v.key, v.indexHint)
		if keyIndex == nil then
			v3 = captureViewport(viewport.getScrollOffset(), nil)
			return nil
		end
		local source = data2.source
		local scrollOffset = viewport.getScrollOffset()
		local delta

		if v.kind == "itemTarget" then
			v.indexHint = keyIndex
			source = Diagnostics.ScrollCorrectionSource.ProgrammaticScroll
			delta = viewport.offsetForItem(keyIndex, v.alignment) - scrollOffset
		else
			if not (if FFlagViewRecyclerReact084 then v2.preserveScrollPositionOnChange elseif FFlagViewRecyclerReact08 then v2.preserveScrollPositionOnChange else data.shouldPreserveUserPosition()) then
				v3 = captureViewport(scrollOffset, nil)
				return nil
			end
			v.indexHint = keyIndex
			local difference = viewport.placedItemLayout(keyIndex).startOffset - scrollOffset
			local startInsetDelta = data2.startInsetDelta or 0
			delta = difference - v.viewportCoordinate - startInsetDelta
			if data2.preserveStartAnchor and scrollOffset > 0 then
				delta += startInsetDelta
			end
		end
		delta = viewport.clamp(scrollOffset + delta) - scrollOffset
		if v.kind == "viewport" then
			local scrollOffset2 = scrollOffset + (math.abs(delta) < 1 and 0 or delta)
			local placedItemLayout = viewport.placedItemLayout(keyIndex)
			local viewportCoordinate = placedItemLayout.startOffset - scrollOffset2
			local length = viewport.getLength()
			if viewportCoordinate < length and viewportCoordinate + placedItemLayout.length > 0 then
				v3 = {
					kind = "viewport",
					key = v.key,
					indexHint = keyIndex,
					viewportCoordinate = viewportCoordinate,
					itemLength = placedItemLayout.length,
					scrollOffset = scrollOffset2,
					viewportLength = length,
				}
			else
				v3 = captureViewport(scrollOffset2, nil)
			end
		end
		return if math.abs(delta) < 1 then nil else { delta = delta, source = source }
	end

	local function setViewport(scrollOffset: number) -- 3 equivalent calls inferred from this helper
		local v = v3
		if v ~= nil and v.kind == "viewport" then
			local viewportCoordinate = v.viewportCoordinate - (scrollOffset - v.scrollOffset)
			if viewportCoordinate < v.viewportLength and viewportCoordinate + v.itemLength > 0 then
				v.viewportCoordinate = viewportCoordinate
				v.scrollOffset = scrollOffset
				return
			end
		end
		v3 = captureViewport(scrollOffset, nil)
	end

	return {
		configure = if FFlagViewRecyclerReact084 then function(p)
				validate(p)
				v2 = p
			end
			elseif FFlagViewRecyclerReact08 then function(p)
				validate(p)
				v2 = p
			end
			else nil,

		setItemTarget = function(value: number, alignment)
			local itemSequence = data.getItemSequence()
			local itemCount = itemSequence.getItemCount()
			if itemCount == 0 then
				v3 = nil
				return
			end
			local indexHint = math.clamp(value, 1, itemCount)
			v3 = {
				kind = "itemTarget",
				key = itemSequence.getItemKey(indexHint),
				indexHint = indexHint,
				alignment = alignment or ScrollAlignment.Start,
			}
		end,
		setViewport = setViewport,
		observeHost = function(scrollOffset)
			local v
			if FFlagViewRecyclerReact084 then
				v = not holdsItemTarget()
			elseif FFlagViewRecyclerReact08 then
				v = not holdsItemTarget()
			else
				v = v3 == nil or v3.kind == "viewport"
			end
			if v then
				setViewport(scrollOffset) -- inferred equivalent call
			end
		end,
		scrolledProgrammatically = if FFlagViewRecyclerReact084 then function(p)
				flag = false
				if p ~= nil then
					v4 = p
					v5 = true
				end
			end
			elseif FFlagViewRecyclerReact08 then function(p)
				flag = false
				if p ~= nil then
					v4 = p
					v5 = true
				end
			end
			else nil,

		beginMotion = if FFlagViewRecyclerReact084
			then function()
				flag = false
				v4 = nil
				v5 = false
				flag2 = true
				if holdsItemTarget() then
					v3 = captureViewport(viewport.getScrollOffset(), nil)
				end
			end
			else nil,

		endMotion = if FFlagViewRecyclerReact084
			then function()
				flag2 = false
			end
			else nil,

		restore = function(p, scrollOffset)
			local keyIndex
			if p.anchorKey ~= nil then
				keyIndex = findKeyIndex(p.anchorKey, p.anchorIndex)
			end
			v3 = captureViewport(scrollOffset, keyIndex)
		end,
		snapshotOffset = function(data)
			if data.anchorKey ~= nil then
				local keyIndex = findKeyIndex(data.anchorKey, data.anchorIndex)
				if keyIndex ~= nil then
					return viewport.placedItemLayout(keyIndex).startOffset + data.offsetWithinItem
				end
			end
			return data.fallbackScrollOffset
		end,
		preserve = function(data, callback)
			local dataSourceChange, result, v

			if FFlagViewRecyclerReact084 then
				dataSourceChange = data.dataSourceChange
				result = followedEdge(v2.autoScrollOnChange)

				v = dataSourceChange ~= nil
					and not flag2
					and result ~= nil
					and distanceFrom(result) <= followThreshold()
			else
				dataSourceChange = nil
				result = nil
				v = nil
				if FFlagViewRecyclerReact08 then
					dataSourceChange = data.dataSourceChange
					result = followedEdge(v2.autoScrollOnChange)

					v = dataSourceChange ~= nil and result ~= nil and distanceFrom(result) <= followThreshold()
				end
			end

			if (if FFlagViewRecyclerReact084 then dataSourceChange elseif FFlagViewRecyclerReact08 then dataSourceChange else data.dataSourceChange) ~= nil then
				prepareDataChange(
					if FFlagViewRecyclerReact084 then dataSourceChange elseif FFlagViewRecyclerReact08 then dataSourceChange else data.dataSourceChange,
					captureEvidence()
				)
			end

			callback()

			if FFlagViewRecyclerReact084 then
				if dataSourceChange ~= nil and not holdsItemTarget() and not opensAtInitialEdge() then
					if v then
						hold(result)
					elseif not v5 then
						hold(nil)
					end
				end
				local resolved = resolve(data)
				if resolved ~= nil and (edgeHolds() or opensAtInitialEdge()) then
					setViewport(viewport.getScrollOffset()) -- inferred equivalent call
					return nil
				end
				return resolved
			end

			if FFlagViewRecyclerReact08 then
				if dataSourceChange ~= nil and not holdsItemTarget() and not opensAtInitialEdge() then
					if v then
						hold(result)
					elseif not v5 then
						hold(nil)
					end
				end
				local resolved = resolve(data)
				if resolved ~= nil and (edgeHolds() or opensAtInitialEdge()) then
					setViewport(viewport.getScrollOffset()) -- inferred equivalent call
					return nil
				end
				return resolved
			end
			return resolve(data)
		end,

		settle = if FFlagViewRecyclerReact084 then function(data, callback)
				if flag and hasItems() and isLaidOut() then
					flag = false

					local initialScrollAlignment = v2.initialScrollAlignment
					if initialScrollAlignment ~= nil then
						hold(initialScrollAlignment)
						callback(edgeOffset(initialScrollAlignment))
						return
					end
				end
				local v = v4
				if data.dataChange ~= nil then
					if v ~= nil and edgeHolds() then
						callback(edgeOffset(v))
					end
					return
				end
				local laidOut = isLaidOut()
				local v6
				if data.contentLengthChanged and v ~= nil and edgeHolds() then
					v6 = edgeOffset(v)
				end
				if data.replaced then
					v6 = 0
				end
				if data.viewportChanged then
					local keptDistanceFromEnd = data.keptDistanceFromEnd
					if laidOut and v ~= nil and edgeHolds() then
						v6 = edgeOffset(v)
					elseif keptDistanceFromEnd ~= nil and not holdsItemTarget() then
						v6 = viewport.getContentLength() - viewport.getLength() - keptDistanceFromEnd
					end
				end
				if v6 ~= nil then
					callback(v6)
				end
				if laidOut and not flag2 and (data.replaced or data.viewportChanged or data.scrollMoved) then
					observe()
				end
			end
			elseif FFlagViewRecyclerReact08 then function(data, callback)
				if flag and hasItems() and isLaidOut() then
					flag = false

					local initialScrollAlignment = v2.initialScrollAlignment
					if initialScrollAlignment ~= nil then
						hold(initialScrollAlignment)
						callback(edgeOffset(initialScrollAlignment))
						return
					end
				end
				local v = v4
				if data.dataChange ~= nil then
					if v ~= nil and edgeHolds() then
						callback(edgeOffset(v))
					end
					return
				end
				local laidOut = isLaidOut()
				local v6
				if data.contentLengthChanged and v ~= nil and edgeHolds() then
					v6 = edgeOffset(v)
				end
				if data.replaced then
					v6 = 0
				end
				if data.viewportChanged then
					local keptDistanceFromEnd = data.keptDistanceFromEnd
					if laidOut and v ~= nil and edgeHolds() then
						v6 = edgeOffset(v)
					elseif keptDistanceFromEnd ~= nil and not holdsItemTarget() then
						v6 = viewport.getContentLength() - viewport.getLength() - keptDistanceFromEnd
					end
				end
				if v6 ~= nil then
					callback(v6)
				end
				if laidOut and (data.replaced or data.viewportChanged or data.scrollMoved) then
					observe()
				end
			end
			else nil,

		getAnchoredItem = function()
			local v = v3

			if if FFlagViewRecyclerReact084 then v ~= nil and v.kind == "itemTarget" elseif FFlagViewRecyclerReact08 then v ~= nil and v.kind == "itemTarget" else v == nil or v.kind == "viewport" and not data.shouldPreserveUserPosition() then
				local indexHint

				if FFlagViewRecyclerReact084 then
					indexHint = v.indexHint
				else
					indexHint = nil
					if FFlagViewRecyclerReact08 then
						indexHint = v.indexHint
					end
				end

				if FFlagViewRecyclerReact084 then
					if indexHint == nil then
						return nil
					end
					return table.freeze({ index = indexHint, alignment = v.alignment })
				elseif FFlagViewRecyclerReact08 then
					if indexHint == nil then
						return nil
					end
					return table.freeze({ index = indexHint, alignment = v.alignment })
				end
				return nil
			end

			local alignment = if FFlagViewRecyclerReact084 then v4 else nil

			if if FFlagViewRecyclerReact084 then viewport.getContentLength() <= viewport.getLength() else FFlagViewRecyclerReact08 then
				if FFlagViewRecyclerReact084 then
					local contentAlignment = viewport.getContentAlignment()
					if contentAlignment == ScrollAlignment.Start then
						alignment = ScrollAlignment.Start
					elseif contentAlignment == ScrollAlignment.End then
						alignment = ScrollAlignment.End
					end
				else
					alignment = v4

					if viewport.getContentLength() <= viewport.getLength() then
						local contentAlignment = viewport.getContentAlignment()
						if contentAlignment == ScrollAlignment.Start then
							alignment = ScrollAlignment.Start
						elseif contentAlignment == ScrollAlignment.End then
							alignment = ScrollAlignment.End
						end
					end
					if alignment ~= nil then
						local itemCount = data.getItemSequence().getItemCount()
						if itemCount == 0 then
							return nil
						end
						return table.freeze({
							index = if alignment == ScrollAlignment.Start then 1 else itemCount,
							alignment = alignment,
						})
					end
					if v == nil or not v2.preserveScrollPositionOnChange then
						return nil
					end
				end
			end

			if FFlagViewRecyclerReact084 then
				if alignment ~= nil then
					local itemCount = data.getItemSequence().getItemCount()
					if itemCount == 0 then
						return nil
					end
					return table.freeze({
						index = if alignment == ScrollAlignment.Start then 1 else itemCount,
						alignment = alignment,
					})
				end
				if v == nil or not v2.preserveScrollPositionOnChange then
					return nil
				end
			end
			local indexHint = v.indexHint

			if FFlagViewRecyclerReact084 then
				if indexHint ~= nil then
					return table.freeze({ index = indexHint, alignment = ScrollAlignment.Start })
				end
				return nil
			end
			if FFlagViewRecyclerReact08 then
				if indexHint == nil then
					return nil
				end
				return table.freeze({ index = indexHint, alignment = ScrollAlignment.Start })
			end
			if indexHint == nil then
				return nil
			end
			return table.freeze({
				index = indexHint,
				alignment = if v.kind == "itemTarget" then v.alignment else ScrollAlignment.Start,
			})
		end,

		dataSourceReplaced = if FFlagViewRecyclerReact084 then function()
				v3 = nil
				v4 = nil
				v5 = false
				flag = true
			end
			elseif FFlagViewRecyclerReact08 then function()
				v3 = nil
				v4 = nil
				v5 = false
				flag = true
			end
			else nil,

		reset = function()
			v3 = nil
		end,

		allowsPolicyOffset = if FFlagViewRecyclerReact084 then nil
			elseif FFlagViewRecyclerReact08 then nil
			else function(): boolean
				return v3 == nil or v3.kind == "viewport"
			end,
	}
end

return createScrollAnchor