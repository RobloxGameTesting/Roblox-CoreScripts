local function normalizeKeyword(text: string, flag: boolean?)
	local text2 = text:gsub("￼", "")

	local keyword = text2:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")

	if flag then
		keyword = keyword:lower()
	end

	return keyword
end

return normalizeKeyword