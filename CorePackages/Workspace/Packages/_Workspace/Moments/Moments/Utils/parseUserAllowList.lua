local function parseUserAllowList(text: string?, p: number): boolean
	if not text or text == "" then
		return false
	end

	for _, v in string.split(text, ",") do
		local match = v:match("^%s*(.-)%s*$")
		if match and tonumber(match) == p then
			return true
		end
	end

	return false
end

return parseUserAllowList