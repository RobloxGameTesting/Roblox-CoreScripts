local function getRevealScrollOffset(p: number, p2: number, p3: number, p4: number, p5: number, value: number)
	if p4 <= 0 then
		return nil
	end

	local clamped = math.clamp(value, 0, math.max(0, (p4 - p2) * 0.5))
	local max = math.max(0, p5 - p4)

	local value2 = p3
	if p3 > p - clamped then
		value2 = p - clamped
	elseif p + p2 + clamped > p3 + p4 then
		value2 = p + p2 + clamped - p4
	end

	value2 = math.clamp(value2, 0, max)
	if math.abs(value2 - p3) < 1 then
		return nil
	end

	return value2
end

return getRevealScrollOffset