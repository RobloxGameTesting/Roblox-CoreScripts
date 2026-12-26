-- 1 of 1 functions is the same as in Cryo 1.1.0 (Roblox/cryo, MIT) and takes its names from there

local function map(collection, mapper)
	local new = {}

	for key, value in collection do
		local mappedValue, mappedKey = mapper(value, key)
		local newKey = if mappedKey == nil then key else mappedKey

		if mappedValue ~= nil then
			new[newKey] = mappedValue
		end
	end

	return new
end

return map