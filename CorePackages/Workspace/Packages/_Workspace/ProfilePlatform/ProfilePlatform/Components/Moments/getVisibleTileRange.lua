local function getVisibleTileRange(
	p: number,
	p2: number,
	p3: number,
	p4: number,
	value: number?,
	max: number
): (number, number)
	if max <= 0 or p2 <= 0 then
		return 1, 0
	end

	local sum = p2 + p3

	local sum2 = p4 + (value or 0)

	local rounded = math.floor(p / sum)
	local difference = p - rounded * sum
	local v = if difference < p2 then rounded else rounded + 1
	local clamped = math.clamp(v + 1, 1, max)

	local clamped2 = math.clamp(math.ceil(p / sum + sum2), 1, max)

	return clamped, clamped2
end

return getVisibleTileRange