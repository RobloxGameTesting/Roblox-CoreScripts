local PromptQueueDrag = {}

function PromptQueueDrag.computeRowTops(heights, gap: number)
	local sums = {}
	local sum = 0
	for k, height in heights do
		sums[k] = sum
		sum += height + gap
	end
	return sums
end

function PromptQueueDrag.computeTotalHeight(heights, gap: number)
	local sum = 0
	for _, height in heights do
		sum += height
	end
	return sum + gap * math.max(0, #heights - 1)
end

function PromptQueueDrag.computeDragTargetIndex(
	rowTops,
	heights,
	draggedIndex: number,
	draggedTop: number,
	minIndex: number?
): number
	local len = #heights
	if draggedIndex < 1 or draggedIndex > len then
		return draggedIndex
	end
	local sum = draggedTop + heights[draggedIndex] / 2
	local currentDraggedIndex = draggedIndex
	for i = draggedIndex - 1, 1, -1 do
		if not (sum <= rowTops[i] + heights[i] / 2) then
			break
		end
		currentDraggedIndex = i
	end

	if currentDraggedIndex == draggedIndex then
		for i = draggedIndex + 1, len do
			if not (sum >= rowTops[i] + heights[i] / 2) then
				break
			end
			currentDraggedIndex = i
		end
	end

	return math.max(currentDraggedIndex, math.min(minIndex or 1, draggedIndex))
end

function PromptQueueDrag.computeDragLayout(list, p: number, key: number, value: number, p2: number)
	local list2 = {}
	for i = 1, #list do
		if i ~= key then
			table.insert(list2, i)
		end
	end
	table.insert(list2, math.clamp(value, 1, #list2 + 1), key)
	local dragLayout = {}
	local sum = 0
	for _, item in list2 do
		dragLayout[item] = sum
		sum += list[item] + p
	end
	dragLayout[key] = p2
	return dragLayout
end

local function computeDraggedTop(data, p: number): number -- 1 equivalent call inferred from this helper
	local height = data.heights[data.draggedIndex]
	local max = math.max(0, PromptQueueDrag.computeTotalHeight(data.heights, data.gap) - height)
	return math.clamp(data.startTop + (p - data.startPointerY), 0, max)
end

function PromptQueueDrag.startDrag(ids, heights, gap: number, id: string, startPointerY: number, value: number?)
	local index = table.find(ids, id)
	local minIndex = value or 1
	if index == nil or index < minIndex or #ids ~= #heights then
		return nil
	end
	local rowTop = PromptQueueDrag.computeRowTops(heights, gap)[index]
	return {
		ids = table.clone(ids),
		heights = table.clone(heights),
		gap = gap,
		draggedIndex = index,
		minIndex = minIndex,
		startTop = rowTop,
		startPointerY = startPointerY,
		draggedTop = rowTop,
		targetIndex = index,
	}
end

function PromptQueueDrag.moveDrag(data, p: number)
	local clone = table.clone(data)
	clone.draggedTop = computeDraggedTop(data, p) -- inferred equivalent call
	clone.targetIndex = PromptQueueDrag.computeDragTargetIndex(
		PromptQueueDrag.computeRowTops(data.heights, data.gap),
		data.heights,
		data.draggedIndex,
		clone.draggedTop,
		data.minIndex
	)
	return clone
end

function PromptQueueDrag.matchesList(data, list): boolean
	if #list ~= #data.ids then
		return false
	end
	for k, item in list do
		if data.ids[k] ~= item then
			return false
		end
	end
	return true
end

function PromptQueueDrag.finishDrag(data, list)
	if not PromptQueueDrag.matchesList(data, list) or data.targetIndex == data.draggedIndex then
		return nil, nil
	end
	return data.ids[data.draggedIndex], data.targetIndex
end

function PromptQueueDrag.isOutsideList(p: number, p2: number, p3: number, p4: number): boolean
	if p3 <= 0 then
		return false
	end
	return p < p2 - p4 or p > p2 + p3 + p4
end

return PromptQueueDrag