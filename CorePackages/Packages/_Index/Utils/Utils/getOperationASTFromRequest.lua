local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean
local Error = LuauPolyfill.Error
local GetOperationASTFromRequest = {}
local GraphQL = require(Package.GraphQL)

local getOperationAST = GraphQL.getOperationAST

local Interfaces = require(script.Parent.Interfaces)

local memoize1 = require(script.Parent.memoize).memoize1

local function getOperationASTFromDocument(document, operationName: string?)
	local operationAST = getOperationAST(document, operationName)
	if not Boolean.toJSBoolean(operationAST) then
		error(
			Error.new(
				("Cannot infer operation %s"):format(
					tostring(Boolean.toJSBoolean(operationName) and operationName or "")
				)
			)
		)
	end

	return operationAST
end

GetOperationASTFromRequest.getOperationASTFromDocument = getOperationASTFromDocument
local getOperationASTFromRequest = memoize1(function(p)
	return getOperationASTFromDocument(p.document, p.operationName)
end)
GetOperationASTFromRequest.getOperationASTFromRequest = getOperationASTFromRequest
return GetOperationASTFromRequest