-- 1 of 2 functions is the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and takes its names from there; others: the main chunk

local Mutation = {}
local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local LuauPolyfill = require(parent2.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean

local core = require(parent.core)

local types = require(script.Parent.types)

local useMutation = require(script.Parent.Parent.hooks).useMutation

function Mutation.Mutation(props)
	local runMutation, result = table.unpack(useMutation(props.mutation, props), 1, 2)
	if Boolean.toJSBoolean(props.children) then
		return props.children(runMutation, result)
	end
	return nil
end

return Mutation