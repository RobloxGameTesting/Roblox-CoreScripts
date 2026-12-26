return function(name, callback)
	assert(type(name) == "string", "A name must be provided to create an Action")
	assert(type(callback) == "function", "A function must be provided to create an Action")

	return setmetatable({ name = name }, {
		__call = function(self, ...)
			local result = callback(...)

			assert(type(result) == "table", "An action must return a table")

			result.type = name

			return result
		end,
	})
end