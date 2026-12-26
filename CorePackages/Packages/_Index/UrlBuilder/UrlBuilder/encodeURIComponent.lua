local function formatCharacter(text): string
	return string.format("%%%02X", text:byte(1, 1))
end

return function(text): (string, number)
	return text:gsub("[^%w_%-%!%.%~%*%'%(%)]", formatCharacter)
end