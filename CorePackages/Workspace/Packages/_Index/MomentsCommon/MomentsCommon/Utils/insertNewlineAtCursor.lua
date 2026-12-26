local function insertNewlineAtCursor(text: string, value: number)
	local v = utf8.len(text) or #text
	local v2 = if value >= 1 and value <= v + 1 then value else v + 1

	local v3 = if v2 > 1 then utf8.offset(text, v2) else 1
	local v4 = v3 or #text + 1

	local text2 = string.sub(text, 1, v4 - 1) .. "\n" .. string.sub(text, v4)
	return text2, v2 + 1
end

return insertNewlineAtCursor