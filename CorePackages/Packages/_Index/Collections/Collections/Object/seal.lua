local parent = script.Parent
local parent2 = parent.Parent.Parent

local ES7Types = require(parent2.ES7Types)

return function(p)
	return table.freeze(p)
end