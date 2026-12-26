local Types = require(script.Parent.Parent.Types)

local function getItemSlotCost(item, count: number, callback): number -- 1 equivalent call inferred from this helper
	if callback(item, count) then
		return 2
	end
	return 1
end

local function buildUniformRows(list, step: number)
	local uniformRows = {}
	for i = 1, #list, step do
		local uniformRows2 = {}
		table.move(list, i, math.min(i + step - 1, #list), 1, uniformRows2)
		table.insert(uniformRows, uniformRows2)
	end
	return uniformRows
end

local function buildItemGridRows(list, step: number, callback)
	if callback == nil then
		return buildUniformRows(list, step)
	end

	local result = {}
	local i = 1

	while i <= #list do
		local list2 = {}
		local sum = 0
		local count = 1

		while i <= #list do
			local item = list[i]
			local itemSlotCost = getItemSlotCost(item, count, callback) -- inferred equivalent call
			if step < sum + itemSlotCost and #list2 > 0 then
				break
			end

			table.insert(list2, item)
			sum += itemSlotCost
			i += 1
			count += 1

			if sum >= step then
				break
			end
		end

		table.insert(result, list2)
	end

	return result
end

return {
	buildItemGridRows = buildItemGridRows,
	ROBUX_TILE_SLOT_COST = 2,
}