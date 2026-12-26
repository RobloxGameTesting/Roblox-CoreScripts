-- 3 of 3 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local rootWorkspace = script.Parent.Parent.Parent
local LuauPolyfill = require(rootWorkspace.LuauPolyfill)

local Object = LuauPolyfill.Object.assign({}, LuauPolyfill.Object, {
	getPrototypeOf = function(obj)
		local prototype = getmetatable(obj)
		return prototype ~= false and prototype or nil
	end,
	create = function(proto, properties)
		if properties == nil then
			properties = {}
		end
		return setmetatable(properties, proto)
	end,
})

return Object