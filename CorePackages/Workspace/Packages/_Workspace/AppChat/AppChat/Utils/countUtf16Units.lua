local function countUtf16Units(text: string)
	if utf8.len(text) == nil then
		return #text
	end

	local sum = 0
	for _, v in utf8.codes(text) do
		sum += v > 65535 and 2 or 1
	end
	return sum
end

return countUtf16Units