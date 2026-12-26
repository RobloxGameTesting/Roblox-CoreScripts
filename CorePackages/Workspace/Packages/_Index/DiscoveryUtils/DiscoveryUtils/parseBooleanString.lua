local function parseBooleanString(kind: string?): boolean?
	if kind == nil then
		return nil
	end
	return kind == "true" or kind == "True" or kind == "1"
end
return parseBooleanString