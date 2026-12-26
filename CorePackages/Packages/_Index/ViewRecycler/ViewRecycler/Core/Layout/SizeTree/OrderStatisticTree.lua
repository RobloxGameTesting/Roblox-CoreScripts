local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecycler").Flags).FFlagViewRecyclerReact084
local ISizeTree = require(script.Parent.ISizeTree)
local WeightedOrderStatisticTree = require(script.Parent.WeightedOrderStatisticTree)

local OrderStatisticTree = {}

local function prefixSumUpTo(balanced, p: number, estimatedItemLength: number)
	if balanced == nil or p <= 0 then
		return 0
	end

	local v = WeightedOrderStatisticTree.nodeItemCount(balanced.left) + 1
	if v > p then
		return prefixSumUpTo(balanced.left, p, estimatedItemLength)
	elseif v < p then
		return WeightedOrderStatisticTree.nodeEffectiveSum(balanced.left, estimatedItemLength)
			+ (
				(if FFlagViewRecyclerReact084 then balanced.measuredSize or balanced.estimatedSize else balanced.measuredSize)
				or estimatedItemLength
			)
			+ prefixSumUpTo(balanced.right, p - v, estimatedItemLength)
	end
	return WeightedOrderStatisticTree.nodeEffectiveSum(balanced.left, estimatedItemLength)
		+ (
			(if FFlagViewRecyclerReact084 then balanced.measuredSize or balanced.estimatedSize else balanced.measuredSize)
			or estimatedItemLength
		)
end

local function rankAtPrefixSum(balanced, p: number, estimatedItemLength: number)
	if balanced == nil then
		return 0
	end

	local nodeEffectiveSum = WeightedOrderStatisticTree.nodeEffectiveSum(balanced.left, estimatedItemLength)
	if nodeEffectiveSum > p then
		return rankAtPrefixSum(balanced.left, p, estimatedItemLength)
	end

	local nodeItemCount = WeightedOrderStatisticTree.nodeItemCount(balanced.left)

	local measuredSize
	if FFlagViewRecyclerReact084 then
		measuredSize = balanced.measuredSize or balanced.estimatedSize or estimatedItemLength
	else
		measuredSize = balanced.measuredSize or estimatedItemLength
	end

	if p < nodeEffectiveSum + measuredSize then
		return nodeItemCount + 1
	end

	local result = rankAtPrefixSum(balanced.right, p - nodeEffectiveSum - measuredSize, estimatedItemLength)
	if result == 0 then
		return 0
	end
	return nodeItemCount + 1 + result
end

local function entryAtPrefixSum(balanced, p: number, estimatedItemLength: number)
	if balanced == nil then
		return 0, 0, 0
	end

	local nodeEffectiveSum = WeightedOrderStatisticTree.nodeEffectiveSum(balanced.left, estimatedItemLength)
	if nodeEffectiveSum > p then
		return entryAtPrefixSum(balanced.left, p, estimatedItemLength)
	end

	local nodeItemCount = WeightedOrderStatisticTree.nodeItemCount(balanced.left)

	local measuredSize
	if FFlagViewRecyclerReact084 then
		measuredSize = balanced.measuredSize or balanced.estimatedSize or estimatedItemLength
	else
		measuredSize = balanced.measuredSize or estimatedItemLength
	end

	if p < nodeEffectiveSum + measuredSize then
		return nodeItemCount + 1, nodeEffectiveSum, measuredSize
	end

	local v, v2, v3 = entryAtPrefixSum(balanced.right, p - nodeEffectiveSum - measuredSize, estimatedItemLength)
	if v == 0 then
		return 0, 0, 0
	end
	return nodeItemCount + 1 + v, nodeEffectiveSum + measuredSize + v2, v3
end

