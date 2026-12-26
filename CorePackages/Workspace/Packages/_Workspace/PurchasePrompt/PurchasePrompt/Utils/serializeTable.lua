local function serializeTable(value, p, p2, count)
	p2 = p2 or false
	count = count or 0

	local text = string.rep(" ", count)

	if p then
		text ..= p .. " = "
	end

	if type(value) == "table" then
		text ..= "{" .. (not p2 and "\n" or "")

		for k, value2 in pairs(value) do
			text ..= serializeTable(value2, k, p2, count + 1) .. "," .. (not p2 and "\n" or "")
		end

		text ..= string.rep(" ", count) .. "}"
	elseif type(value) == "number" then
		text ..= tostring(value)
	elseif type(value) == "string" then
		text ..= string.format("%q", value)
	elseif type(value) == "boolean" then
		text ..= value and "true" or "false"
	else
		text ..= '"[inserializeable datatype:' .. type(value) .. ']"'
	end

	return text
end

return serializeTable