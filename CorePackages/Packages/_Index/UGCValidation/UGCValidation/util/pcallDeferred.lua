local Package = script.Parent.Parent

local Types = require(Package.util.Types)
local tryYield = require(Package.util.tryYield)

return function(callback, p)
	tryYield(p)
	return pcall(callback)
end