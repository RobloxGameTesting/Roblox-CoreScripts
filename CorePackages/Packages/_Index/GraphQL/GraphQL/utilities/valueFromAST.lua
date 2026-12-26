-- 3 of 3 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent
local objMapImport = require(srcWorkspace.jsutils.ObjMap)

local keyMap = require(srcWorkspace.jsutils.keyMap).keyMap
local inspect = require(srcWorkspace.jsutils.inspect).inspect
local invariant = require(srcWorkspace.jsutils.invariant).invariant

local astImport = require(srcWorkspace.language.ast)

local Kind = require(srcWorkspace.language.kinds).Kind

local definitionImport = require(srcWorkspace.type.definition)

local isLeafType = definitionImport.isLeafType
local isInputObjectType = definitionImport.isInputObjectType
local isListType = definitionImport.isListType
local isNonNullType = definitionImport.isNonNullType

local NULL = require(srcWorkspace.luaUtils.null)

local isMissingVariable

local function valueFromAST(valueNode, type_, variables)
	if not valueNode then
		return
	end

	if valueNode.kind == Kind.VARIABLE then
		local variableName = valueNode.name.value
		if variables == nil or variables[variableName] == nil then
			return
		end

		local variableValue = variables[variableName]

		if variableValue == NULL and isNonNullType(type_) then
			return
		end

		return variableValue
	end
	if isNonNullType(type_) then
		if valueNode.kind == Kind.NULL then
			return
		end
		return valueFromAST(valueNode, type_.ofType, variables)
	end

	if valueNode.kind == Kind.NULL then
		return NULL
	end

	if isListType(type_) then
		local itemType = type_.ofType
		if valueNode.kind == Kind.LIST then
			local coercedValues = {}

			for _, itemNode in ipairs(valueNode.values) do
				if isMissingVariable(itemNode, variables) then
					if isNonNullType(itemType) then
						return
					end
					table.insert(coercedValues, NULL)
				else
					local itemValue = valueFromAST(itemNode, itemType, variables)
					if itemValue == nil then
						return
					end
					table.insert(coercedValues, itemValue)
				end
			end
			return coercedValues
		end

		local coercedValue = valueFromAST(valueNode, itemType, variables)
		if coercedValue == nil then
			return
		end
		return { coercedValue }
	end

	if isInputObjectType(type_) then
		if valueNode.kind ~= Kind.OBJECT then
			return
		end

		local coercedObj = {}

		local fieldNodes = keyMap(valueNode.fields, function(p)
			return p.name.value
		end)

		for _, field in ipairs(type_:getFields():values()) do
			local fieldNode = fieldNodes[field.name]
			if not fieldNode or isMissingVariable(fieldNode.value, variables) then
				if field.defaultValue ~= nil then
					coercedObj[field.name] = field.defaultValue
				elseif isNonNullType(field.type) then
					return
				end
			else
				local fieldValue = valueFromAST(fieldNode.value, field.type, variables)
				if fieldValue == nil then
					return
				end
				coercedObj[field.name] = fieldValue
			end
		end
		return coercedObj
	end

	if isLeafType(type_) then
		local result

		local ok_ = pcall(function()
			result = type_:parseLiteral(valueNode, variables)
		end)

		if not ok_ then
			return
		end

		if result == nil then
			return
		end

		return result
	end

	invariant(false, "Unexpected input type: " .. inspect(type_))
end

function isMissingVariable(valueNode, variables): boolean
	return valueNode.kind == Kind.VARIABLE and (variables == nil or variables[valueNode.name.value] == nil)
end

return { valueFromAST = valueFromAST }