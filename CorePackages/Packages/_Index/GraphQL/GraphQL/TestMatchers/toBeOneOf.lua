local toArrayContains = require(script.Parent.toArrayContains)

local function toBeOneOf(a, b)
	return toArrayContains(b, a)
end

return toBeOneOf