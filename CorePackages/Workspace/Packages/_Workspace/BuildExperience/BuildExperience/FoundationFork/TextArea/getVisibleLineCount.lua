local function getVisibleLineCount(text: string, max: number): number
	local count = 1
	if text ~= "" then
		for _ in string.gmatch(text, "\n") do
			count += 1
		end
	end

	return math.clamp(count, 1, max)
end

return getVisibleLineCount