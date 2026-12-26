-- 1 of 2 functions is the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and takes its names from there; others: the main chunk

local TransformOperation = {}
local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local LuauPolyfill = require(parent2.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean

local types = require(script.Parent.Parent.core.types)

local getOperationName = require(script.Parent.Parent.Parent.utilities).getOperationName

function TransformOperation.transformOperation(operation)
	local transformedOperation = {
		variables = Boolean.toJSBoolean(operation.variables) and operation.variables or {},
		extensions = Boolean.toJSBoolean(operation.extensions) and operation.extensions or {},
		operationName = operation.operationName,
		query = operation.query,
	}

	if not Boolean.toJSBoolean(transformedOperation.operationName) then
		if typeof(transformedOperation.query) ~= "string" then
			transformedOperation.operationName = Boolean.toJSBoolean(getOperationName(transformedOperation.query))
				and getOperationName(transformedOperation.query)
				or nil
		else
			transformedOperation.operationName = ""
		end
	end
	return transformedOperation
end

return TransformOperation