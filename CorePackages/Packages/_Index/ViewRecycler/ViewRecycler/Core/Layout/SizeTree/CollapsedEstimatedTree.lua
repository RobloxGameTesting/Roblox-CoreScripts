local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecycler").Flags).FFlagViewRecyclerReact084
local ISizeTree = require(script.Parent.ISizeTree)
local WeightedOrderStatisticTree = require(script.Parent.WeightedOrderStatisticTree)

local CollapsedEstimatedTree = {}

local isSameRun
if FFlagViewRecyclerReact084 then
	function isSameRun(a, b): boolean
		return a.measuredSize == nil and b.measuredSize == nil and a.estimatedSize == b.estimatedSize
	end
end

local function concatenateMergingUnmeasured(p, p2)
	if p == nil then
		return p2
	elseif p2 == nil then
		return p
	end

	local v, v2 = WeightedOrderStatisticTree.popMaximum(p)
	local v3, v4 = WeightedOrderStatisticTree.popMinimum(p2)

	if if FFlagViewRecyclerReact084 then isSameRun(v2, v4) else v2.measuredSize == nil and v4.measuredSize == nil then
		return WeightedOrderStatisticTree.join(
			v,
			if FFlagViewRecyclerReact084 then WeightedOrderStatisticTree.newNode(
				v2.itemCount + v4.itemCount,
				nil,
				v2.estimatedSize
			) else WeightedOrderStatisticTree.newNode(v2.itemCount + v4.itemCount, nil),
			v3
		)
	end
	return WeightedOrderStatisticTree.concatenate(
		WeightedOrderStatisticTree.join(v, v2, nil),
		WeightedOrderStatisticTree.join(nil, v4, v3)
	)
end

local concatenatePieces, growUnmeasuredRun

if FFlagViewRecyclerReact084 then
	function concatenatePieces(p, p2: number, p3, p4: number, p5, p6: number?)
		local v = p
		if p2 > 0 then
			v = concatenateMergingUnmeasured(v, WeightedOrderStatisticTree.newNode(p2, nil, p6))
		end
		v = concatenateMergingUnmeasured(v, p3)
		if p4 > 0 then
			v = concatenateMergingUnmeasured(v, WeightedOrderStatisticTree.newNode(p4, nil, p6))
		end
		return (concatenateMergingUnmeasured(v, p5))
	end

	function growUnmeasuredRun(state, p: number, estimatedSize: number?)
		if state == nil then
			return nil, false
		end

		local nodeItemCount = WeightedOrderStatisticTree.nodeItemCount(state.left)
		if nodeItemCount >= p then
			local left, v = growUnmeasuredRun(state.left, p, estimatedSize)
			state.left = left
			if v then
				WeightedOrderStatisticTree.refresh(state)
			end
			return state, v
		elseif p > nodeItemCount + state.itemCount then
			local right, v = growUnmeasuredRun(state.right, p - nodeItemCount - state.itemCount, estimatedSize)
			state.right = right
			if v then
				WeightedOrderStatisticTree.refresh(state)
			end
			return state, v
		elseif state.measuredSize == nil and state.estimatedSize == estimatedSize then
			state.itemCount += 1
			WeightedOrderStatisticTree.refresh(state)
			return state, true
		end

		return state, false
	end
else
	function concatenatePieces(p, p2: number, p3, p4: number, p5)
		local v = p
		if p2 > 0 then
			v = concatenateMergingUnmeasured(v, WeightedOrderStatisticTree.newNode(p2, nil))
		end
		v = concatenateMergingUnmeasured(v, p3)
		if p4 > 0 then
			v = concatenateMergingUnmeasured(v, WeightedOrderStatisticTree.newNode(p4, nil))
		end
		return (concatenateMergingUnmeasured(v, p5))
	end

	function growUnmeasuredRun(state, p: number)
		if state == nil then
			return nil, false
		end

		local nodeItemCount = WeightedOrderStatisticTree.nodeItemCount(state.left)
		if nodeItemCount >= p then
			local left, v = growUnmeasuredRun(state.left, p)
			state.left = left
			if v then
				WeightedOrderStatisticTree.refresh(state)
			end
			return state, v
		elseif p > nodeItemCount + state.itemCount then
			local right, v = growUnmeasuredRun(state.right, p - nodeItemCount - state.itemCount)
			state.right = right
			if v then
				WeightedOrderStatisticTree.refresh(state)
			end
			return state, v
		elseif state.measuredSize == nil then
			state.itemCount += 1
			WeightedOrderStatisticTree.refresh(state)
			return state, true
		end

		return state, false
	end
