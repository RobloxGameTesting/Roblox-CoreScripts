-- 2 of 2 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local astImport = require(script.Parent.Parent.language.ast)

local Kind = require(script.Parent.Parent.language.kinds).Kind

local exports = {}

function exports.getOperationAST(documentAST, operationName: string?)
	local operation
	for _, definition in pairs(documentAST.definitions) do
		if definition.kind == Kind.OPERATION_DEFINITION then
			if operationName == nil then
				if operation then
					return nil
				end
				operation = definition
			elseif definition.name and definition.name.value == operationName then
				return definition
			end
		end
	end
	return operation
end

return exports