local function computeSpan(p: number, p2: number, p3: number, p4: number?, value: number?): number
	local v = value or 0
	local v2 = p - p3 * p2 * 2

	if p4 then
		v2 = math.min(v2, p4 * p2)
	end

	return math.max(v2, v)
end

return computeSpan