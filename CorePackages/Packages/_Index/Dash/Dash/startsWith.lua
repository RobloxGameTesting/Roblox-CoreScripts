local function startsWith(text: string, text2: string): boolean
	return text:sub(1, text2:len()) == text2
end

return startsWith