local function cleanRichTextTags(text: string)
	local text2 = ""
	local count = 0

	for i = 1, #text do
		local char = string.sub(text, i, i)

		if char == "<" then
			count += 1
		elseif char == ">" and count > 0 then
			count -= 1
		elseif count == 0 then
			text2 ..= char
		end
	end

	if count ~= 0 then
		return text
	end
	return text2
end

return cleanRichTextTags