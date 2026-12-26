local function isCanonicalNonzeroUuid(text): boolean
	if type(text) ~= "string" or text == "00000000-0000-0000-0000-000000000000" or text ~= string.lower(text) then
		return false
	end

	return string.match(text, "^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$") ~= nil
end

return isCanonicalNonzeroUuid