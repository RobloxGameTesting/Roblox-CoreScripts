local function insertNewlineAtCursor(text: string, value: number)
	if value < 1 then
		local result = utf8.len(text)
		return text .. "\n", if result then result + 1 else 1
	end

	local result = utf8.offset(text, value)
	if result == nil then
		local result2 = utf8.len(text)
		return text .. "\n", if result2 then result2 + 1 else 1
	end

	local text2 = string.sub(text, 1, result - 1)
	local text3 = string.sub(text, result)
	return text2 .. "\n" .. text3, value + 1
end

return insertNewlineAtCursor