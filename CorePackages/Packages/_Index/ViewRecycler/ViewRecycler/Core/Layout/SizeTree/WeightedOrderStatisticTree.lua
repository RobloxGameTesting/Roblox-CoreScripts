local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecycler").Flags).FFlagViewRecyclerReact084
local WeightedOrderStatisticTree = {}

local function nodeHeight(p) -- 12 equivalent calls inferred from this helper
	return if p == nil then 0 else p.height
end

local function nodeItemCount(p) -- 14 equivalent calls inferred from this helper
	return if p == nil then 0 else p.subtreeItemCount
end

local function nodeMeasuredCount(p) -- 2 equivalent calls inferred from this helper
	return if p == nil then 0 else p.subtreeMeasuredCount
end

local nodeFixedCount, nodeMeasuredSum
if FFlagViewRecyclerReact084 then
	function nodeFixedCount(p)
		return if p == nil then 0 else p.subtreeFixedCount
	end
else
	function nodeMeasuredSum(p)
		return if p == nil then 0 else p.subtreeMeasuredSum
	end
end

local function nodeCount(p) -- 2 equivalent calls inferred from this helper
	return if p == nil then 0 else p.subtreeNodeCount
end

local function nodeEffectiveSum(left, p: number) -- 3 equivalent calls inferred from this helper
	if left == nil then
		return 0
	end
	return (if FFlagViewRecyclerReact084 then left.subtreeFixedSum else left.subtreeMeasuredSum)
		+ (
			left.subtreeItemCount
			- (if FFlagViewRecyclerReact084 then left.subtreeFixedCount else left.subtreeMeasuredCount)
		)
			* p
end

local unitSize
if FFlagViewRecyclerReact084 then
	function unitSize(node, p: number)
		return node.measuredSize or node.estimatedSize or p
	end
end

local function ownEffectiveSum(node, p: number) -- 2 equivalent calls inferred from this helper
	if node.measuredSize == nil then
		return node.itemCount * (FFlagViewRecyclerReact084 and node.estimatedSize or p)
	end
	return node.measuredSize
end

local function refresh(state)
	local itemCount, measuredSize
	if FFlagViewRecyclerReact084 then
		itemCount = state.itemCount
		measuredSize = state.measuredSize
	end
	assert(
		(if FFlagViewRecyclerReact084 then itemCount else state.itemCount) >= 1,
		"WeightedOrderStatisticTree: node itemCount must be positive"
	)

	assert(
		(if FFlagViewRecyclerReact084 then measuredSize else state.measuredSize) == nil
			or (if FFlagViewRecyclerReact084 then itemCount else state.itemCount) == 1,
		"WeightedOrderStatisticTree: measured nodes must represent exactly one item"
	)

	local v, sum, subtreeFixedCount, subtreeFixedSum, sum2, height, height2
	if FFlagViewRecyclerReact084 then
		v = itemCount
		sum = 0
		subtreeFixedCount = 0
		subtreeFixedSum = 0
		sum2 = 1
		height = 0
		height2 = 0
		if measuredSize ~= nil then
			sum = 1
			subtreeFixedCount = 1
			subtreeFixedSum = measuredSize
		else
			local estimatedSize = state.estimatedSize
			if estimatedSize ~= nil then
				subtreeFixedCount = itemCount
				subtreeFixedSum = itemCount * estimatedSize
			end
		end
		local left = state.left
		if left ~= nil then
			v += left.subtreeItemCount
			sum += left.subtreeMeasuredCount
			subtreeFixedCount += left.subtreeFixedCount
			subtreeFixedSum += left.subtreeFixedSum
			sum2 += left.subtreeNodeCount
			height = left.height
		end
		local right = state.right
		if right ~= nil then
			v += right.subtreeItemCount
			sum += right.subtreeMeasuredCount
			subtreeFixedCount += right.subtreeFixedCount
			subtreeFixedSum += right.subtreeFixedSum
			sum2 += right.subtreeNodeCount
			height2 = right.height
		end
	end
	if FFlagViewRecyclerReact084 then
		state.subtreeItemCount = v
	else
		state.subtreeItemCount = nodeItemCount(state.left) + state.itemCount + nodeItemCount(state.right) -- inferred equivalent call
	end

	if FFlagViewRecyclerReact084 then
		state.subtreeMeasuredCount = sum
	else
		state.subtreeMeasuredCount = nodeMeasuredCount(state.left) -- inferred equivalent call
			+ (state.measuredSize == nil and 0 or 1)
			+ nodeMeasuredCount(state.right) -- inferred equivalent call
	end

	if FFlagViewRecyclerReact084 then
		state.subtreeFixedCount = subtreeFixedCount
		state.subtreeFixedSum = subtreeFixedSum
	else
		state.subtreeMeasuredSum = nodeMeasuredSum(state.left)
			+ (state.measuredSize or 0)
			+ nodeMeasuredSum(state.right)
	end
	if FFlagViewRecyclerReact084 then
		state.subtreeNodeCount = sum2
	else
		state.subtreeNodeCount = nodeCount(state.left) + 1 + nodeCount(state.right) -- inferred equivalent call
	end

	state.height = 1
		+ (if FFlagViewRecyclerReact084 then (if height > height2 then height else height2) else math.max(nodeHeight(state.left), nodeHeight(state.right))) -- inferred equivalent call
