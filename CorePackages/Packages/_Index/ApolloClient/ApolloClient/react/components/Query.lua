-- 1 of 2 functions is the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and takes its names from there; others: the main chunk

local Query = {}
local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local LuauPolyfill = require(parent2.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object

local core = require(parent.core)

local types = require(script.Parent.types)

local useQuery = require(script.Parent.Parent.hooks).useQuery

function Query.Query(props)
	local children = props.children
	local query = props.query
	local options = Object.assign({}, props, { children = Object.None, query = Object.None })

	local result = useQuery(query, options)

	if Boolean.toJSBoolean(result) then
		return children(result)
	end
	return nil
end

return Query