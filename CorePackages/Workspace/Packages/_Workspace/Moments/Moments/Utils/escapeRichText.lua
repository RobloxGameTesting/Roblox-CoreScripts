local replacement = {
	["&"] = "&amp;",
	["<"] = "&lt;",
	[">"] = "&gt;",
}

local function escapeRichText(text: string)
	return (string.gsub(text, "[&<>]", replacement))
end

return escapeRichText