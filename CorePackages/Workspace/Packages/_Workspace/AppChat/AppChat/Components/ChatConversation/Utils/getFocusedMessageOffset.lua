local function getFocusedMessageOffset(p: number, p2: number, p3: number, p4: number, p5: number): number
	local difference = p - p3
	local sum = p + p2

	if difference < p4 or sum - difference > p5 - p4 then
		return p4 - difference
	end
	if sum > p5 then
		return p5 - sum
	end
	return 0
end

return getFocusedMessageOffset