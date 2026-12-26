local function isWhitespaceOnly(text: string): boolean
	return string.find(text, "%S") == nil
end

return isWhitespaceOnly