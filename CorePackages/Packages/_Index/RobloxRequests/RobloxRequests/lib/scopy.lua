local function deepcopy(value)
	local typeName = type(value)
	local v

	if typeName == "table" then
		v = {}
		for k, value2 in next, value, nil do
			v[deepcopy(k)] = deepcopy(value2)
		end
		setmetatable(v, deepcopy(getmetatable(value)))
	else
		v = value
	end
	return v
end

return deepcopy