end

local newNode = if FFlagViewRecyclerReact084
	then function(p: number, measuredSize: number?, estimatedSize: number?)
		local state = {
			itemCount = p,
			measuredSize = measuredSize,
			estimatedSize = estimatedSize,
			subtreeItemCount = p,
			subtreeMeasuredCount = 0,
			subtreeFixedCount = 0,
			subtreeFixedSum = 0,
			subtreeNodeCount = 1,
			height = 1,
			left = nil,
			right = nil,
		}
		refresh(state)
		return state
	end
	else function(p: number, value: number?)
		local state = {
			itemCount = p,
			measuredSize = value,
			subtreeItemCount = p,
			subtreeMeasuredCount = if value == nil then 0 else 1,
			subtreeMeasuredSum = value or 0,
			subtreeNodeCount = 1,
			height = 1,
			left = nil,
			right = nil,
		}
		refresh(state)
		return state
	end

local function rotateRight(right) -- 2 equivalent calls inferred from this helper
	local left = right.left
	right.left = left.right
	left.right = right
	refresh(right)
	refresh(left)
	return left
end

local function rotateLeft(left) -- 2 equivalent calls inferred from this helper
	local right = left.right
	left.right = right.left
	right.left = left
	refresh(left)
	refresh(right)
	return right
end

local function balance(state)
	refresh(state)
	local difference = nodeHeight(state.left) - nodeHeight(state.right) -- inferred equivalent call
	if difference > 1 then
		local left = state.left
		if nodeHeight(left.left) < nodeHeight(left.right) then -- inferred equivalent call
			state.left = rotateLeft(left) -- inferred equivalent call
		end

		return rotateRight(state) -- inferred equivalent call
	elseif difference < -1 then
		local right = state.right
		if nodeHeight(right.right) < nodeHeight(right.left) then -- inferred equivalent call
			state.right = rotateRight(right) -- inferred equivalent call
		end

		return rotateLeft(state) -- inferred equivalent call
	end

	return state
end

local function join(left, state, right)
	if nodeHeight(left) > nodeHeight(right) + 1 then -- inferred equivalent call
		left.right = join(left.right, state, right)
		return balance(left)
	elseif nodeHeight(right) > nodeHeight(left) + 1 then -- inferred equivalent call
		right.left = join(left, state, right.left)
		return balance(right)
	end
	state.left = left
	state.right = right
	return balance(state)
end

local function popMinimum(node) -- 1 equivalent call inferred from this helper
	if node.left == nil then
		local right = node.right
		node.left = nil
		node.right = nil
		refresh(node)
		return right, node
	end
	local left, v = popMinimum(node.left)
	node.left = left
	return balance(node), v
end

local function popMaximum(right)
	if right.right == nil then
		local left = right.left
		right.left = nil
		right.right = nil
		refresh(right)
		return left, right
	end
	local right2, v = popMaximum(right.right)
	right.right = right2
	return balance(right), v
