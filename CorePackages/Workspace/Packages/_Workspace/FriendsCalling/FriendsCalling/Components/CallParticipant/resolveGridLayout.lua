local v = { columns = 0, rows = 0, cardSize = Vector2.zero }

local function resolveGridLayout(vector: Vector2, count: number, p: number)
	if count <= 0 or vector.X <= 0 or vector.Y <= 0 then
		return v
	end

	local v2 = v
	local maxValue = 0
	for i = 1, count do
		local rows = math.ceil(count / i)
		local ratio = (vector.X - (i - 1) * p) / i
		local ratio2 = (vector.Y - (rows - 1) * p) / rows
		local min = math.min(ratio, ratio2 * 0.75)
		if min > maxValue then
			maxValue = min
			v2 = {
				columns = i,
				rows = rows,
				cardSize = Vector2.new(math.floor(min), math.floor(min / 0.75)),
			}
		end
	end
	return v2
end

return resolveGridLayout