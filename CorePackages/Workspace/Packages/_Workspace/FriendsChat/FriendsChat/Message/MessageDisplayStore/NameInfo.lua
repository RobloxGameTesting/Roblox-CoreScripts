local function isNameLoading(p): boolean
	local name = if p ~= nil then p.name else nil
	return name == nil or name == ""
end

return { isNameLoading = isNameLoading }