local function toUnifiedCategoryId(p: string?): number?
	return if p ~= nil then tonumber(p) else nil
end

return toUnifiedCategoryId