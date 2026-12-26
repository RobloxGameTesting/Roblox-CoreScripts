local ViewportProjection = require(script.Parent.ViewportProjection)

local list = { 16, 44, 72 }

local function rectOverlapArea(data, data2, x: number): number
	local clamped = math.max(
		0,
		math.min(data.x + data.width + x, data2.x + data2.width + x) - math.max(data.x - x, data2.x - x)
	)
	local clamped2 = math.max(
		0,
		math.min(data.y + data.height + x, data2.y + data2.height + x) - math.max(data.y - x, data2.y - x)
	)
	return clamped * clamped2
end

local function pointInRect(x: number, y: number, data, x2: number): boolean -- 5 equivalent calls inferred from this helper
	return x >= data.x - x2 and x <= data.x + data.width + x2 and y >= data.y - x2 and y <= data.y + data.height + x2
end

local function clipEdge(p: number, max: number, p2: number, p3: number) -- 4 equivalent calls inferred from this helper
	if p == 0 then
		return max > 0, p2, p3
	end
	local ratio = max / p
	if p < 0 then
		p2 = math.max(p2, ratio)
	else
		p3 = math.min(p3, ratio)
	end
	return p2 < p3, p2, p3
end

local function segmentCrossesRect(x: number, y: number, x2: number, y2: number, data)
	local difference, difference2 = x2 - x, y2 - y
	local v, v2, v3 = clipEdge(-difference, x - data.x, 0, 1) -- inferred equivalent call
	if v then
		v, v2, v3 = clipEdge(difference, data.x + data.width - x, v2, v3) -- inferred equivalent call
	end
	if v then
		v, v2, v3 = clipEdge(-difference2, y - data.y, v2, v3) -- inferred equivalent call
	end
	if v then
		v = clipEdge(difference2, data.y + data.height - y, v2, v3) -- inferred equivalent call
	end
	return v
end

local function orientation(p: number, p2: number, p3: number, p4: number, p5: number, p6: number): number -- 4 equivalent calls inferred from this helper
	local difference = (p3 - p) * (p6 - p2) - (p4 - p2) * (p5 - p)
	return if difference > 0 then 1 elseif difference < 0 then -1 else 0
end

local function segmentsCross(
	p: number,
	p2: number,
	p3: number,
	p4: number,
	anchorX: number,
	anchorY: number,
	attachX: number,
	attachY: number
): boolean
	return orientation(p, p2, p3, p4, anchorX, anchorY) * orientation(p, p2, p3, p4, attachX, attachY) < 0 -- inferred equivalent call
		and orientation(anchorX, anchorY, attachX, attachY, p, p2) * orientation(anchorX, anchorY, attachX, attachY, p3, p4) < 0 -- inferred equivalent call
end

local function optionsFor(vector, x: number, y: number, x2: number, x3: number)
	local result = {}
	for _, item in list do
		for _, directionX in { -1, 1 } do
			local x4 = if directionX > 0 then vector.x + item else vector.x - item - x
			local x5 = if directionX > 0 then vector.x + item * 0.4 else vector.x - item * 0.4 - x
			table.insert(result, { key = `s{directionX}{item}`, directionX = directionX, x = x4, y = vector.y - y / 2 })

			table.insert(result, {
				key = `u{directionX}{item}`,
				directionX = directionX,
				x = x5,
				y = vector.y - y - item * 0.7,
			})
			table.insert(result, {
				key = `d{directionX}{item}`,
				directionX = directionX,
				x = x5,
				y = vector.y + item * 0.7,
			})
		end
	end
	table.insert(result, { key = "gl", directionX = -1, x = x2, y = vector.y - y / 2 })
	table.insert(result, { key = "gr", directionX = 1, x = x3, y = vector.y - y / 2 })
	return result
end

local CalloutLayout = {}

function CalloutLayout.findProblems(list, items)
	local vectors = {}
	for _, vector in items do
		vectors[vector.id] = vector
	end

	local list2 = {}
	for k, item in list do
		local vector = vectors[item.id]
		local value = if vector then vector.x else item.anchorX
		local value2 = if vector then vector.y else item.anchorY
		list2[k] = {
			anchorX = value,
			anchorY = value2,
			attachX = math.clamp(value, item.x, item.x + item.width),
			attachY = math.clamp(value2, item.y, item.y + item.height),
		}
	end

	local problems = {}
	for i, item in list do
		local item2 = list2[i]
		for _, item3 in items do
			local v = if item3.id == item.id then 6 else 4
			if pointInRect(item3.x, item3.y, item, v) then -- inferred equivalent call
				table.insert(problems, "coversPin")
			end
		end
		for j = i + 1, #list do
			local item3 = list[j]
			local item4 = list2[j]
			if rectOverlapArea(item, item3, 0) > 0 then
				table.insert(problems, "overlap")
			end

			if segmentsCross(
				item2.anchorX,
				item2.anchorY,
				item2.attachX,
				item2.attachY,
				item4.anchorX,
				item4.anchorY,
				item4.attachX,
				item4.attachY
			) then
				table.insert(problems, "leadersCross")
			end

			if
				segmentCrossesRect(item2.anchorX, item2.anchorY, item2.attachX, item2.attachY, item3)
				or segmentCrossesRect(
					item4.anchorX,
					item4.anchorY,
					item4.attachX,
					item4.attachY,
					item
				)
			then
				table.insert(problems, "leaderThroughCard")
			end
		end
	end

	return problems
