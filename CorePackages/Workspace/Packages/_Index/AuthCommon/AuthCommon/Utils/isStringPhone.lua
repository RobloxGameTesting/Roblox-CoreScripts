return function(text: string?): boolean
	if not text or text == "" then
		return false
	end
	assert(text, "")
	local hasStart = string.find(text, "^%+*[%d%-%s%.%(%)]+$") ~= nil
	local flag = #text:gsub("[^%d]", "") >= 6
	return hasStart and flag
end