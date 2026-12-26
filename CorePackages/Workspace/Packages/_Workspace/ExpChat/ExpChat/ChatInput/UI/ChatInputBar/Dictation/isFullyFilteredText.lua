local function isFullyFilteredText(p: string, text: string): boolean
	if text == p then
		return false
	end
	if string.find(text, "#", 1, true) == nil then
		return false
	end
	return string.find(text, "[^#%s]") == nil
end

return isFullyFilteredText