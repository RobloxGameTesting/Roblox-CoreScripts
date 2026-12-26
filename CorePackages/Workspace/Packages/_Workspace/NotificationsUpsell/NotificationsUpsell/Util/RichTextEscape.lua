local v = {
	["<"] = "&lt;",
	[">"] = "&gt;",
	['"'] = "&quot;",
	["'"] = "&apos;",
}

return function(text: string)
	local text2 = text:gsub("&", "&amp;")
	for k, v2 in pairs(v) do
		text2 = text2:gsub(k, v2)
	end
	return text2
end