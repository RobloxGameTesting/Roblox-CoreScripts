local function getCodePointLength(text: string)
	if text == nil then
		return 0
	end
	return utf8.len(text) or text:len()
end

return getCodePointLength