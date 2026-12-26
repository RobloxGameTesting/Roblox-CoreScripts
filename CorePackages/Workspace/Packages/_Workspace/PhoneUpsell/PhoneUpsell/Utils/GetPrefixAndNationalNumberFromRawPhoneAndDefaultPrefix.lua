return function(text: string, text2: string): (string, string)
	local text3 = text:gsub("%D", "")
	local text4 = text2:gsub("%D", "")
	if string.find(text3, text4) == 1 then
		return text2, string.sub(text3, string.len(text4) + 1)
	end
	return text2, text3
end