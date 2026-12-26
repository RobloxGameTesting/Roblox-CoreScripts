return function(text, p): boolean
	if not text or text == "" then
		return true
	end
	local displayName = p.displayName
	if p.alias ~= nil then
		displayName ..= p.alias
	end
	return string.find(string.lower(displayName), string.lower(text), 1, true) ~= nil
end