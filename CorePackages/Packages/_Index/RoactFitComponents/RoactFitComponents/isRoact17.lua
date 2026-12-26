local parent = script.Parent
local parent2 = parent.Parent

local Roact = require(parent2.Roact)

return function(): boolean
	return Roact.Ref == "ref"
end