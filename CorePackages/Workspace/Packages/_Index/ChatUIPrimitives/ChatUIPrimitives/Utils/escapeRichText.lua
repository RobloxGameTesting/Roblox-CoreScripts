local replacements = {
	["<"] = "&lt;",
	[">"] = "&gt;",
	['"'] = "&quot;",
	["'"] = "&apos;",
}

local function escapeRichText(text: string)
	local text2 = string.gsub(text, "&", "&amp;")
	for pattern, replacement in replacements do
		text2 = string.gsub(text2, pattern, replacement)
	end
	return text2
end

return escapeRichText