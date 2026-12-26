local function escapeRichFormatting(text: string)
	local text2 = text:gsub("[&<>\"']", {
		["&"] = "&amp;",
		["<"] = "&lt;",
		[">"] = "&gt;",
		['"'] = "&quot;",
		["'"] = "&apos;",
	})

	text2 = text2:gsub("&amp;%l+;", {
		["&amp;lt;"] = "&lt;",
		["&amp;gt;"] = "&gt;",
		["&amp;quot;"] = "&quot;",
		["&amp;apos;"] = "&apos;",
		["&amp;amp;"] = "&amp;",
	})
	return text2
end

local function unescapeRichFormatting(text: string): (string, number)
	return text:gsub("&%l+;", {
		["&lt;"] = "<",
		["&gt;"] = ">",
		["&quot;"] = '"',
		["&apos;"] = "'",
		["&amp;"] = "&",
	})
end

return {
	escapeRichFormatting = escapeRichFormatting,
	unescapeRichFormatting = unescapeRichFormatting,
}