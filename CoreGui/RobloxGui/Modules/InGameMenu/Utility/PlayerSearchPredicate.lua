local function PlayerSearchPredicate(text, text2, p): boolean
	if text == nil or text == "" then
		return true
	end

	if p then
		local result = utf8.nfdnormalize(p)
		local result2 = utf8.nfdnormalize(text)
		if string.find(result:lower(), result2:lower(), 1, true) ~= nil then
			return true
		end
	end

	return string.find(text2:lower(), text:lower(), 1, true) ~= nil
end

return PlayerSearchPredicate