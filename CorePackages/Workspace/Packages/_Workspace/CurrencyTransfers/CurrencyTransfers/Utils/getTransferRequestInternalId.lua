local function getTransferRequestInternalId(text: string?): string?
	if text == nil or text == "" then
		return ""
	end
	if #text >= 4 and string.lower(string.sub(text, 1, 4)) == "rxt-" then
		return string.sub(text, 5)
	end

	return text
end

return getTransferRequestInternalId