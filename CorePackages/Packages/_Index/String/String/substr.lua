-- 1 of 1 functions is the same as in String 1.2.3 (Roblox/luau-polyfill, MIT) and takes its names from there

return function(text: string, startIndex: number, numberOfCharacters: number?): string
	if numberOfCharacters and numberOfCharacters <= 0 then
		return ""
	end
	return string.sub(text, startIndex, numberOfCharacters and startIndex + numberOfCharacters - 1 or nil)
end