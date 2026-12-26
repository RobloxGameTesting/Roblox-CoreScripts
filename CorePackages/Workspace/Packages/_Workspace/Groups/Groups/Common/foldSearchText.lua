local function foldSearchText(text: string): string
	if utf8.len(text) == nil then
		return string.lower(text)
	end
	return string.lower(utf8.nfdnormalize(text))
end

return foldSearchText