local function resolveEnumItem(a: string, b: string)
	local success, result = pcall(function()
		return Enum[a][b]
	end)
	if success then
		return result
	end
	return nil
end

return resolveEnumItem