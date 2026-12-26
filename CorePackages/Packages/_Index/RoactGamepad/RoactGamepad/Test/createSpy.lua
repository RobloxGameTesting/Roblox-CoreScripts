local function createSpy(callback)
	local self = {
		callCount = 0,
		values = {},
		valuesLength = 0,
	}

	function self.value(...)
		self.callCount += 1
		self.values = { ... }
		self.valuesLength = select("#", ...)

		if callback ~= nil then
			return callback(...)
		end
	end

	function self.assertCalledWith(_, ...)
		local count = select("#", ...)

		if self.valuesLength ~= count then
			error(("Expected %d arguments, but was called with %d arguments"):format(self.valuesLength, count), 2)
		end

		for i = 1, count do
			local result = select(i, ...)

			assert(
				self.values[i] == result,
				"value differs; got " .. tostring(self.values[i]) .. ", expected " .. tostring(result)
			)
		end
	end

	function self.captureValues(_, ...)
		local count = select("#", ...)
		local result = {}

		assert(self.valuesLength == count, "length of expected values differs from stored values")

		for i = 1, count do
			local key = select(i, ...)
			result[key] = self.values[i]
		end

		return result
	end

	setmetatable(self, {
		__index = function(self, key)
			error(("%q is not a valid member of spy"):format(key))
		end,
	})

	return self
end

return createSpy