end

local function shrinkUnmeasuredRun(node, p: number)
	if node == nil then
		return nil, false
	end

	local nodeItemCount = WeightedOrderStatisticTree.nodeItemCount(node.left)
	if nodeItemCount >= p then
		local left, v = shrinkUnmeasuredRun(node.left, p)
		node.left = left
		if v then
			WeightedOrderStatisticTree.refresh(node)
		end
		return node, v
	elseif p > nodeItemCount + node.itemCount then
		local right, v = shrinkUnmeasuredRun(node.right, p - nodeItemCount - node.itemCount)
		node.right = right
		if v then
			WeightedOrderStatisticTree.refresh(node)
		end
		return node, v
	elseif node.measuredSize == nil and node.itemCount > 1 then
		node.itemCount -= 1
		WeightedOrderStatisticTree.refresh(node)
		return node, true
	end

	return node, false
end

local function mergeAdjacentUnmeasured(state)
	if state.measuredSize == nil then
		if state.left ~= nil then
			local left, v = WeightedOrderStatisticTree.popMaximum(state.left)
			if if FFlagViewRecyclerReact084 then isSameRun(state, v) else v.measuredSize == nil then
				state.itemCount += v.itemCount
				state.left = left
			else
				state.left = WeightedOrderStatisticTree.join(left, v, nil)
			end
		end
		if state.right ~= nil then
			local right, v = WeightedOrderStatisticTree.popMinimum(state.right)
			if if FFlagViewRecyclerReact084 then isSameRun(state, v) else v.measuredSize == nil then
				state.itemCount += v.itemCount
				state.right = right
			else
				state.right = WeightedOrderStatisticTree.join(nil, v, right)
			end
		end
	end
	return WeightedOrderStatisticTree.balance(state)
end

local function measureAt(node, x: number, measuredSize: number)
	if node == nil then
		return nil
	end

	local nodeItemCount = WeightedOrderStatisticTree.nodeItemCount(node.left)
	if nodeItemCount >= x then
		node.left = measureAt(node.left, x, measuredSize)
		return mergeAdjacentUnmeasured(node)
	elseif x > nodeItemCount + node.itemCount then
		node.right = measureAt(node.right, x - nodeItemCount - node.itemCount, measuredSize)
		return mergeAdjacentUnmeasured(node)
	elseif node.itemCount == 1 then
		node.measuredSize = measuredSize
		return mergeAdjacentUnmeasured(node)
	end

	local difference = x - nodeItemCount

	if FFlagViewRecyclerReact084 then
		return concatenatePieces(
			node.left,
			difference - 1,
			WeightedOrderStatisticTree.newNode(1, measuredSize, node.estimatedSize),
			node.itemCount - difference,
			node.right,
			node.estimatedSize
		)
	end
	return concatenatePieces(
		node.left,
		difference - 1,
		WeightedOrderStatisticTree.newNode(1, measuredSize),
		node.itemCount - difference,
		node.right
	)
end

local function unmeasureAt(node, p: number)
	if node == nil then
		return nil
	end

	local nodeItemCount = WeightedOrderStatisticTree.nodeItemCount(node.left)
	if nodeItemCount >= p then
		node.left = unmeasureAt(node.left, p)
	elseif p > nodeItemCount + node.itemCount then
		node.right = unmeasureAt(node.right, p - nodeItemCount - node.itemCount)
	else
		assert(node.itemCount == 1, "CollapsedEstimatedTree: unmeasure requires a unit node")
		node.measuredSize = nil
	end
	return mergeAdjacentUnmeasured(node)
