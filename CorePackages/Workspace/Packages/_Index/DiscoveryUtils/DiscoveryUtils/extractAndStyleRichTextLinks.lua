local function extractAndStyleRichTextLinks(text: string?)
	if text == nil then
		return {}, ""
	end

	local list = {}

	local text2 = text

	text2 = string.gsub(text2, '<a%s+href="([^"]+)">([^<]*)</a>', function(p: string, p2: string): string
		table.insert(list, p)
		return `<u><b>{p2}</b></u>`
	end)

	return list, text2
end

return extractAndStyleRichTextLinks