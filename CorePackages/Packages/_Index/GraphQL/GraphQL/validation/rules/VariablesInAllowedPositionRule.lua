-- 4 of 5 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local inspect = require(Package.jsutils.inspect).inspect
local GraphQLError = require(Package.error.GraphQLError).GraphQLError
local Kind = require(Package.language.kinds).Kind
local definition = require(Package.type.definition)
local isNonNullType = definition.isNonNullType
local utilities = Package.utilities
local typeFromAST = require(utilities.typeFromAST).typeFromAST
local isTypeSubTypeOf = require(utilities.typeComparators).isTypeSubTypeOf

local VariablesInAllowedPositionRule = {}

local allowedVariableUsage

function VariablesInAllowedPositionRule.VariablesInAllowedPositionRule(context)
	local varDefMap = {}

	return {
		OperationDefinition = {
			enter = function()
				varDefMap = {}
			end,
			leave = function(_self, operation)
				local usages = context:getRecursiveVariableUsages(operation)

				for _, usage in ipairs(usages) do
					local node = usage.node
					local type_ = usage.type
					local defaultValue = usage.defaultValue
					local varName = node.name.value
					local varDef = varDefMap[varName]

					if not varDef or not type_ then
						continue
					end

					local schema = context:getSchema()
					local varType = typeFromAST(schema, varDef.type)
					if not varType or allowedVariableUsage(
						schema,
						varType,
						varDef.defaultValue,
						type_,
						defaultValue
					) then
						continue
					end

					local varTypeStr = inspect(varType)
					local typeStr = inspect(type_)

					context:reportError(
						GraphQLError.new(
							('Variable "$%s" of type "%s" used in position expecting type "%s".'):format(
								varName,
								varTypeStr,
								typeStr
							),
							{ varDef, node }
						)
					)
				end
			end,
		},
		VariableDefinition = function(_self, node)
			varDefMap[node.variable.name.value] = node
		end,
	}
end

function allowedVariableUsage(schema, varType, varDefaultValue, locationType, locationDefaultValue)
	if isNonNullType(locationType) and not isNonNullType(varType) then
		local hasLocationDefaultValue = locationDefaultValue ~= nil
		if (varDefaultValue == nil or varDefaultValue.kind == Kind.NULL) and not hasLocationDefaultValue then
			return false
		end
		local nullableLocationType = locationType.ofType
		return isTypeSubTypeOf(schema, varType, nullableLocationType)
	end
	return isTypeSubTypeOf(schema, varType, locationType)
end

return VariablesInAllowedPositionRule