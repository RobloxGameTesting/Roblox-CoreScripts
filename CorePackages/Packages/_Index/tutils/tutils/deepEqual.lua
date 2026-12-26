local function deepEqual(value, value2, path): boolean
	if value == value2 then
		return true
	end
	local typeName = type(value)
	local typeName2 = type(value2)
	if typeName ~= typeName2 then
		return false
	end
	if typeName ~= "table" then
		return false
	end

	if not path then
		local metatable = getmetatable(value)
		if metatable and metatable.__eq then
			return value == value2
		end
	end

	local set = {}

	for k, value3 in pairs(value) do
		local value4 = value2[k]
		if value4 == nil or not deepEqual(value3, value4, path) then
			return false
		end
		set[k] = true
	end

	for k, _ in pairs(value2) do
		if not set[k] then
			return false
		end
	end
	return true
end

return deepEqual