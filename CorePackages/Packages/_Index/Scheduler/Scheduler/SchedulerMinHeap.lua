-- 6 of 6 functions are the same as in Scheduler 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local exports = {}

local compare, siftUp, siftDown

function exports.push(heap, node)
	local index = #heap + 1
	heap[index] = node

	siftUp(heap, node, index)
end

function exports.peek(list)
	return list[1]
end

function exports.pop(heap)
	local first = heap[1]
	if first ~= nil then
		local last = heap[#heap]
		heap[#heap] = nil

		if last ~= first then
			heap[1] = last
			siftDown(heap, last, 1)
		end
		return first
	end
	return nil
end

siftUp = function(heap, node, index: number)
	while true do
		local parentIndex = math.floor(index / 2)
		local parent = heap[parentIndex]
		if parent == nil or not (compare(parent, node) > 0) then
			break
		end

		heap[parentIndex] = node
		heap[index] = parent
		index = parentIndex
	end
end

siftDown = function(heap, node, index: number)
	local length = #heap
	while index < length do
		local leftIndex = index * 2
		local left = heap[leftIndex]
		local rightIndex = leftIndex + 1
		local right = heap[rightIndex]

		if left ~= nil and compare(left, node) < 0 then
			if right ~= nil and compare(right, left) < 0 then
				heap[index] = right
				heap[rightIndex] = node
				index = rightIndex
			else
				heap[index] = left
				heap[leftIndex] = node
				index = leftIndex
			end
		elseif right ~= nil and compare(right, node) < 0 then
			heap[index] = right
			heap[rightIndex] = node
			index = rightIndex
		else
			break
		end
	end
end

compare = function(a, b)
	local diff = a.sortIndex - b.sortIndex

	if diff == 0 then
		return a.id - b.id
	end

	return diff
end

return exports