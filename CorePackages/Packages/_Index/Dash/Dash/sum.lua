local parent = script.Parent
local reduce = require(parent.reduce)

local function sum(p)
	return reduce(p, function(p: number, value)
		return p + value
	end, 0)
end

return sum