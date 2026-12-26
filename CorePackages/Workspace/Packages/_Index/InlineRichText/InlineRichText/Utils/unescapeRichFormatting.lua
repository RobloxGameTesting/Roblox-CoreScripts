local options = {
	["&lt;"] = "<",
	["&gt;"] = ">",
	["&quot;"] = '"',
	["&apos;"] = "'",
	["&amp;"] = "&",
}

local function unescapeRichFormatting(text: string): string
	return (text:gsub("&%l+;", options))
end

return unescapeRichFormatting