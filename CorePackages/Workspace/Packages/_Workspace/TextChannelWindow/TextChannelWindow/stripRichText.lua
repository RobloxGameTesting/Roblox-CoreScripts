local unescapeRichText = require(script.Parent.unescapeRichText)

local function stripRichText(text: string)
	return unescapeRichText((string.gsub(text, "<[^>]*>", "")))
end

return stripRichText