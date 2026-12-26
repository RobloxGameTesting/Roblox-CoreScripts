local function isNonNullObject(p): boolean
	return p ~= nil and type(p) == "table"
end

return { isNonNullObject = isNonNullObject }