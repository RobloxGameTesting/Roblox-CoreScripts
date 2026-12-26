return function(text: string): string
	local text2 = text:gsub("+", " "):gsub("%%(%x%x)", function(p)
		return string.char(tonumber(p, 16))
	end)

	return text2
end