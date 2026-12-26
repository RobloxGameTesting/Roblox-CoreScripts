local function computeStickyOffset(p: number, p2: number, p3: number?): number
	local clamped = math.min(math.floor(p - p2), 0)
	if p3 ~= nil and p3 > 0 and p3 < p2 then
		return math.max(clamped, p3 - p2)
	end
	return clamped
end

return computeStickyOffset