-- 3 of 3 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local exports = {}
local srcWorkspace = script.Parent.Parent.Parent
local rootWorkspace = srcWorkspace.Parent
local LuauPolyfill = require(rootWorkspace.LuauPolyfill)
local Object = LuauPolyfill.Object

local types = require(script.Parent.Parent.core.types)

function exports.createOperation(starting, operation_)
	local context = Object.assign({}, starting)
	local function setContext(_self, next)
		if typeof(next) == "function" then
			context = Object.assign({}, context, next(context))
		else
			context = Object.assign({}, context, next)
		end
	end

	local function getContext(_)
		return Object.assign({}, context)
	end

	return setmetatable(operation_, { __index = { setContext = setContext, getContext = getContext } })
end

return exports