-- 2 of 2 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local exports = {}
local srcWorkspace = script.Parent.Parent.Parent
local Packages = srcWorkspace.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array

function exports.isNonEmptyArray(value)
	return (function()
		if Array.isArray(value) then
			return #value > 0
		end
		return Array.isArray(value)
	end)()
end

return exports