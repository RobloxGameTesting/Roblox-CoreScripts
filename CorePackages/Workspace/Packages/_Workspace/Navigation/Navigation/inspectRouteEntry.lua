local types = require(script.Parent.types)

local __DEV__ = _G.__DEV__

local function inspectRouteEntry(items)
	local key, value = next(items)
	if __DEV__ then
		assert(key and value, "route entry should contain exactly one route config")
	end
	return key, value
end

return inspectRouteEntry