local function toNonEmptyString(value)
	return if typeof(value) == "string" and value ~= "" then value else nil
end

return toNonEmptyString