local function normalizeScreenSizeForWire(text: string): string
	if #text == 0 then
		return text
	end
	return string.lower(string.sub(text, 1, 1)) .. string.sub(text, 2)
end

return normalizeScreenSizeForWire