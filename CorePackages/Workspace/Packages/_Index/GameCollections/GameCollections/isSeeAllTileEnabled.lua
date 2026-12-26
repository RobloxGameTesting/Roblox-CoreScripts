local function isSeeAllTileEnabled(flag: boolean?, p: number?, p2: number, p3: number, callback): boolean
	if flag then
		return false
	end
	if not callback then
		return false
	end
	if p == nil or p <= p2 or p2 >= p3 then
		return false
	end
	return true
end

return isSeeAllTileEnabled