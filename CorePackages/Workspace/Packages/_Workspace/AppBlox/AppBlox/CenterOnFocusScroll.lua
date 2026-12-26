local function getRevealOnlyCanvasY(p: number, p2: number, vector2: Vector2, p3: number, p4: number): number?
	local sum = p3 + p4
	if p >= p3 and sum >= p + p2 then
		return nil
	end
	local y = vector2.Y + (p - p3)
	local v = (p4 - p2) / 2
	local difference = y - v
	if math.abs(difference - vector2.Y) < 1 then
		return nil
	end
	return difference
end

return { getRevealOnlyCanvasY = getRevealOnlyCanvasY }