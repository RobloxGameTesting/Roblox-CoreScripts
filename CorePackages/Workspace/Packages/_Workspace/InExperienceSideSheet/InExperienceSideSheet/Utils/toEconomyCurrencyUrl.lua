local function toEconomyCurrencyUrl(text: string)
	local text2 = string.gsub(text:lower(), "/m.", "/www.")
	text2 = string.gsub(text2, "http:", "https:")
	text2 = string.gsub(text2, "https://www.", "https://economy.")
	return text2 .. "v1/user/currency"
end

return toEconomyCurrencyUrl