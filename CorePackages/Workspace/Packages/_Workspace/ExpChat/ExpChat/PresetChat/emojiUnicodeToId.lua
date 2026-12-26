local function emojiUnicodeToId(text: string): string
	local texts = {}
	for _, code in utf8.codes(text) do
		table.insert(texts, string.format("%x", code))
	end
	return table.concat(texts, "-")
end

return emojiUnicodeToId