end

local function concatenate(left, node) -- 5 equivalent calls inferred from this helper
	if left == nil then
		return node
	elseif node == nil then
		return left
	end
	local right, state = popMinimum(node) -- inferred equivalent call
	return join(left, state, right)
end

local function splitByItems(node, p: number)
	if node == nil then
		return nil, nil
	end

	local nodeItemCount2 = nodeItemCount(node.left) -- inferred equivalent call
	local sum = nodeItemCount2 + node.itemCount
	if nodeItemCount2 > p then
		local v, left = splitByItems(node.left, p)
		node.left = left
		return v, balance(node)
	elseif sum < p then
		local right, v = splitByItems(node.right, p - sum)
		node.right = right
		return balance(node), v
	elseif p == nodeItemCount2 then
		local left = node.left
		local right = node.right
		node.left = nil
		node.right = nil
		refresh(node)
		return left, concatenate(node, right) -- inferred equivalent call
	elseif p == sum then
		local left = node.left
		local right = node.right
		node.left = nil
		node.right = nil
		refresh(node)
		return concatenate(left, node), right -- inferred equivalent call
	end

	assert(node.measuredSize == nil, "WeightedOrderStatisticTree: cannot split a measured node")
	local difference = p - nodeItemCount2
	local difference2 = node.itemCount - difference

	return
		if FFlagViewRecyclerReact084 then concatenate(node.left, newNode(difference, nil, node.estimatedSize)) else concatenate(node.left, newNode(difference, nil)), -- inferred equivalent call
		concatenate( -- inferred equivalent call
			if FFlagViewRecyclerReact084 then newNode(difference2, nil, node.estimatedSize) else newNode(difference2, nil),
			node.right
		)
end

local insertUnitAt

if FFlagViewRecyclerReact084 then
	function insertUnitAt(state, value: number, p: number?, p2: number?)
		if state == nil then
			return newNode(1, p, p2)
		end

		local v = nodeItemCount(state.left) + 1 -- inferred equivalent call
		if v >= value then
			state.left = insertUnitAt(state.left, value, p, p2)
		else
			state.right = insertUnitAt(state.right, value - v, p, p2)
		end
		return balance(state)
	end
else
	function insertUnitAt(state, x: number, y: number?)
		if state == nil then
			return newNode(1, y)
		end

		local v = nodeItemCount(state.left) + 1 -- inferred equivalent call
		if v >= x then
			state.left = insertUnitAt(state.left, x, y)
		else
			state.right = insertUnitAt(state.right, x - v, y)
		end
		return balance(state)
	end
end

local function findMin(right) -- 1 equivalent call inferred from this helper
	return if right.left ~= nil then findMin(right.left) else right
end

local function removeUnitAt(node, p: number)
	if node == nil then
		return nil
	end

	local v = nodeItemCount(node.left) + 1 -- inferred equivalent call
	if v > p then
		node.left = removeUnitAt(node.left, p)
	elseif v < p then
		node.right = removeUnitAt(node.right, p - v)
	elseif node.left == nil then
		return node.right
	elseif node.right == nil then
		return node.left
	else
		local min = findMin(node.right) -- inferred equivalent call
		node.measuredSize = min.measuredSize

		if FFlagViewRecyclerReact084 then
			node.estimatedSize = min.estimatedSize
		end
		node.itemCount = min.itemCount
		node.right = removeUnitAt(node.right, 1)
	end
	return balance(node)
end

local function updateUnitAt(node, x: number, measuredSize: number?)
	if node == nil then
		return
	end

	local v = nodeItemCount(node.left) + 1 -- inferred equivalent call
	if v > x then
		updateUnitAt(node.left, x, measuredSize)
	elseif v < x then
		updateUnitAt(node.right, x - v, measuredSize)
	else
		node.measuredSize = measuredSize
	end
	refresh(node)
end

