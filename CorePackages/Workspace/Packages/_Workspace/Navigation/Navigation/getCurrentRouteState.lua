local types = require(script.Parent.types)
local getCurrentNavigationState = require(script.Parent.getCurrentNavigationState)

local function getCurrentRouteState(p)
	if not p then
		return nil
	elseif not p.state then
		return nil
	end
	return (getCurrentNavigationState(p.state))
end

return getCurrentRouteState