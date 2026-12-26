local function makeActionCreator(name, ...)
	local args = { ... }

	assert(type(name) == "string", "Bad argument #1 to makeActionCreator, expected string")

	for i = 1, select("#", ...) do
		assert(
			typeof(select(i, ...)) == "string",
			"Bad argument to makeActionCreator, all arguments must be of type string"
		)
	end

	return setmetatable({ name = name }, {
		__call = function(self, ...)
			local result = { type = name }

			assert(select("#", ...) == #args, "Incorrect number of arguments provided to action creator " .. name)

			for i, arg in ipairs(args) do
				result[arg] = select(i, ...)
			end

			return result
		end,
	})
end

return makeActionCreator