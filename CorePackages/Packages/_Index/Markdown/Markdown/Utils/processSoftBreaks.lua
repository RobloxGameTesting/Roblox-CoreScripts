local function processSoftBreaks(text: string): string
	return (text:gsub("%s*[\r\n]%s*", " "))
end
return processSoftBreaks