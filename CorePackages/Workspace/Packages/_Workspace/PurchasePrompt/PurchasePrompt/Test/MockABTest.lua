local MockABTest = {}

function MockABTest.new(options)
	local functions = {}

	local options2 = options or {}

	function functions.getLayerData(key)
		return options2[key]
	end

	function functions.logUserLayerExposure(key)
		return options2[key]
	end

	return functions
end

return MockABTest