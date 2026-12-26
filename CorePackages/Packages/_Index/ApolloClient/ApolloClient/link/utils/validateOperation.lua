-- 1 of 2 functions is the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and takes its names from there; others: the main chunk

local ValidateOperation = {}
local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local LuauPolyfill = require(parent2.LuauPolyfill)
local Array, Object = LuauPolyfill.Array, LuauPolyfill.Object
local InvariantError = require(parent.jsutils.invariant).InvariantError

local types = require(script.Parent.Parent.core.types)

function ValidateOperation.validateOperation(operation)
	local OPERATION_FIELDS = { "query", "operationName", "variables", "extensions", "context" }
	for _, key in ipairs(Object.keys(operation)) do
		if Array.indexOf(OPERATION_FIELDS, key) < 0 then
			error(InvariantError.new(("illegal argument: %s"):format(key)))
		end
	end

	return operation
end

return ValidateOperation