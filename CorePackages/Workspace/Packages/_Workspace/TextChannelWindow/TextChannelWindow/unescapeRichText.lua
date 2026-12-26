local dict = {
	["&amp;"] = "&",
	["&lt;"] = "<",
	["&gt;"] = ">",
	["&quot;"] = '"',
	["&apos;"] = "'",
}

local function unescapeRichText(text: string)
	local text2 = string.gsub(text, "&%a+;", function(key)
		return dict[key] or key
	end)
	return text2
end

return unescapeRichText