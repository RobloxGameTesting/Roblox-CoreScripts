local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Error = LuauPolyfill.Error
local Map = LuauPolyfill.Map
local Object = LuauPolyfill.Object

local PrintSchemaWithDirectives = {}
local GraphQL = require(Package.GraphQL)

local Print = GraphQL.print

local Kind = GraphQL.Kind
local isSpecifiedScalarType = GraphQL.isSpecifiedScalarType
local isIntrospectionType = GraphQL.isIntrospectionType

local isSpecifiedDirective = GraphQL.isSpecifiedDirective

local astFromValue = GraphQL.astFromValue

local GraphQLDeprecatedDirective = GraphQL.GraphQLDeprecatedDirective
local isObjectType = GraphQL.isObjectType

local isInterfaceType = GraphQL.isInterfaceType
local isUnionType = GraphQL.isUnionType

local isInputObjectType = GraphQL.isInputObjectType

local isEnumType = GraphQL.isEnumType
local isScalarType = GraphQL.isScalarType

local types = require(script.Parent.types)

local astFromType = require(script.Parent.astFromType).astFromType
local getDirectivesInExtensions = require(script.Parent["get-directives"]).getDirectivesInExtensions
local astFromValueUntyped = require(script.Parent.astFromValueUntyped).astFromValueUntyped
local isSome = require(script.Parent.helpers).isSome
local getRootTypeMap = require(script.Parent.rootTypes).getRootTypeMap

local astFromSchema
local astFromDirective
local makeDirectiveNode
local getDirectiveNodes
local astFromObjectType
local makeDirectiveNodes
local astFromEnumValue
local makeDeprecatedDirective
local astFromInterfaceType
local astFromUnionType
local astFromInputObjectType
local astFromEnumType
local astFromScalarType
local astFromArg
local astFromField
local astFromInputField

local NULL = GraphQL.NULL

local function getDocumentNodeFromSchema(object, p)
	local v = if p ~= nil then p else {}
	local pathToDirectivesInExtensions = v.pathToDirectivesInExtensions
	local typeMap = object:getTypeMap()
	local state = astFromSchema(object, pathToDirectivesInExtensions)
	local definitions = if state ~= nil then { state } else {}
	local directives = object:getDirectives()
	for _, directive in directives do
		if not Boolean.toJSBoolean(isSpecifiedDirective(directive)) then
			table.insert(definitions, astFromDirective(directive, object, pathToDirectivesInExtensions))
		end
	end

	for _, kind in typeMap do
		local entry = kind[1]
		local result = typeMap:get(entry)

		local specifiedScalarType = isSpecifiedScalarType(result)
		local introspectionType = isIntrospectionType(result)

		if specifiedScalarType or introspectionType then
			continue
		end

		if Boolean.toJSBoolean(isObjectType(result)) then
			table.insert(
				definitions,
				astFromObjectType(result, object, pathToDirectivesInExtensions)
			)
		elseif Boolean.toJSBoolean(isInterfaceType(result)) then
			table.insert(
				definitions,
				astFromInterfaceType(result, object, pathToDirectivesInExtensions)
			)
		elseif Boolean.toJSBoolean(isUnionType(result)) then
			table.insert(definitions, astFromUnionType(result, object, pathToDirectivesInExtensions))
		elseif Boolean.toJSBoolean(isInputObjectType(result)) then
			table.insert(
				definitions,
				astFromInputObjectType(result, object, pathToDirectivesInExtensions)
			)
		elseif Boolean.toJSBoolean(isEnumType(result)) then
			table.insert(definitions, astFromEnumType(result, object, pathToDirectivesInExtensions))
		elseif Boolean.toJSBoolean(isScalarType(result)) then
			table.insert(
				definitions,
				astFromScalarType(result, object, pathToDirectivesInExtensions)
			)
		else
			error(Error.new(("Unknown type %s."):format(tostring(result))))
		end
	end
	return { kind = Kind.DOCUMENT, definitions = definitions }
end
PrintSchemaWithDirectives.getDocumentNodeFromSchema = getDocumentNodeFromSchema

function PrintSchemaWithDirectives.printSchemaWithDirectives(object, p)
	local v = if p ~= nil then p else {}
	local documentNode = getDocumentNodeFromSchema(object, v)
	return Print(documentNode)
end

