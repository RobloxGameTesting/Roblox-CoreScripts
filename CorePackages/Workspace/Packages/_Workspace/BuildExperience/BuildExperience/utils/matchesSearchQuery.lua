local function matchesSearchQuery(text: string?, text2: string): boolean
	if text2 == "" then
		return true
	end
	if text == nil or text == "" then
		return false
	end
	local pattern = string.lower(text2)
	local text3 = string.lower(text)
	return string.find(text3, pattern, 1, true) ~= nil
end

return matchesSearchQuery