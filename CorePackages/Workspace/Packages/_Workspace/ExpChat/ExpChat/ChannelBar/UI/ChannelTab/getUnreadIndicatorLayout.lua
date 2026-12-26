return function(flag: boolean, flag2: boolean, p: number?, textWidth: number?, p2: number, p3: number, p4: number)
	if not flag or flag2 or p == nil or textWidth == nil then
		return nil
	end

	local clamped = math.max(0, p - p2 * 2)
	local sum = p3 + p4
	local isPinned = clamped < textWidth + sum * 2

	local textLeft = if isPinned then p2 + sum else (p - textWidth) / 2
	local v = if isPinned then math.max(0, clamped - sum) else clamped
	return {
		isPinned = isPinned,
		textLeft = textLeft,
		textWidth = math.min(textWidth, v),
	}
end