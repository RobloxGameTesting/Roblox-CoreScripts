-- 4 of 4 functions are the same as in Merge 0.3.2 (Roblox, MIT) and take their names from there

local Packages = script.Parent.Parent.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean
local instanceof = LuauPolyfill.instanceof
local exports = {}
local graphqlModule = require(Packages.GraphQL)

local Source = graphqlModule.Source
local Kind = graphqlModule.Kind
function exports.isStringTypes(value): boolean
	return typeof(value) == "string"
end

function exports.isSourceTypes(p)
	return instanceof(p, Source)
end

function exports.extractType(type_)
	local visitedType = type_
	while visitedType.kind == Kind.LIST_TYPE or visitedType.kind == "NonNullType" do
		visitedType = visitedType.type
	end

	return visitedType
end

function exports.isWrappingTypeNode(node): boolean
	return node.kind ~= Kind.NAMED_TYPE
end

local function isListTypeNode(type_): boolean -- 1 equivalent call inferred from this helper
	return type_.kind == Kind.LIST_TYPE
end
exports.isListTypeNode = isListTypeNode
local function isNonNullTypeNode(type_): boolean -- 1 equivalent call inferred from this helper
	return type_.kind == Kind.NON_NULL_TYPE
end
exports.isNonNullTypeNode = isNonNullTypeNode
local function printTypeNode(type_)
	if Boolean.toJSBoolean(isListTypeNode(type_)) then -- inferred equivalent call
		return ("[%s]"):format(printTypeNode(type_.type))
	end

	if Boolean.toJSBoolean(isNonNullTypeNode(type_)) then -- inferred equivalent call
		return ("%s!"):format(printTypeNode(type_.type))
	end

	return type_.name.value
end

exports.printTypeNode = printTypeNode
local CompareVal = { A_SMALLER_THAN_B = -1, A_EQUALS_B = 0, A_GREATER_THAN_B = 1 }

exports.CompareVal = CompareVal

function exports.defaultStringComparator(a: string?, b: string?)
	if a == nil and b == nil then
		return CompareVal.A_EQUALS_B
	end

	if a == nil then
		return CompareVal.A_SMALLER_THAN_B
	end

	if b == nil then
		return CompareVal.A_GREATER_THAN_B
	end

	if a < b then
		return CompareVal.A_SMALLER_THAN_B
	end

	if a > b then
		return CompareVal.A_GREATER_THAN_B
	end
	return CompareVal.A_EQUALS_B
end

return exports