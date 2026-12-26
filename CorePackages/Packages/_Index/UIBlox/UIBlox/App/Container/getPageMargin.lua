local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local t = require(parent4.t)

return function(p): number
	assert(t.number(p))
	if p < 360 then
		return 12
	elseif p < 600 then
		return 24
	end
	return 48
end