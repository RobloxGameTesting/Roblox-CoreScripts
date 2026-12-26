local Package = script.Parent.Parent

local Types = require(Package.util.Types)
local getExpectedPartSize = require(Package.util.getExpectedPartSize)

return function(items, callback, p)
	local result = {}
	for _, item in items do
		local result2 = callback(item)
		local ratio = getExpectedPartSize(result2, p) / getExpectedPartSize(result2, p, true)
		result[item] = ratio
	end

	return result
end