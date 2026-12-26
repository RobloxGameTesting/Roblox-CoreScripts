local function computeKeyboardInset(flag: boolean, flag2: boolean, p: number, p2: number, max: number): number
	if not flag or not flag2 then
		return 0
	end

	return math.clamp(p2 - p, 0, max)
end

return computeKeyboardInset