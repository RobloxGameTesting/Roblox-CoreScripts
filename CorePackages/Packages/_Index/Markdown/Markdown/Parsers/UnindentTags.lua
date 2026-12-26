local function unindentTags(text: string, value: number?): string
	value = value or 2

	if not string.find(text, "<.->") then
		return text
	end

	local text2 = string.gsub(text, "\r\n", "\n")
	local parts = string.split(text2, "\n")
	local texts = table.create(#parts)
	local list = {}

	for _, text3 in parts do
		local _, v = string.find(text3, "^[ \t]*")
		v = v or 0
		local text4 = string.sub(text3, v + 1)

		if string.find(text4, "^<") then
			if string.find(text4, "^</") then
				table.remove(list)
				table.insert(texts, text4)
			elseif string.find(text4, "/>$") then
				table.insert(texts, text4)
			else
				table.insert(list, v)
				table.insert(texts, text4)
			end
		else
			local v2 = 0
			if #list > 0 then
				v2 = list[#list] + value
			end

			local count = math.max(0, v - v2)
			table.insert(texts, string.rep(" ", count) .. text4)
		end
	end

	return table.concat(texts, "\n")
end

return unindentTags