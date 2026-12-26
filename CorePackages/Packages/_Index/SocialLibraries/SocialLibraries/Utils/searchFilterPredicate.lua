return function(text, text2): boolean
	if not text or text == "" then
		return true
	end

	return string.find(string.lower(text2), string.lower(text), 1, true) ~= nil
end