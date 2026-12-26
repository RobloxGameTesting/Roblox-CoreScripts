local replacements = {
	["<"] = "&lt;",
	[">"] = "&gt;",
	['"'] = "&quot;",
	["'"] = "&apos;",
}

local function formatBoldRichText(text: string): string
	local text2 = string.gsub(text, "&", "&amp;")
	for pattern, replacement in replacements do
		text2 = string.gsub(text2, pattern, replacement)
	end
	return `<b>{text2}</b>`
end

return formatBoldRichText