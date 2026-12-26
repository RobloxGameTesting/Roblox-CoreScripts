local function isEndReached(p: number, p2: number, p3: number, value: number?): boolean
	if p3 <= 0 or p2 <= 0 then
		return false
	end

	local difference = p3 - (p + p2)
	return difference <= (value or 0)
end

return isEndReached