function OrderStatisticTree.new(value: number?)
	local balanced
	local estimatedItemLength = value or 0

	local function length() -- 6 equivalent calls inferred from this helper
		return WeightedOrderStatisticTree.nodeItemCount(balanced)
	end

	local function prefixSum(x: number)
		return if x <= 1 then 0 else prefixSumUpTo(balanced, x - 1, estimatedItemLength)
	end

	local function indexAtPrefixSum(p: number)
		local length2 = length() -- inferred equivalent call
		if length2 == 0 or p <= 0 then
			return 1
		end
		local nodeEffectiveSum = WeightedOrderStatisticTree.nodeEffectiveSum(balanced, estimatedItemLength)
		if nodeEffectiveSum <= p then
			return length2 + 1
		end
		return rankAtPrefixSum(balanced, p, estimatedItemLength)
	end

	local function getEntryAtPrefixSum(p: number)
		local length2 = length() -- inferred equivalent call
		if length2 == 0 then
			return 1, 0, 0
		elseif p <= 0 then
			if FFlagViewRecyclerReact084 then
				return 1, 0, WeightedOrderStatisticTree.unitSizeAt(balanced, 1, estimatedItemLength)
			end
			return 1, 0, WeightedOrderStatisticTree.measuredAt(balanced, 1) or estimatedItemLength
		end

		local nodeEffectiveSum = WeightedOrderStatisticTree.nodeEffectiveSum(balanced, estimatedItemLength)
		if nodeEffectiveSum <= p then
			return length2 + 1, nodeEffectiveSum, 0
		end
		return entryAtPrefixSum(balanced, p, estimatedItemLength)
	end

	local function getSize(p: number) -- 2 equivalent calls inferred from this helper
		if p < 1 or p > length() then -- inferred equivalent call
			return 0
		end

		if FFlagViewRecyclerReact084 then
			return WeightedOrderStatisticTree.unitSizeAt(balanced, p, estimatedItemLength)
		end
		return WeightedOrderStatisticTree.measuredAt(balanced, p) or estimatedItemLength
	end

	local function fillRange(p: number, p2: number, list)
		WeightedOrderStatisticTree.fillRangeFromNode(balanced, 0, 0, p, p2, estimatedItemLength, list)
		for i = #list, p2 - p + 2, -1 do
			list[i] = nil
		end
	end

	local function update(p: number, p2: number?)
		WeightedOrderStatisticTree.updateUnitAt(balanced, p, p2)
	end

	local insert = if FFlagViewRecyclerReact084
		then function(p: number, value: number?, p2: number?)
			balanced = WeightedOrderStatisticTree.insertUnitAt(balanced, p, value, p2)
		end
		else function(p: number, value: number?)
			balanced = WeightedOrderStatisticTree.insertUnitAt(balanced, p, value)
		end

	local function remove(p: number)
		balanced = WeightedOrderStatisticTree.removeUnitAt(balanced, p)
	end

	local function buildFromArray(measuredSizes)
		local list = table.create(#measuredSizes)
		for k, measuredSize in measuredSizes do
			list[k] = { itemCount = 1, measuredSize = measuredSize }
		end
		balanced = WeightedOrderStatisticTree.buildBalanced(list, 1, #list)
	end

	local setItemEstimate
	local buildFromMeasurements

	if FFlagViewRecyclerReact084 then
		function setItemEstimate(p: number, itemEstimate: number?): boolean
			if p < 1 or p > length() or WeightedOrderStatisticTree.estimatedAt(balanced, p) == itemEstimate then -- inferred equivalent call
				return false
			end
			local measuredAt = WeightedOrderStatisticTree.measuredAt(balanced, p)
			local size = getSize(p) -- inferred equivalent call

			balanced = WeightedOrderStatisticTree.removeUnitAt(balanced, p)
			balanced = WeightedOrderStatisticTree.insertUnitAt(balanced, p, measuredAt, itemEstimate)
			return getSize(p) ~= size -- inferred equivalent call
		end

		function buildFromMeasurements(count: number, callback, callback2)
			local list = table.create(count)
			for i = 1, count do
				list[i] = {
					itemCount = 1,
					measuredSize = callback(i),
					estimatedSize = if callback2 ~= nil then callback2(i) else nil,
				}
			end
			balanced = WeightedOrderStatisticTree.buildBalanced(list, 1, count)
		end
	else
		function buildFromMeasurements(count: number, callback)
			local list = table.create(count)
			for i = 1, count do
				list[i] = { itemCount = 1, measuredSize = callback(i) }
			end
			balanced = WeightedOrderStatisticTree.buildBalanced(list, 1, count)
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
		buildFromArray = buildFromArray,
		buildFromMeasurements = buildFromMeasurements,
		toArray = function()
			local array = table.create(length())
			WeightedOrderStatisticTree.appendToArray(balanced, array, estimatedItemLength)
			return array
		end,
		setEstimatedItemLength = function(estimatedItemLength2: number): boolean
			local flag = estimatedItemLength ~= estimatedItemLength2
				and (if FFlagViewRecyclerReact084 then WeightedOrderStatisticTree.nodeFixedCount else WeightedOrderStatisticTree.nodeMeasuredCount)(
					balanced
				) < length() -- inferred equivalent call

			estimatedItemLength = estimatedItemLength2
			return flag
		end,
		getEstimatedItemLength = function()
			return estimatedItemLength
		end,
		getMeasuredItemCount = function()
			return WeightedOrderStatisticTree.nodeMeasuredCount(balanced)
		end,
		prefersIncremental = function(x: number): boolean
			local length2 = length() -- inferred equivalent call
			if length2 == 0 then
				return false
			end
			return length2 / math.log(length2, 2) > x
		end,
		length = length,
		totalSum = function()
			return WeightedOrderStatisticTree.nodeEffectiveSum(balanced, estimatedItemLength)
		end,
	}
end

return OrderStatisticTree