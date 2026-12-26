return function(value, replacements)
	if type(value) ~= "string" then
		return ""
	end

	if type(replacements) ~= "table" then
		return value
	end

	local text = value
	for pattern, replacement in pairs(replacements) do
		if type(pattern) == "string" and type(replacement) == "string" then
			text = string.gsub(text, pattern, replacement)
		end
	end

	return text
end