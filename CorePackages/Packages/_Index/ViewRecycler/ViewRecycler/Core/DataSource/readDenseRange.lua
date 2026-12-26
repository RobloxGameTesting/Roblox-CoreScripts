local function readDenseRange(p: number, callback, p2: number, p3: number)
	local clamped = math.max(1, p2)
	local min = math.min(p, p3)
	local count = math.max(0, min - clamped + 1)
	local denseRange = table.create(count)
	for i = 1, count do
		denseRange[i] = callback(clamped + i - 1)
	end
	return denseRange
end

return readDenseRange