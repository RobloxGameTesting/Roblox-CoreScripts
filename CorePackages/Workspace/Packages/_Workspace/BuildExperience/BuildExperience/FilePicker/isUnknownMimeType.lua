local function isUnknownMimeType(kind: string): boolean
	return kind == "application/octet-stream" or kind == ""
end

return isUnknownMimeType