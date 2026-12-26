local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean
local Error = LuauPolyfill.Error
local AstFromType = {}
local GraphQL = require(Package.GraphQL)
local isNonNullType = GraphQL.isNonNullType
local Kind = GraphQL.Kind

local isListType = GraphQL.isListType

local inspect = require(script.Parent.inspect).inspect

local function astFromType(ofType)
	if Boolean.toJSBoolean(isNonNullType(ofType)) then
		local kind = astFromType(ofType.ofType)
		if kind.kind == Kind.NON_NULL_TYPE then
			error(
				Error.new(
					("Invalid type node %s. Inner type of non-null type cannot be a non-null type."):format(
						tostring(inspect(ofType))
					)
				)
			)
		end

		return { kind = Kind.NON_NULL_TYPE, type = kind }
	end
	if Boolean.toJSBoolean(isListType(ofType)) then
		return { kind = Kind.LIST_TYPE, type = astFromType(ofType.ofType) }
	end
	return { kind = Kind.NAMED_TYPE, name = { kind = Kind.NAME, value = ofType.name } }
end
AstFromType.astFromType = astFromType
return AstFromType