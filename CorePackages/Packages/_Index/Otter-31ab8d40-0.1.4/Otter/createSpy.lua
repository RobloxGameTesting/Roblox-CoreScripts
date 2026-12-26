-- 3 of 3 functions are the same as in Otter 0.1.4 (Roblox/otter, MIT) and take their names from there

local function createSpy(inner)
	local self = {
		callCount = 0,
		values = {},
		valuesLength = 0,
	}

	function self.value(...)
		self.callCount += 1
		self.values = { ... }
		self.valuesLength = select("#", ...)

		if inner ~= nil then
			return inner(...)
		end
	end

	function self.assertCalledWith(_, ...)
		local len = select("#", ...)

		assert(self.valuesLength, len, "length of expected values differs from stored values")

		for i = 1, len do
			local expected = select(i, ...)
			assert(self.values[i], expected, "value differs")
		end
	end

	setmetatable(self, {
		__index = function(self, key)
			error(("%q is not a valid member of spy"):format(key))
		end,
	})

	return self
end

return createSpy