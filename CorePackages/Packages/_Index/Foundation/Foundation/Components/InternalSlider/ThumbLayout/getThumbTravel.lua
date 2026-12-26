local function getThumbTravel(p: number, p2: number, flag: boolean?): number?
	local v = if flag then p else p - 1
	local remaining = 1 - v * p2
	return if remaining > 0 then remaining else nil
end

return getThumbTravel