-- 6 of 7 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent

local parent = Package.Parent
local LuauPolyfill = require(parent.LuauPolyfill)

local Array = LuauPolyfill.Array

local NULL = require(Package.luaUtils.null)
local isNillish = require(Package.luaUtils.isNillish).isNillish

local ObjMap = require(Package.jsutils.ObjMap)

local keyMap = require(Package.jsutils.keyMap).keyMap
local inspect = require(Package.jsutils.inspect).inspect
local printPathArray = require(Package.jsutils.printPathArray).printPathArray

local ErrorGraphQLError = require(Package.error.GraphQLError)
local GraphQLError = ErrorGraphQLError.GraphQLError

local language = Package.language
local ast = require(language.ast)

local Kind = require(language.kinds).Kind
local print_ = require(language.printer).print

local kind = Package.type
local schema2 = require(kind.schema)

local definition = require(kind.definition)

local directives = require(kind.directives)

local typeDefinition = require(Package.type.definition)
local isInputType = typeDefinition.isInputType
local isNonNullType = typeDefinition.isNonNullType

local typeFromAST = require(Package.utilities.typeFromAST).typeFromAST
local valueFromAST = require(Package.utilities.valueFromAST).valueFromAST
local coerceInputValue = require(Package.utilities.coerceInputValue).coerceInputValue

local coerceVariableValues

local hasOwnProperty

local function getVariableValues(schema, varDefNodes, inputs, options)
	local errors = {}
	local maxErrors
	if options ~= nil then
		maxErrors = options.maxErrors
	end

	local ok, coerced = pcall(coerceVariableValues, schema, varDefNodes, inputs, function(error_)
		if maxErrors ~= nil and #errors >= maxErrors then
			error(
				GraphQLError.new(
					"Too many errors processing variables, error limit reached. Execution aborted."
				)
			)
		end
		table.insert(errors, error_)
	end)

	if not ok then
		table.insert(errors, coerced)
	end

	if #errors == 0 then
		return { coerced = coerced }
	end

	return { errors = errors }
end

function coerceVariableValues(schema, varDefNodes, inputs, onError)
	local coercedValues = {}
	for _, varDefNode in ipairs(varDefNodes) do
		local varName = varDefNode.variable.name.value
		local varType = typeFromAST(schema, varDefNode.type)
		if not isInputType(varType) then
			local varTypeStr = print_(varDefNode.type)
			onError(
				GraphQLError.new(
					('Variable "$%s" expected value of type "%s" which cannot be used as an input type.'):format(
						varName,
						varTypeStr
					),
					varDefNode.type
				)
			)
		elseif hasOwnProperty(inputs, varName) then
			local value = inputs[varName]
			if value == NULL and isNonNullType(varType) then
				local varTypeStr = inspect(varType)
				onError(
					GraphQLError.new(
						('Variable "$%s" of non-null type "%s" must not be null.'):format(
							varName,
							varTypeStr
						),
						varDefNode
					)
				)
			else
				coercedValues[varName] = coerceInputValue(value, varType, function(path, invalidValue, error_)
					local prefix = ('Variable "$%s" got invalid value '):format(varName) .. inspect(invalidValue)
					if #path > 0 then
						prefix ..= (' at "%s%s"'):format(varName, printPathArray(path))
					end
					onError(
						GraphQLError.new(
							prefix .. "; " .. error_.message,
							varDefNode,
							nil,
							nil,
							nil,
							error_.originalError
						)
					)
				end)
			end
		elseif varDefNode.defaultValue then
			coercedValues[varName] = valueFromAST(varDefNode.defaultValue, varType)
		elseif isNonNullType(varType) then
			local varTypeStr = inspect(varType)
			onError(
				GraphQLError.new(
					('Variable "$%s" of required type "%s" was not provided.'):format(
						varName,
						varTypeStr
					),
					varDefNode
				)
			)
		end
	end

	return coercedValues
end

local function getArgumentValues(def, node, variableValues)
	local coercedValues = {}

	local argumentNodes = if node.arguments then node.arguments else {}
	local argNodeMap = keyMap(argumentNodes, function(p)
		return p.name.value
	end)

	for _, argDef in ipairs(def.args) do
		local name = argDef.name
		local argType = argDef.type

		local argumentNode = argNodeMap[name]

		if not argumentNode then
			if argDef.defaultValue ~= nil then
				coercedValues[name] = argDef.defaultValue
			elseif isNonNullType(argType) then
				error(
					GraphQLError.new(
						('Argument "%s" of required type "%s" '):format(name, inspect(argType)) .. "was not provided.",
						node
					)
				)
			end
		else
			local valueNode = argumentNode.value
			local isNull = valueNode.kind == Kind.NULL

			if valueNode.kind == Kind.VARIABLE then
				local variableName = valueNode.name.value
				if variableValues == nil or not hasOwnProperty(variableValues, variableName) then
					if argDef.defaultValue ~= nil then
						coercedValues[name] = argDef.defaultValue
						continue
					elseif not isNonNullType(argType) then
						continue
					end
					error(
						GraphQLError.new(
							('Argument "%s" of required type "%s" '):format(name, inspect(argType))
								.. ('was provided the variable "$%s" which was not provided a runtime value.'):format(variableName),
							valueNode
						)
					)
					continue
				end

				isNull = isNillish(variableValues[variableName])
			end

			if isNull and isNonNullType(argType) then
				error(
					GraphQLError.new(
						('Argument "%s" of non-null type "%s" '):format(name, inspect(argType)) .. "must not be null.",
						valueNode
					)
				)
			end

			local coercedValue = valueFromAST(valueNode, argType, variableValues)
			if coercedValue == nil then
				error(
					GraphQLError.new(
						('Argument "%s" has invalid value %s.'):format(name, print_(valueNode)),
						valueNode
					)
				)
			end

			coercedValues[name] = coercedValue
		end
	end
	return coercedValues
end

local function getDirectiveValues(directiveDef, node, variableValues)
	local directiveNode = if node.directives
		then Array.find(node.directives, function(directive)
			return directive.name.value == directiveDef.name
		end)
		else nil

	if directiveNode then
		return getArgumentValues(directiveDef, directiveNode, variableValues)
	end

	return nil
end

function hasOwnProperty(instance, name: string): boolean
	return instance[name] ~= nil
end

return {
	getVariableValues = getVariableValues,
	getArgumentValues = getArgumentValues,
	getDirectiveValues = getDirectiveValues,
}