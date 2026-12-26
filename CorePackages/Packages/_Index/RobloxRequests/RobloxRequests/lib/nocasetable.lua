return function(items)
	local self = setmetatable({}, {
		__index = function(self, key)
			return rawget(self, key:lower())
		end,
		__newindex = function(self, key, value)
			rawset(self, key:lower(), value)
		end,
	})

	for k, item in pairs(items) do
		self[k] = item
	end

	return self
end