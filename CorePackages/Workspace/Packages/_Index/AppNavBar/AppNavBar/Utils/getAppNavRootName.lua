local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local Navigation = require(parent3.Navigation)

local getPageNameFromRoute = require(parent.getPageNameFromRoute)

return function(p)
	if not p or not p.routes or not p.routes[1] then
		return nil
	end

	return getPageNameFromRoute(p.routes[1])
end