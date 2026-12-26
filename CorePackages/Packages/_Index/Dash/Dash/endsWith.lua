local function endsWith(text: string, text2: string): boolean
	return text:sub(-text2:len()) == text2
end

return endsWith