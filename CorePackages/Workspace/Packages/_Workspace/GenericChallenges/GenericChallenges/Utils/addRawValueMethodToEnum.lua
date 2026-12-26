return function(value, items)
	local dict = {}
	for k, item in pairs(items) do
		dict[value[k]] = item
	end

	local metatable = getmetatable(value)
	local __index = metatable.__index
	function metatable:__index(key)
		if key == "toRawValue" then
			return function(key)
				return dict[key]
			end
		end
		return __index[key]
	end
end