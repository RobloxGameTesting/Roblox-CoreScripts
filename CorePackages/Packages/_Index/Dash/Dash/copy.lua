local parent = script.Parent
local Types = require(parent.Types)

local function copy(p)
	return table.clone(p)
end

return copy