local function updateAt(node, x: number, measuredSize: number?)
	if node == nil then
		return nil
	end
	local nodeItemCount2 = nodeItemCount(node.left) -- inferred equivalent call
	if nodeItemCount2 >= x then
		node.left = updateAt(node.left, x, measuredSize)
	elseif x > nodeItemCount2 + node.itemCount then
		node.right = updateAt(node.right, x - nodeItemCount2 - node.itemCount, measuredSize)
	else
		assert(node.itemCount == 1, "WeightedOrderStatisticTree: in-place update requires a unit node")
		node.measuredSize = measuredSize
	end
	refresh(node)
	return node
end

local function measuredAt(node, p: number)
	if node == nil then
		return nil
	end
	local nodeItemCount2 = nodeItemCount(node.left) -- inferred equivalent call
	if nodeItemCount2 >= p then
		return measuredAt(node.left, p)
	elseif p > nodeItemCount2 + node.itemCount then
		return measuredAt(node.right, p - nodeItemCount2 - node.itemCount)
	end
	return node.measuredSize
end

local unitSizeAt, estimatedAt
if FFlagViewRecyclerReact084 then
	function unitSizeAt(node, x: number, y: number)
		if node == nil then
			return y
		end
		local nodeItemCount2 = nodeItemCount(node.left) -- inferred equivalent call
		if nodeItemCount2 >= x then
			return unitSizeAt(node.left, x, y)
		elseif x > nodeItemCount2 + node.itemCount then
			return unitSizeAt(node.right, x - nodeItemCount2 - node.itemCount, y)
		end
		return unitSize(node, y)
	end

	function estimatedAt(node, p: number)
		if node == nil then
			return nil
		end
		local nodeItemCount2 = nodeItemCount(node.left) -- inferred equivalent call
		if nodeItemCount2 >= p then
			return estimatedAt(node.left, p)
		elseif p > nodeItemCount2 + node.itemCount then
			return estimatedAt(node.right, p - nodeItemCount2 - node.itemCount)
		end
		return node.estimatedSize
	end
end

local function prefixSumUpTo(node, p: number, p2: number)
	if node == nil or p <= 0 then
		return 0
	end
	local nodeItemCount2 = nodeItemCount(node.left) -- inferred equivalent call
	if nodeItemCount2 >= p then
		return prefixSumUpTo(node.left, p, p2)
	end

	local min = math.min(node.itemCount, p - nodeItemCount2)
	local v
	if node.measuredSize == nil then
		v = min * (FFlagViewRecyclerReact084 and node.estimatedSize or p2)
	else
		v = node.measuredSize
	end
	local sum = nodeEffectiveSum(node.left, p2) + v -- inferred equivalent call
	if p <= nodeItemCount2 + node.itemCount then
		return sum
	end
	return sum + prefixSumUpTo(node.right, p - nodeItemCount2 - node.itemCount, p2)
end

local function entryAtPrefixSum(node, p: number, p2: number)
	if node == nil then
		return 0, 0, 0
	end
	local nodeEffectiveSum2 = nodeEffectiveSum(node.left, p2) -- inferred equivalent call
	if nodeEffectiveSum2 > p then
		return entryAtPrefixSum(node.left, p, p2)
	end

	local nodeItemCount2 = nodeItemCount(node.left) -- inferred equivalent call
	local ownEffectiveSum2 = ownEffectiveSum(node, p2) -- inferred equivalent call
	if p < nodeEffectiveSum2 + ownEffectiveSum2 then
		if node.measuredSize ~= nil then
			return nodeItemCount2 + 1, nodeEffectiveSum2, node.measuredSize
		end

		local estimatedSize
		if FFlagViewRecyclerReact084 then
			estimatedSize = node.estimatedSize or p2
		end

		local rounded = math.floor((p - nodeEffectiveSum2) / (if FFlagViewRecyclerReact084 then estimatedSize else p2))
		return
			nodeItemCount2 + rounded + 1,
			nodeEffectiveSum2 + rounded * (if FFlagViewRecyclerReact084 then estimatedSize else p2),
			if FFlagViewRecyclerReact084 then estimatedSize else p2
	end

	local v, v2, v3 = entryAtPrefixSum(node.right, p - nodeEffectiveSum2 - ownEffectiveSum2, p2)
	if v == 0 then
		return 0, 0, 0
	end
	return nodeItemCount2 + node.itemCount + v, nodeEffectiveSum2 + ownEffectiveSum2 + v2, v3
