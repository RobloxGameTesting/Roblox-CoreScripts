local function splice(text: string, p: number, p2: number, value: string)
	local result = utf8.len(text)
	local result2 = utf8.len(value)
	if result == nil or result2 == nil then
		return nil, nil
	end
	if p < 1 or p > p2 or result < p2 then
		return nil, nil
	end

	local result3 = utf8.offset(text, p)
	if result3 == nil then
		return nil, nil
	end
	local result4 = utf8.offset(text, p2 + 1)
	local text2 = string.sub(text, 1, result3 - 1)
	local text3 = if result4 ~= nil then string.sub(text, result4) else ""
	return text2 .. value .. text3, p + result2
end

local function slice(text: string, p: number, to: number): string?
	local result = utf8.len(text)
	if result == nil then
		return nil
	end
	if p > to then
		return ""
	end
	if p < 1 or result < to then
		return nil
	end

	local result2 = utf8.offset(text, p)
	if result2 == nil then
		return nil
	end
	local result3 = utf8.offset(text, to + 1)
	if result3 ~= nil then
		return string.sub(text, result2, result3 - 1)
	end
	return string.sub(text, result2)
end

local function charAt(text: string, p: number)
	return slice(text, p, p)
end

return {
	splice = splice,
	slice = slice,
	charAt = charAt,
}