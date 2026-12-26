local function bindingValidator(callback)
	return function(object): boolean
		local result = string.match(tostring(object), "RoactBinding")

		if typeof(object) ~= "table" or not result then
			warn(string.format("RoactBinding expected, got %s", typeof(object)))
			return false
		end

		local success, result2 = pcall(function()
			return object:getValue()
		end)

		if not success then
			warn("getValue() not defined")
			return false
		end

		local success2, result3 = callback(result2)
		if not success2 then
			warn(string.format("RoactBinding value: %s", result3))
			return false
		end

		return true
	end
end

return bindingValidator