end

function CalloutLayout.layout(p, data)
	local clone = table.clone(p)
	table.sort(clone, function(a, b): boolean
		local isFocus = a.id == data.focusId
		local isFocus2 = b.id == data.focusId
		if isFocus ~= isFocus2 then
			return isFocus
		end
		if a.score ~= b.score then
			return a.score > b.score
		end
		return a.id < b.id
	end)
	local list = {}
	while #clone > data.maxCount do
		table.insert(list, 1, (table.remove(clone)))
	end

	local x = data.cardSize.X
	local y = data.cardSize.Y
	local margin = data.margin
	local x2 = data.viewportSize.X - data.margin - x
	local top = data.top
	local y2 = data.viewportSize.Y - data.bottom - y
	local halfX = data.viewportSize.X / 2
	local pins = data.pins or {}

	local function place(data2, items, key: string?)
		local v
		for _, v2 in optionsFor(data2, x, y, margin, x2) do
			if key and v2.key ~= key then
				continue
			end
			local x3 = math.clamp(v2.x, margin, math.max(margin, x2))
			local y3 = math.clamp(v2.y, top, math.max(top, y2))
			local data3 = { x = x3, y = y3, width = x, height = y }
			local x4 = math.clamp(data2.x, x3, x3 + x)
			local y4 = math.clamp(data2.y, y3, y3 + y)

			local cost = math.abs(x3 - v2.x) + math.abs(y3 - v2.y)
			if pointInRect(data2.x, data2.y, data3, 6) then -- inferred equivalent call
				cost += 5000
			end
			local x5 = math.sign(x3 + x / 2 - data2.x)
			for _, item in items do
				cost += rectOverlapArea(data3, item, data.gap) * 2400 / (x * y)
				if rectOverlapArea(data3, item, 0) > 0 then
					cost += 1000
				end

				if segmentsCross(
					data2.x,
					data2.y,
					x4,
					y4,
					item.anchorX,
					item.anchorY,
					item.attachX,
					item.attachY
				) then
					cost += 1000
				end

				if pointInRect(item.anchorX, item.anchorY, data3, 4) then -- inferred equivalent call
					cost += 1000
				end

				if
					segmentCrossesRect(data2.x, data2.y, x4, y4, item)
					or segmentCrossesRect(item.anchorX, item.anchorY, item.attachX, item.attachY, data3)
				then
					cost += 1000
				end

				if x5 == math.sign(item.x + x / 2 - item.anchorX) and (data2.y - item.anchorY) * (y3 - item.y) < 0 then
					cost += 120
				end
			end
			for _, pin in pins do
				if pin.id ~= data2.id and pointInRect(pin.x, pin.y, data3, 4) then -- inferred equivalent call
					cost += 1000
				end
			end
			if data.avatarRect then
				cost += rectOverlapArea(data3, data.avatarRect, 0) * 200 / (x * y)
			end
			cost += math.sqrt((x4 - data2.x) ^ 2 + (y4 - data2.y) ^ 2) * 0.5
			if v2.directionX * (data2.x - halfX) < -8 then
				cost += 22
			end
			if data.previousKeys and data.previousKeys[data2.id] == v2.key then
				cost -= 30
			end

			if v == nil or cost < v.cost then
				v = {
					id = data2.id,
					x = x3,
					y = y3,
					width = x,
					height = y,
					anchorX = data2.x,
					anchorY = data2.y,
					attachX = x4,
					attachY = y4,
					key = v2.key,
					cost = cost,
				}
			end
		end
		return v
	end

	local list2 = {}
	for _, data2 in clone do
		table.insert(list2, place(data2, list2))
	end

	local function othersOf(p: number) -- 2 equivalent calls inferred from this helper
		local result = {}
		for k, item in list2 do
			if k ~= p then
				table.insert(result, item)
			end
		end
		return result
	end

	local function refine()
		for _ = 1, 2 do
			for i = 1, #list2 do
				list2[i] = place(clone[i], othersOf(i)) -- inferred equivalent call
			end
		end

		for i = 1, #list2 do
			list2[i] = place(clone[i], othersOf(i), list2[i].key) -- inferred equivalent call
		end
	end
	refine()

	local function isCoveredByFocus(item): boolean
		for _, item2 in list2 do
			if item2.id == data.focusId and item2 ~= item and pointInRect(item.anchorX, item.anchorY, item2, 4) then -- inferred equivalent call
				return true
			end
		end
		return false
	end

	while true do
		local index

		for k, item in list2 do
			if
				item.id ~= data.focusId
				and (item.cost > 520 or isCoveredByFocus(item))
				and (index == nil or clone[k].score <= clone[index].score)
			then
				index = k
			end
		end
		if index == nil then
			break
		end
		table.remove(clone, index)
		table.remove(list2, index)
		local data2 = table.remove(list, 1)
		if data2 then
			table.insert(clone, data2)
			table.insert(list2, place(data2, list2))
		end
		refine()
	end

	local result = {}
	for _, item in list2 do
		table.insert(result, {
			id = item.id,
			x = item.x,
			y = item.y,
			width = item.width,
			height = item.height,
			anchorX = item.anchorX,
			anchorY = item.anchorY,
			attachX = item.attachX,
			attachY = item.attachY,
			key = item.key,
		})
	end
	return result
end

return CalloutLayout