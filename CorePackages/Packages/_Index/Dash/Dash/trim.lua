local function trim(text: string)
	return (text:match("^%s*(.-)%s*$"))
end

return trim