local parts = {}

local function splitDottedPath(text: string)
	local part = parts[text]
	if part ~= nil then
		return part
	end
	local parts2 = string.split(text, ".")
	table.freeze(parts2)
	parts[text] = parts2
	return parts2
end

return splitDottedPath