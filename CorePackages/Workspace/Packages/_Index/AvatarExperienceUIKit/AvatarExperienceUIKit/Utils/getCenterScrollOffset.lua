local function getCenterScrollOffset(p: number, p2: number, p3: number, p4: number): number?
	if p4 <= 0 then
		return nil
	end

	local clamped = math.max(0, p + p2 * 0.5 - p4 * 0.5)
	if math.abs(clamped - p3) < 1 then
		return nil
	end

	return clamped
end

return getCenterScrollOffset