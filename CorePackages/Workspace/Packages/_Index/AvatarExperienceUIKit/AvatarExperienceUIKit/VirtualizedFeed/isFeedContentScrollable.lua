local function isFeedContentScrollable(p: number, p2: number, p3: number): boolean
	local difference = p2 - p3 * 2
	return p > 0 and difference > 0 and difference < p
end

return isFeedContentScrollable