end

local insertMeasuredAt

if FFlagViewRecyclerReact084 then
	function insertMeasuredAt(state, value: number, p: number, p2: number?)
		if state == nil then
			return WeightedOrderStatisticTree.newNode(1, p, p2)
		end

		local nodeItemCount = WeightedOrderStatisticTree.nodeItemCount(state.left)
		if nodeItemCount >= value then
			state.left = insertMeasuredAt(state.left, value, p, p2)
			return mergeAdjacentUnmeasured(state)
		elseif value > nodeItemCount + state.itemCount then
			state.right = insertMeasuredAt(state.right, value - nodeItemCount - state.itemCount, p, p2)
			return mergeAdjacentUnmeasured(state)
		elseif state.measuredSize ~= nil then
			local left = state.left
			local right = state.right
			state.left = nil
			state.right = nil
			WeightedOrderStatisticTree.refresh(state)
			return concatenatePieces(
				left,
				0,
				WeightedOrderStatisticTree.newNode(1, p, p2),
				0,
				WeightedOrderStatisticTree.concatenate(state, right)
			)
		end

		local difference = value - nodeItemCount
		return concatenatePieces(
			state.left,
			difference - 1,
			WeightedOrderStatisticTree.newNode(1, p, p2),
			state.itemCount - difference + 1,
			state.right,
			state.estimatedSize
		)
	end
else
	function insertMeasuredAt(state, x: number, y: number)
		if state == nil then
			return WeightedOrderStatisticTree.newNode(1, y)
		end

		local nodeItemCount = WeightedOrderStatisticTree.nodeItemCount(state.left)
		if nodeItemCount >= x then
			state.left = insertMeasuredAt(state.left, x, y)
			return mergeAdjacentUnmeasured(state)
		elseif x > nodeItemCount + state.itemCount then
			state.right = insertMeasuredAt(state.right, x - nodeItemCount - state.itemCount, y)
			return mergeAdjacentUnmeasured(state)
		elseif state.measuredSize ~= nil then
			local left = state.left
			local right = state.right
			state.left = nil
			state.right = nil
			WeightedOrderStatisticTree.refresh(state)
			return concatenatePieces(
				left,
				0,
				WeightedOrderStatisticTree.newNode(1, y),
				0,
				WeightedOrderStatisticTree.concatenate(state, right)
			)
		end

		local difference = x - nodeItemCount
		return concatenatePieces(
			state.left,
			difference - 1,
			WeightedOrderStatisticTree.newNode(1, y),
			state.itemCount - difference + 1,
			state.right
		)
	end
end

