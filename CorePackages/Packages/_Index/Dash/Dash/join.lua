local parent = script.Parent
local Types = require(parent.Types)
local assign = require(parent.assign)

local function join(...)
	return assign({}, ...)
end

return join