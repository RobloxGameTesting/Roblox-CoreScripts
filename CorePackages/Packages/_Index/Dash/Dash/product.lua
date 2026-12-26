local parent = script.Parent
local reduce = require(parent.reduce)

local function product(player)
	return reduce(player, function(p: number, value)
		return p * value
	end, 1)
end

return product