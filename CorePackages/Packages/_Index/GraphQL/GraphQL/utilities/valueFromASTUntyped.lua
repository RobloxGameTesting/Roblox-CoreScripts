-- 1 of 2 functions is the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and takes its names from there; others: the main chunk

local parent = script.Parent.Parent
local parent2 = parent.Parent
local jsutils = parent.jsutils
local language = parent.language

local LuauPolyfill = require(parent2.LuauPolyfill)
local Array = LuauPolyfill.Array
local coerceToTable = LuauPolyfill.coerceToTable

local NULL = require(parent.luaUtils.null)

local ObjMap = require(jsutils.ObjMap)

local inspect = require(jsutils.inspect).inspect
local invariant = require(jsutils.invariant).invariant
local keyValMap = require(jsutils.keyValMap).keyValMap

local Kind = require(language.kinds).Kind
local ast = require(language.ast)

local function valueFromASTUntyped(valueNode, variables)
	if valueNode.kind == Kind.NULL then
		return NULL
	elseif valueNode.kind == Kind.INT then
		return tonumber(valueNode.value, 10)
	elseif valueNode.kind == Kind.FLOAT then
		return tonumber(valueNode.value)
	elseif valueNode.kind == Kind.STRING or valueNode.kind == Kind.ENUM or valueNode.kind == Kind.BOOLEAN then
		return valueNode.value
	elseif valueNode.kind == Kind.LIST then
		return Array.map(valueNode.values, function(value)
			return valueFromASTUntyped(value, variables)
		end)
	elseif valueNode.kind == Kind.OBJECT then
		return coerceToTable(keyValMap(valueNode.fields, function(p)
			return p.name.value
		end, function(p)
			return valueFromASTUntyped(p.value, variables)
		end))
	elseif valueNode.kind == Kind.VARIABLE then
		return variables and variables[valueNode.name.value]
	end

	invariant(false, "Unexpected value node: " .. inspect(valueNode))

	error("Unexpected value node: " .. inspect(valueNode))
end

return { valueFromASTUntyped = valueFromASTUntyped }