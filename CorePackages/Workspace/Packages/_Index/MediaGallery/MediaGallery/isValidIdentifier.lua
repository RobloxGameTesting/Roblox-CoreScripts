local function isValidIdentifier(kind: string?): boolean
	return kind ~= nil and kind ~= "" and kind ~= "0"
end

return isValidIdentifier