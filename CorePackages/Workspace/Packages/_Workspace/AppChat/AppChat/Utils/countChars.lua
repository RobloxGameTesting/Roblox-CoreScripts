local separator = utf8.char(8205)

local function countChars(text: string)
	if utf8.len(text) == nil then
		return #text
	end

	local sum = 0
	for k, last in utf8.graphemes(text) do
		local count = 0
		for _, v in string.split(string.sub(text, k, last), separator) do
			if v ~= "" then
				count += 1
			end
		end
		sum += math.max(count, 1)
	end
	return sum
end

return countChars