function astFromSchema(data, pathToDirectivesInExtensions)
	local map = Map.new({
		{ "query", Object.None },
		{ "mutation", Object.None },
		{ "subscription", Object.None },
	})

	local list = {}

	if data.astNode ~= nil then
		table.insert(list, data.astNode)
	end

	if data.extensionASTNodes ~= nil then
		for _, extensionASTNode in data.extensionASTNodes do
			table.insert(list, extensionASTNode)
		end
	end
	for _, item in list do
		if not Boolean.toJSBoolean(item.operationTypes) then
			continue
		end
		for _, operationType in item.operationTypes do
			map:set(operationType.operation, operationType)
		end
	end

	local rootTypeMap = getRootTypeMap(data)
	for _, list2 in map do
		local operation, v = table.unpack(list2, 1, 2)
		local result = rootTypeMap:get(operation)
		if result == nil then
			continue
		end
		local kind = astFromType(result)
		if v ~= nil and v ~= Object.None then
			v.type = kind
		else
			map:set(operation, {
				kind = Kind.OPERATION_TYPE_DEFINITION,
				operation = operation,
				type = kind,
			})
		end
	end

	local filtered = Array.filter(Array.concat({}, map:values()), isSome)

	local directiveNodes = getDirectiveNodes(data, data, pathToDirectivesInExtensions)

	if not Boolean.toJSBoolean(#filtered) and not Boolean.toJSBoolean(#directiveNodes) then
		return nil
	end
	local state = {
		kind = if filtered ~= nil then Kind.SCHEMA_DEFINITION else Kind.SCHEMA_EXTENSION,
		operationTypes = filtered,
		directives = directiveNodes,
	}

	local toJSBoolean = Boolean.toJSBoolean
	local description = if typeof(data.astNode) == "table" then data.astNode.description else nil
	if toJSBoolean(if description ~= nil then description else data.description ~= nil) then
		state.description = {
			kind = Kind.STRING,
			value = data.description,
			block = true,
		}
	else
		state.description = nil
	end

	return state
end
PrintSchemaWithDirectives.astFromSchema = astFromSchema

function astFromDirective(directive, object, pathToDirectivesInExtensions)
	local DIRECTIVE_DEFINITION = Kind.DIRECTIVE_DEFINITION

	local description = if typeof(directive.astNode) == "table" then directive.astNode.description else nil
	local description2
	if description ~= nil then
		description2 = description
	elseif Boolean.toJSBoolean(directive.description) then
		description2 = { kind = Kind.STRING, value = directive.description }
	end

	local name = { kind = Kind.NAME, value = directive.name }

	local mapped = if typeof(directive.args) == "table"
		then Array.map(directive.args, function(arg)
			return astFromArg(arg, object, pathToDirectivesInExtensions)
		end)
		else nil

	local isRepeatable = directive.isRepeatable

	local mapped2 = if typeof(directive.locations) == "table"
		then Array.map(directive.locations, function(location)
			return { kind = Kind.NAME, value = location }
		end)
		else nil

	local mapped3 = Boolean.toJSBoolean(mapped2) and mapped2 or {}

	return {
		kind = DIRECTIVE_DEFINITION,
		description = description2,
		name = name,
		arguments = mapped,
		repeatable = isRepeatable,
		locations = mapped3,
	}
end

PrintSchemaWithDirectives.astFromDirective = astFromDirective

function getDirectiveNodes(p, object, pathToDirectivesInExtensions)
	local directivesInExtensions = getDirectivesInExtensions(p, pathToDirectivesInExtensions)

	local list = {}

	if p.astNode ~= nil then
		table.insert(list, p.astNode)
	end

	if Array.indexOf(Object.keys(p), "extensionASTNodes") ~= -1 and p.extensionASTNodes ~= nil then
		list = Array.concat(list, p.extensionASTNodes)
	end

	local directiveNodes

	if directivesInExtensions ~= nil then
		directiveNodes = makeDirectiveNodes(object, directivesInExtensions)
	else
		directiveNodes = {}
		for _, item in list do
			if Boolean.toJSBoolean(item.directives) then
				directiveNodes = Array.concat(directiveNodes, item.directives)
			end
		end
	end

	return directiveNodes
end
PrintSchemaWithDirectives.getDirectiveNodes = getDirectiveNodes
local function getDeprecatableDirectiveNodes(data, object, p)
	local filtered = {}
	local v
	local directivesInExtensions = getDirectivesInExtensions(data, p)

	local v2
	if directivesInExtensions ~= nil then
		v2 = makeDirectiveNodes(object, directivesInExtensions)
	elseif typeof(data.astNode) == "table" then
		v2 = data.astNode.directives
	end

	if v2 ~= nil then
		filtered = Array.filter(v2, function(p)
			return p.name.value ~= "deprecated"
		end)

		if data.deprecationReason ~= nil then
			if typeof(Array.filter(v2, function(p)
				return p.name.value == "deprecated"
			end)) == "table" then
				local filtered2 = Array.filter(v2, function(p)
					return p.name.value == "deprecated"
				end)

				v = filtered2[1]
			else
				v = nil
			end
		end
	end

	if data.deprecationReason ~= nil and v == nil then
		v = makeDeprecatedDirective(data.deprecationReason)
	end

	if v == nil then
		return filtered
	end
	return (Array.concat({ v }, filtered))
end
PrintSchemaWithDirectives.getDeprecatableDirectiveNodes = getDeprecatableDirectiveNodes

function astFromArg(arg, object, p)
	local INPUT_VALUE_DEFINITION = Kind.INPUT_VALUE_DEFINITION
	local description = if typeof(arg.astNode) == "table" then arg.astNode.description else nil
	local description2
	if description ~= nil then
		description2 = description
	elseif Boolean.toJSBoolean(arg.description) then
		description2 = { kind = Kind.STRING, value = arg.description, block = true }
	end

	return {
		kind = INPUT_VALUE_DEFINITION,
		description = description2,
		name = { kind = Kind.NAME, value = arg.name },
		type = astFromType(arg.type),

		defaultValue = if arg.defaultValue ~= nil then astFromValue(arg.defaultValue, arg.type) else nil,

		directives = getDeprecatableDirectiveNodes(arg, object, p),
	}
end
PrintSchemaWithDirectives.astFromArg = astFromArg

function astFromObjectType(object, object2, pathToDirectivesInExtensions)
	local OBJECT_TYPE_DEFINITION = Kind.OBJECT_TYPE_DEFINITION
	local description = if typeof(object.astNode) == "table" then object.astNode.description else nil
	local description2
	if description ~= nil then
		description2 = description
	elseif Boolean.toJSBoolean(object.description) then
		description2 = { kind = Kind.STRING, value = object.description, block = true }
	end

	return {
		kind = OBJECT_TYPE_DEFINITION,
		description = description2,
		name = { kind = Kind.NAME, value = object.name },

		fields = Array.map(object:getFields():values(), function(data)
			return astFromField(data, object2, pathToDirectivesInExtensions)
		end),
		interfaces = Array.map(Object.values(object:getInterfaces()), function(p)
			return (astFromType(p))
		end),
		directives = getDirectiveNodes(object, object2, pathToDirectivesInExtensions),
	}
end
PrintSchemaWithDirectives.astFromObjectType = astFromObjectType

function astFromInterfaceType(object, object2, pathToDirectivesInExtensions)
	local INTERFACE_TYPE_DEFINITION = Kind.INTERFACE_TYPE_DEFINITION
	local description = if typeof(object.astNode) == "table" then object.astNode.description else nil
	local description2
	if description ~= nil then
		description2 = description
	elseif Boolean.toJSBoolean(object.description) then
		description2 = { kind = Kind.STRING, value = object.description, block = true }
	end

	local state = {
		kind = INTERFACE_TYPE_DEFINITION,
		description = description2,
		name = { kind = Kind.NAME, value = object.name },

		fields = Array.map(object:getFields():values(), function(data)
			return astFromField(data, object2, pathToDirectivesInExtensions)
		end),
		directives = getDirectiveNodes(object, object2, pathToDirectivesInExtensions),
	}

	if object.getInterfaces ~= nil then
		state.interfaces = Array.map(
			Object.values(object:getInterfaces()),
			function(p)
				return (astFromType(p))
			end
		)
	end
	return state
end
PrintSchemaWithDirectives.astFromInterfaceType = astFromInterfaceType

function astFromUnionType(object, object2, pathToDirectivesInExtensions)
	local UNION_TYPE_DEFINITION = Kind.UNION_TYPE_DEFINITION
	local description = if typeof(object.astNode) == "table" then object.astNode.description else nil
	local description2
	if description ~= nil then
		description2 = description
	elseif Boolean.toJSBoolean(object.description) then
		description2 = { kind = Kind.STRING, value = object.description, block = true }
	end

	return {
		kind = UNION_TYPE_DEFINITION,
		description = description2,
		name = { kind = Kind.NAME, value = object.name },

		directives = getDirectiveNodes(object, object2, pathToDirectivesInExtensions),
		types = Array.map(object:getTypes(), function(kind)
			return (astFromType(kind))
		end),
	}
end
PrintSchemaWithDirectives.astFromUnionType = astFromUnionType

function astFromInputObjectType(object, object2, pathToDirectivesInExtensions)
	local INPUT_OBJECT_TYPE_DEFINITION = Kind.INPUT_OBJECT_TYPE_DEFINITION
	local description = if typeof(object.astNode) == "table" then object.astNode.description else nil
	local description2
	if description ~= nil then
		description2 = description
	elseif Boolean.toJSBoolean(object.description) then
		description2 = { kind = Kind.STRING, value = object.description, block = true }
	end

	return {
		kind = INPUT_OBJECT_TYPE_DEFINITION,
		description = description2,
		name = { kind = Kind.NAME, value = object.name },

		fields = Array.map(object:getFields():values(), function(data)
			return astFromInputField(data, object2, pathToDirectivesInExtensions)
		end),

		directives = getDirectiveNodes(object, object2, pathToDirectivesInExtensions),
	}
end
PrintSchemaWithDirectives.astFromInputObjectType = astFromInputObjectType

function astFromEnumType(object, object2, pathToDirectivesInExtensions)
	local ENUM_TYPE_DEFINITION = Kind.ENUM_TYPE_DEFINITION
	local description = if typeof(object.astNode) == "table" then object.astNode.description else nil
	local description2
	if description ~= nil then
		description2 = description
	elseif Boolean.toJSBoolean(object.description) then
		description2 = { kind = Kind.STRING, value = object.description, block = true }
	end

	return {
		kind = ENUM_TYPE_DEFINITION,
		description = description2,
		name = { kind = Kind.NAME, value = object.name },
		values = Array.map(Object.values(object:getValues()), function(data)
			return astFromEnumValue(data, object2, pathToDirectivesInExtensions)
		end),

		directives = getDirectiveNodes(object, object2, pathToDirectivesInExtensions),
	}
end
PrintSchemaWithDirectives.astFromEnumType = astFromEnumType

function astFromScalarType(data, object, pathToDirectivesInExtensions)
	local directivesInExtensions = getDirectivesInExtensions(data, pathToDirectivesInExtensions)
	local directives
	if Boolean.toJSBoolean(directivesInExtensions) then
		directives = makeDirectiveNodes(object, directivesInExtensions)
	else
		directives = (if typeof(data.astNode) == "table" then data.astNode.directives else nil) or {}
	end

	local specifiedByUrl = Boolean.toJSBoolean(data.specifiedByUrl) and data.specifiedByUrl or data.specifiedByURL

	if Boolean.toJSBoolean(if Boolean.toJSBoolean(specifiedByUrl) then not Boolean.toJSBoolean(Array.some(directives, function(directive)
		return directive.name.value == "specifiedBy"
	end)) else specifiedByUrl) then
		local items = { url = specifiedByUrl }
		table.insert(directives, makeDirectiveNode("specifiedBy", items))
	end
	local SCALAR_TYPE_DEFINITION = Kind.SCALAR_TYPE_DEFINITION
	local description = if typeof(data.astNode) == "table" then data.astNode.description else nil
	local description2
	if description ~= nil then
		description2 = description
	elseif Boolean.toJSBoolean(data.description) then
		description2 = { kind = Kind.STRING, value = data.description, block = true }
	end

	return {
		kind = SCALAR_TYPE_DEFINITION,
		description = description2,
		name = { kind = Kind.NAME, value = data.name },

		directives = directives,
	}
end
PrintSchemaWithDirectives.astFromScalarType = astFromScalarType

function astFromField(data, object, pathToDirectivesInExtensions)
	local FIELD_DEFINITION = Kind.FIELD_DEFINITION
	local description = if typeof(data.astNode) == "table" then data.astNode.description else nil
	local description2
	if description ~= nil then
		description2 = description
	elseif Boolean.toJSBoolean(data.description) then
		description2 = { kind = Kind.STRING, value = data.description, block = true }
	end

	return {
		kind = FIELD_DEFINITION,
		description = description2,
		name = { kind = Kind.NAME, value = data.name },
		arguments = Array.map(data.args, function(arg)
			return astFromArg(arg, object, pathToDirectivesInExtensions)
		end),
		type = astFromType(data.type),

		directives = getDeprecatableDirectiveNodes(data, object, pathToDirectivesInExtensions),
	}
end
PrintSchemaWithDirectives.astFromField = astFromField

function astFromInputField(data, object, pathToDirectivesInExtensions)
	local INPUT_VALUE_DEFINITION = Kind.INPUT_VALUE_DEFINITION
	local description = if typeof(data.astNode) == "table" then data.astNode.description else nil
	local description2
	if description ~= nil then
		description2 = description
	elseif Boolean.toJSBoolean(data.description) then
		description2 = { kind = Kind.STRING, value = data.description, block = true }
	end

	local name = { kind = Kind.NAME, value = data.name }
	local kind = astFromType(data.type)
	local deprecatableDirectiveNodes = getDeprecatableDirectiveNodes(data, object, pathToDirectivesInExtensions)

	local astFromValue2 = astFromValue(data.defaultValue, data.type)
	local defaultValue = if astFromValue2 ~= nil and astFromValue2 ~= NULL then astFromValue2 else nil

	return {
		kind = INPUT_VALUE_DEFINITION,
		description = description2,
		name = name,
		type = kind,
		directives = deprecatableDirectiveNodes,
		defaultValue = defaultValue,
	}
end
PrintSchemaWithDirectives.astFromInputField = astFromInputField

function astFromEnumValue(data, object, pathToDirectivesInExtensions)
	local ENUM_VALUE_DEFINITION = Kind.ENUM_VALUE_DEFINITION
	local description = if typeof(data.astNode) == "table" then data.astNode.description else nil
	local description2
	if description ~= nil then
		description2 = description
	elseif Boolean.toJSBoolean(data.description) then
		description2 = { kind = Kind.STRING, value = data.description, block = true }
	end

	return {
		kind = ENUM_VALUE_DEFINITION,
		description = description2,
		name = { kind = Kind.NAME, value = data.name },

		directives = getDeprecatableDirectiveNodes(data, object, pathToDirectivesInExtensions),
	}
end
PrintSchemaWithDirectives.astFromEnumValue = astFromEnumValue

function makeDeprecatedDirective(reason: string)
	return makeDirectiveNode("deprecated", { reason = reason }, GraphQLDeprecatedDirective)
end
PrintSchemaWithDirectives.makeDeprecatedDirective = makeDeprecatedDirective

function makeDirectiveNode(value: string, items, p)
	local arguments = {}
	if p ~= nil then
		for _, arg in p.args do
			local name = arg.name
			local item = items[tostring(name)]
			if item ~= nil then
				local value2 = astFromValue(item, arg.type)
				if Boolean.toJSBoolean(value2) then
					table.insert(arguments, {
						kind = Kind.ARGUMENT,
						name = { kind = Kind.NAME, value = name },
						value = value2,
					})
				end
			end
		end
	else
		for value2 in items do
			local item = items[tostring(value2)]
			local value3 = astFromValueUntyped(item)
			if Boolean.toJSBoolean(value3) then
				table.insert(arguments, {
					kind = Kind.ARGUMENT,
					name = { kind = Kind.NAME, value = value2 },
					value = value3,
				})
			end
		end
	end

	return {
		kind = Kind.DIRECTIVE,
		name = { kind = Kind.NAME, value = value },
		arguments = arguments,
	}
end
PrintSchemaWithDirectives.makeDirectiveNode = makeDirectiveNode

function makeDirectiveNodes(object, directivesInExtensions)
	local directiveNodes = {}
	for k in directivesInExtensions do
		local directivesInExtension = directivesInExtensions[tostring(k)]

		local directive = if typeof(object) == "table" then object:getDirective(k) else nil

		if Array.isArray(directivesInExtension) and #directivesInExtension ~= 0 then
			for _, items in directivesInExtension do
				table.insert(directiveNodes, makeDirectiveNode(k, items, directive))
			end
		else
			table.insert(directiveNodes, makeDirectiveNode(k, directivesInExtension, directive))
		end
	end
	return directiveNodes
end
PrintSchemaWithDirectives.makeDirectiveNodes = makeDirectiveNodes
return PrintSchemaWithDirectives