end

local function fillRangeFromNode(node, p: number, p2: number, p3: number, p4: number, p5: number, list)
	if node == nil then
		return
	end
	local nodeItemCount2 = nodeItemCount(node.left) -- inferred equivalent call
	local v = p + nodeItemCount2 + 1
	local v2 = v + node.itemCount - 1
	local sum = p2 + nodeEffectiveSum(node.left, p5) -- inferred equivalent call

	if v > p3 then
		fillRangeFromNode(node.left, p, p2, p3, p4, p5, list)
	end

	local start = math.max(p3, v)
	local limit = math.min(p4, v2)
	if start <= limit then
		local length
		if FFlagViewRecyclerReact084 then
			length = unitSize(node, p5)
		else
			length = node.measuredSize or p5
		end

		for i = start, limit do
			local index = i - p3 + 1
			local item = list[index]
			if item == nil then
				item = { startOffset = 0, length = 0 }
				list[index] = item
			end
			item.startOffset = sum + (i - v) * length
			item.length = length
		end
	end

	if v2 < p4 then
		fillRangeFromNode(
			node.right,
			v2,
			sum + ownEffectiveSum(node, p5), -- inferred equivalent call
			p3,
			p4,
			p5,
			list
		)
	end
end

local function buildBalanced(dict, p: number, p2: number)
	if p > p2 then
		return nil
	end
	local v = (p + p2) // 2
	local entry = dict[v]

	local state
	if FFlagViewRecyclerReact084 then
		state = newNode(entry.itemCount, entry.measuredSize, entry.estimatedSize)
	else
		state = newNode(entry.itemCount, entry.measuredSize)
	end

	state.left = buildBalanced(dict, p, v - 1)
	state.right = buildBalanced(dict, v + 1, p2)
	refresh(state)
	return state
end

local function appendToArray(node, list, p: number)
	if node == nil then
		return
	end
	appendToArray(node.left, list, p)

	local v = if FFlagViewRecyclerReact084 then unitSize(node, p) else node.measuredSize or p

	for _ = 1, node.itemCount do
		table.insert(list, v)
	end
	appendToArray(node.right, list, p)
end

WeightedOrderStatisticTree.newNode = newNode
WeightedOrderStatisticTree.refresh = refresh
WeightedOrderStatisticTree.balance = balance
WeightedOrderStatisticTree.join = join
WeightedOrderStatisticTree.popMinimum = popMinimum
WeightedOrderStatisticTree.popMaximum = popMaximum
WeightedOrderStatisticTree.concatenate = concatenate
WeightedOrderStatisticTree.splitByItems = splitByItems
WeightedOrderStatisticTree.insertUnitAt = insertUnitAt
WeightedOrderStatisticTree.removeUnitAt = removeUnitAt
WeightedOrderStatisticTree.updateUnitAt = updateUnitAt
WeightedOrderStatisticTree.updateAt = updateAt
WeightedOrderStatisticTree.measuredAt = measuredAt

if FFlagViewRecyclerReact084 then
	WeightedOrderStatisticTree.estimatedAt = estimatedAt
	WeightedOrderStatisticTree.unitSize = unitSize
	WeightedOrderStatisticTree.unitSizeAt = unitSizeAt
end
WeightedOrderStatisticTree.prefixSumUpTo = prefixSumUpTo
WeightedOrderStatisticTree.entryAtPrefixSum = entryAtPrefixSum
WeightedOrderStatisticTree.fillRangeFromNode = fillRangeFromNode
WeightedOrderStatisticTree.buildBalanced = buildBalanced
WeightedOrderStatisticTree.appendToArray = appendToArray
WeightedOrderStatisticTree.nodeItemCount = nodeItemCount
WeightedOrderStatisticTree.nodeMeasuredCount = nodeMeasuredCount

if FFlagViewRecyclerReact084 then
	WeightedOrderStatisticTree.nodeFixedCount = nodeFixedCount
end
WeightedOrderStatisticTree.nodeCount = nodeCount
WeightedOrderStatisticTree.nodeEffectiveSum = nodeEffectiveSum

return WeightedOrderStatisticTree