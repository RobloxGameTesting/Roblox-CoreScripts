local shallowEqual = require(script.Parent.Parent.shallowEqual)
local toString = require(script.Parent.Parent.toString)

local function expectTable(p)
	return {
		toEqual = function(expected)
			assert(
				shallowEqual(p, expected),
				string.format("expected: %s\ninstead got: %s", toString(expected), toString(p))
			)
		end,
	}
end

return expectTable