function CollapsedEstimatedTree.new(value: number?)
	local v
	local estimatedItemLength = value or 0

	local function length() -- 10 equivalent calls inferred from this helper
		return WeightedOrderStatisticTree.nodeItemCount(v)
	end

	local function prefixSum(x: number)
		return if x <= 1 then 0 else WeightedOrderStatisticTree.prefixSumUpTo(v, x - 1, estimatedItemLength)
	end

	local function indexAtPrefixSum(p: number)
		local length2 = length() -- inferred equivalent call
		if length2 == 0 or p <= 0 then
			return 1
		end
		local nodeEffectiveSum = WeightedOrderStatisticTree.nodeEffectiveSum(v, estimatedItemLength)
		if nodeEffectiveSum <= p then
			return length2 + 1
		end
		local entryAtPrefixSum = WeightedOrderStatisticTree.entryAtPrefixSum(v, p, estimatedItemLength)
		return entryAtPrefixSum
	end

	local function getEntryAtPrefixSum(p: number)
		local length2 = length() -- inferred equivalent call
		if length2 == 0 then
			return 1, 0, 0
		elseif p <= 0 then
			if FFlagViewRecyclerReact084 then
				return 1, 0, WeightedOrderStatisticTree.unitSizeAt(v, 1, estimatedItemLength)
			end
			return 1, 0, WeightedOrderStatisticTree.measuredAt(v, 1) or estimatedItemLength
		end

		local nodeEffectiveSum = WeightedOrderStatisticTree.nodeEffectiveSum(v, estimatedItemLength)
		if nodeEffectiveSum <= p then
			return length2 + 1, nodeEffectiveSum, 0
		end
		return WeightedOrderStatisticTree.entryAtPrefixSum(v, p, estimatedItemLength)
	end

	local function getSize(p: number) -- 2 equivalent calls inferred from this helper
		if p < 1 or p > length() then -- inferred equivalent call
			return 0
		end

		if FFlagViewRecyclerReact084 then
			return WeightedOrderStatisticTree.unitSizeAt(v, p, estimatedItemLength)
		end
		return WeightedOrderStatisticTree.measuredAt(v, p) or estimatedItemLength
	end

	local function fillRange(p: number, p2: number, list)
		WeightedOrderStatisticTree.fillRangeFromNode(v, 0, 0, p, p2, estimatedItemLength, list)
		for i = #list, p2 - p + 2, -1 do
			list[i] = nil
		end
	end

	local function update(p: number, measuredSize: number?)
		if p < 1 or p > length() then -- inferred equivalent call
			return
		end
		local measuredAt = WeightedOrderStatisticTree.measuredAt(v, p)
		if measuredAt ~= nil and measuredSize ~= nil then
			v = WeightedOrderStatisticTree.updateAt(v, p, measuredSize)
		elseif measuredAt == nil and measuredSize ~= nil then
			v = measureAt(v, p, measuredSize)
		elseif measuredAt ~= nil and measuredSize == nil then
			v = unmeasureAt(v, p)
		end
	end

	local insert = if FFlagViewRecyclerReact084
		then function(p: number, value: number?, p2: number?)
			local length2 = length() -- inferred equivalent call
			if length2 == 0 then
				v = WeightedOrderStatisticTree.newNode(1, value, p2)
				return
			elseif value == nil then
				if length2 >= p then
					local v2
					v, v2 = growUnmeasuredRun(v, p, p2)
					if v2 then
						return
					end
				end
				if p > 1 then
					local v2
					v, v2 = growUnmeasuredRun(v, p - 1, p2)
					if v2 then
						return
					end
				end
				local splitByItems, v2 = WeightedOrderStatisticTree.splitByItems(v, p - 1)
				v = concatenateMergingUnmeasured(
					concatenateMergingUnmeasured(splitByItems, WeightedOrderStatisticTree.newNode(1, nil, p2)),
					v2
				)
				return
			end

			v = insertMeasuredAt(v, p, value, p2)
		end
		else function(p: number, value: number?)
			local length2 = length() -- inferred equivalent call
			if length2 == 0 then
				v = WeightedOrderStatisticTree.newNode(1, value)
				return
			elseif value == nil then
				if length2 >= p then
					local v2
					v, v2 = growUnmeasuredRun(v, p)
					if v2 then
						return
					end
				end
				if p > 1 then
					local v2
					v, v2 = growUnmeasuredRun(v, p - 1)
					if v2 then
						return
					end
				end
				local splitByItems, v2 = WeightedOrderStatisticTree.splitByItems(v, p - 1)
				v = concatenateMergingUnmeasured(
					concatenateMergingUnmeasured(splitByItems, WeightedOrderStatisticTree.newNode(1, nil)),
					v2
				)
				return
			end

			v = insertMeasuredAt(v, p, value)
		end

	local function remove(p: number)
		if p < 1 or p > length() then -- inferred equivalent call
			return
		end
		local v2
		v, v2 = shrinkUnmeasuredRun(v, p)
		if v2 then
			return
		end
		local splitByItems, v3 = WeightedOrderStatisticTree.splitByItems(v, p - 1)
		local _, v4 = WeightedOrderStatisticTree.splitByItems(v3, 1)
		v = concatenateMergingUnmeasured(splitByItems, v4)
	end

	local setItemEstimate
	local buildFromMeasurements

	if FFlagViewRecyclerReact084 then
		function setItemEstimate(p: number, itemEstimate: number?): boolean
			if p < 1 or p > length() or WeightedOrderStatisticTree.estimatedAt(v, p) == itemEstimate then -- inferred equivalent call
				return false
			end
			local measuredAt = WeightedOrderStatisticTree.measuredAt(v, p)
			local size = getSize(p) -- inferred equivalent call

			remove(p)
			insert(p, measuredAt, itemEstimate)
			return getSize(p) ~= size -- inferred equivalent call
		end

		function buildFromMeasurements(count: number, callback, callback2)
			local list = {}
			for i = 1, count do
				local measuredSize = callback(i)
				local estimatedSize = if callback2 ~= nil then callback2(i) else nil
				local item = list[#list]
				if
					measuredSize == nil
					and item ~= nil
					and item.measuredSize == nil
					and item.estimatedSize == estimatedSize
				then
					item.itemCount += 1
				else
					table.insert(list, { itemCount = 1, measuredSize = measuredSize, estimatedSize = estimatedSize })
				end
			end
			v = WeightedOrderStatisticTree.buildBalanced(list, 1, #list)
		end
	else
		function buildFromMeasurements(count: number, callback)
			local list = {}
			for i = 1, count do
				local measuredSize = callback(i)
				local item = list[#list]
				if measuredSize == nil and item ~= nil and item.measuredSize == nil then
					item.itemCount += 1
				else
					table.insert(list, { itemCount = 1, measuredSize = measuredSize })
				end
			end
			v = WeightedOrderStatisticTree.buildBalanced(list, 1, #list)
		end
	end

	return {
		prefixSum = prefixSum,
		indexAtPrefixSum = indexAtPrefixSum,
		entryAtPrefixSum = getEntryAtPrefixSum,
		getSize = getSize,
		fillRange = fillRange,
		update = update,
		insert = insert,
		remove = remove,
		setItemEstimate = if FFlagViewRecyclerReact084 then setItemEstimate else nil,
		buildFromArray = function(measuredSizes)
			local list = table.create(#measuredSizes)
			for k, measuredSize in measuredSizes do
				list[k] = { itemCount = 1, measuredSize = measuredSize }
			end
			v = WeightedOrderStatisticTree.buildBalanced(list, 1, #list)
		end,
		buildFromMeasurements = buildFromMeasurements,
		toArray = function()
			local array = table.create(length())
			WeightedOrderStatisticTree.appendToArray(v, array, estimatedItemLength)
			return array
		end,
		setEstimatedItemLength = function(estimatedItemLength2: number): boolean
			local flag = estimatedItemLength ~= estimatedItemLength2
				and (if FFlagViewRecyclerReact084 then WeightedOrderStatisticTree.nodeFixedCount else WeightedOrderStatisticTree.nodeMeasuredCount)(
					v
				) < length() -- inferred equivalent call

			estimatedItemLength = estimatedItemLength2
			return flag
		end,
		getEstimatedItemLength = function()
			return estimatedItemLength
		end,
		getMeasuredItemCount = function()
			return WeightedOrderStatisticTree.nodeMeasuredCount(v)
		end,
		prefersIncremental = function(x: number): boolean
			local length2 = length() -- inferred equivalent call
			if length2 == 0 then
				return false
			end
			return x * math.log(math.max(WeightedOrderStatisticTree.nodeCount(v), 2), 2) < length2
		end,
		length = length,
		totalSum = function()
			return WeightedOrderStatisticTree.nodeEffectiveSum(v, estimatedItemLength)
		end,
		getNodeCount = function()
			return WeightedOrderStatisticTree.nodeCount(v)
		end,
	}
end

return CollapsedEstimatedTree