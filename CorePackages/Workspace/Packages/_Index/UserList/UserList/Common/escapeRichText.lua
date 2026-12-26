local replacement = {
	["&"] = "&amp;",
	["<"] = "&lt;",
	[">"] = "&gt;",
	['"'] = "&quot;",
	["'"] = "&apos;",
}

local function escapeRichText(text: string)
	return (string.gsub(text, "[&<>\"']", replacement))
end

return escapeRichText