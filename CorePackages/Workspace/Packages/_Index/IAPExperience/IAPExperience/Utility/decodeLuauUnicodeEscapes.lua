local function decodeLuauUnicodeEscapes(text: string): string
	return (text:gsub("\\u{(%x+)}", function(p): string
		local number = tonumber(p, 16)
		if number == nil or number < 0 or number > 1114111 then
			return ""
		end
		return utf8.char(number)
	end))
end

return decodeLuauUnicodeEscapes