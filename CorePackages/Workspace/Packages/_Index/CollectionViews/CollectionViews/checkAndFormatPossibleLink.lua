local function checkAndFormatPossibleLink(
	text: string?,
	value: string?,
	value2: string?,
	value3: string?,
	value4: string?
): (boolean, string?)
	if text == nil or text == "" or typeof(text) ~= "string" then
		return false, text
	end
	assert(text ~= nil, "Text can't be nil")
	assert(typeof(text) == "string", "Text must be a string")

	local pattern = value or "{linkStart}"
	local pattern2 = value2 or "{linkEnd}"
	local replacement = value3 or "<u><b>"
	local v = value4 or "</b></u>"

	local hasStart = string.find(text, pattern) ~= nil and string.find(text, pattern2) ~= nil
	if hasStart then
		local text2 = string.gsub(text, pattern, replacement):gsub(pattern2, v)
		return hasStart, text2
	end
	return hasStart, text
end

return checkAndFormatPossibleLink