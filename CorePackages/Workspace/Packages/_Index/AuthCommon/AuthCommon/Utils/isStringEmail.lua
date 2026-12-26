return function(text: string?): boolean
	if not text or text == "" then
		return false
	end
	assert(text, "")

	return string.find(text, "^.+@.+%..+$") ~= nil
end