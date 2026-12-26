-- 2 of 2 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local rootWorkspace = script.Parent.Parent.Parent.Parent
local LuauPolyfill = require(rootWorkspace.LuauPolyfill)
local WeakMap = LuauPolyfill.WeakMap

local React = require(rootWorkspace.React)
local core = require(script.Parent.Parent.Parent.core)

local cache = WeakMap.new()

local function getApolloContext()
	local context = cache:get(React.createContext)
	if context == nil then
		context = React.createContext({})
		context.displayName = "ApolloContext"
		cache:set(React.createContext, context)
	end
	return context
end

return {
	getApolloContext = getApolloContext,
	resetApolloContext = function()
		cache = WeakMap.new()
	end,
}