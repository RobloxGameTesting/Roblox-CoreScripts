-- 23 of 24 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local parent = Package.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Error = LuauPolyfill.Error

local isNotNillish = require(Package.luaUtils.isNillish).isNotNillish

local inspect = require(script.Parent.Parent.jsutils.inspect).inspect
local ErrorGraphQLError = require(script.Parent.Parent.error.GraphQLError)
local GraphQLError = ErrorGraphQLError.GraphQLError

local locatedError = require(script.Parent.Parent.error).locatedError

local ast = require(Package.language.ast)

local isValidNameError = require(Package.utilities.assertValidName).isValidNameError
local typeComparators = require(script.Parent.Parent.utilities.typeComparators)
local isEqualType = typeComparators.isEqualType
local isTypeSubTypeOf = typeComparators.isTypeSubTypeOf
local schema2 = require(script.Parent.schema)
local assertSchema = schema2.assertSchema

local definition = require(script.Parent.definition)

local isIntrospectionType = require(script.Parent.introspection).isIntrospectionType
local directives = require(script.Parent.directives)
local isDirective = directives.isDirective
local GraphQLDeprecatedDirective = directives.GraphQLDeprecatedDirective
local isObjectType = definition.isObjectType
local isInterfaceType = definition.isInterfaceType
local isUnionType = definition.isUnionType
local isEnumType = definition.isEnumType
local isInputObjectType = definition.isInputObjectType
local isNamedType = definition.isNamedType
local isNonNullType = definition.isNonNullType
local isInputType = definition.isInputType
local isOutputType = definition.isOutputType
local isRequiredArgument = definition.isRequiredArgument
local isRequiredInputField = definition.isRequiredInputField

local SchemaValidationContext
local validateRootTypes, validateDirectives, getOperationTypeNode
local getAllSubNodes
local getAllNodes, getAllImplementsInterfaceNodes, getDeprecatedDirectiveNode
local getUnionMemberTypeNodes, validateEnumValues, validateName, validateFields
local validateTypeImplementsAncestors, validateTypes, validateTypeImplementsInterface
local validateInterfaces

local function validateSchema(schema)
	assertSchema(schema)

	if schema.__validationErrors ~= nil then
		return schema.__validationErrors
	end

	local context = SchemaValidationContext.new(schema)
	validateRootTypes(context)
	validateDirectives(context)
	validateTypes(context)

	local errors = context:getErrors()

	schema.__validationErrors = errors

	return errors
end

local function assertValidSchema(schema)
	local errors = validateSchema(schema)

	if #errors ~= 0 then
		error(Error.new(Array.join(
			Array.map(errors, function(err)
				return err.message
			end),
			"\n\n"
		)))
	end
end

SchemaValidationContext = {}
SchemaValidationContext.__index = SchemaValidationContext

function SchemaValidationContext.new(schema)
	local self = (setmetatable({}, SchemaValidationContext))

	self._errors = {}
	self.schema = schema

	return self
end

function SchemaValidationContext:reportError(message: string, nodes)
	local _nodes = if Array.isArray(nodes) then Array.filter(nodes, Boolean.toJSBoolean) else nodes

	self:addError(GraphQLError.new(message, _nodes))
end

function SchemaValidationContext:addError(graphQLError)
	table.insert(self._errors, graphQLError)
end

function SchemaValidationContext:getErrors()
	return self._errors
end

function validateRootTypes(context)
	local schema = context.schema
	local queryType = schema:getQueryType()

	if not isNotNillish(queryType) then
		context:reportError("Query root type must be provided.", schema.astNode)
	elseif not isObjectType(queryType) then
		local ref = getOperationTypeNode(schema, "query")
		context:reportError(
			("Query root type must be Object type, it cannot be %s."):format(inspect(queryType)),
			ref or queryType.astNode
		)
	end

	local mutationType = schema:getMutationType()

	if isNotNillish(mutationType) and not isObjectType(mutationType) then
		local ref = getOperationTypeNode(schema, "mutation")
		context:reportError(
			"Mutation root type must be Object type if provided, it cannot be " .. ("%s."):format(inspect(mutationType)),
			ref or mutationType.astNode
		)
	end

	local subscriptionType = schema:getSubscriptionType()

	if isNotNillish(subscriptionType) and not isObjectType(subscriptionType) then
		local ref = getOperationTypeNode(schema, "subscription")
		context:reportError(
			"Subscription root type must be Object type if provided, it cannot be "
				.. ("%s."):format(inspect(subscriptionType)),
			ref or subscriptionType.astNode
		)
	end
end
function getOperationTypeNode(schema, operation)
	local operationNodes = getAllSubNodes(schema, function(p)
		return p.operationTypes
	end)

	for _, node in ipairs(operationNodes) do
		if node.operation == operation then
			return node.type
		end
	end

	return nil
end

function validateDirectives(context)
	for _, directive in ipairs(context.schema:getDirectives()) do
		if isDirective(directive) then
			validateName(context, directive)

			for _, arg in ipairs(directive.args) do
				validateName(context, arg)

				if not isInputType(arg.type) then
					context:reportError(
						("The type of @%s(%s:) must be Input Type "):format(directive.name, arg.name)
							.. ("but got: %s."):format(inspect(arg.type)),
						arg.astNode
					)
				end

				if isRequiredArgument(arg) and isNotNillish(arg.deprecationReason) then
					context:reportError(
						("Required argument @%s(%s:) cannot be deprecated."):format(
							directive.name,
							arg.name
						),
						{
							getDeprecatedDirectiveNode(arg.astNode),
							if arg.astNode ~= nil then arg.astNode.type else nil,
						}
					)
				end
			end
		else
			context:reportError(
				("Expected directive but got: %s."):format(inspect(directive)),
				if directive then directive.astNode else nil
			)
		end
	end
end
function validateName(context, node)
	local nodeName
	local nodeAstNode
	if typeof(node) == "table" then
		nodeName = node.name
		nodeAstNode = node.astNode
	else
		nodeName = tostring(node)
	end
	local error_ = isValidNameError(nodeName)

	if error_ then
		context:addError(locatedError(error_, nodeAstNode))
	end
end

function validateTypes(context)
	local validateInputObjectCircularRefs = createInputObjectCircularRefsValidator(context)
	local typeMap = context.schema:getTypeMap()

	for _, type_ in ipairs(typeMap:values()) do
		local typeAstNode
		if typeof(type_) == "table" then
			typeAstNode = type_.astNode
		end
		if not isNamedType(type_) then
			context:reportError(
				("Expected GraphQL named type but got: %s."):format(inspect(type_)),
				typeAstNode
			)
		else
			if not isIntrospectionType(type_) then
				validateName(context, type_)
			end

			if isObjectType(type_) then
				validateFields(context, type_)

				validateInterfaces(context, type_)
			elseif isInterfaceType(type_) then
				validateFields(context, type_)

				validateInterfaces(context, type_)
			elseif isUnionType(type_) then
				validateUnionMembers(context, type_)
			elseif isEnumType(type_) then
				validateEnumValues(context, type_)
			elseif isInputObjectType(type_) then
				validateInputFields(context, type_)

				validateInputObjectCircularRefs(type_)
			end
		end
	end
end

function validateFields(context, type_)
	local fields = type_:getFields():values()

	if #fields == 0 then
		context:reportError(
			("Type %s must define one or more fields."):format(type_.name),
			getAllNodes(type_)
		)
	end

	for _, field in ipairs(fields) do
		validateName(context, field)

		if not isOutputType(field.type) then
			context:reportError(
				("The type of %s.%s must be Output Type "):format(type_.name, field.name)
					.. ("but got: %s."):format(inspect(field.type)),
				if field.astNode ~= nil then field.astNode.type else nil
			)
		end

		for _, arg in ipairs(field.args) do
			local argName = arg.name

			validateName(context, arg)

			if not isInputType(arg.type) then
				context:reportError(
					("The type of %s.%s(%s:) must be Input "):format(
						type_.name,
						field.name,
						argName
					) .. ("Type but got: %s."):format(inspect(arg.type)),
					if arg.astNode ~= nil then arg.astNode.type else nil
				)
			end
			if isRequiredArgument(arg) and isNotNillish(arg.deprecationReason) then
				context:reportError(
					("Required argument %s.%s(%s:) cannot be deprecated."):format(
						type_.name,
						field.name,
						argName
					),
					{
						getDeprecatedDirectiveNode(arg.astNode),

						if arg.astNode ~= nil then arg.astNode.type else nil,
					}
				)
			end
		end
	end
end
function validateInterfaces(context, type_)
	local ifaceTypeNames = {}

	for _, iface in ipairs(type_:getInterfaces()) do
		if not isInterfaceType(iface) then
			context:reportError(
				("Type %s must only implement Interface types, "):format(inspect(type_))
					.. ("it cannot implement %s."):format(inspect(iface)),
				getAllImplementsInterfaceNodes(type_, iface)
			)
		elseif type_ == iface then
			context:reportError(
				("Type %s cannot implement itself because it would create a circular reference."):format(
					type_.name
				),
				getAllImplementsInterfaceNodes(type_, iface)
			)
		else
			local ifaceName
			if typeof(nil) == "table" then
				ifaceName = tostring(iface.name)
			else
				ifaceName = tostring(iface)
			end

			if ifaceTypeNames[ifaceName] then
				context:reportError(
					("Type %s can only implement %s once."):format(type_.name, iface.name),
					getAllImplementsInterfaceNodes(type_, iface)
				)
			else
				ifaceTypeNames[ifaceName] = true

				validateTypeImplementsAncestors(context, type_, iface)
				validateTypeImplementsInterface(context, type_, iface)
			end
		end
	end
end
function validateTypeImplementsInterface(context, type_, iface)
	local typeFieldMap = type_:getFields()

	for _, ifaceField in ipairs(iface:getFields():values()) do
		local fieldName = ifaceField.name

		local typeField = typeFieldMap:get(fieldName)

		if not typeField then
			context:reportError(
				("Interface field %s.%s expected but %s does not provide it."):format(
					iface.name,
					fieldName,
					type_.name
				),
				Array.concat({ ifaceField.astNode }, getAllNodes(type_))
			)
		else
			if not isTypeSubTypeOf(context.schema, typeField.type, ifaceField.type) then
				context:reportError(
					("Interface field %s.%s expects type "):format(iface.name, fieldName)
						.. ("%s but %s.%s "):format(inspect(ifaceField.type), type_.name, fieldName)
						.. ("is type %s."):format(inspect(typeField.type)),
					{
						if ifaceField.astNode ~= nil then ifaceField.astNode.type else nil,
						if typeField.astNode ~= nil then typeField.astNode.type else nil,
					}
				)
			end

			for _, ifaceArg in ipairs(ifaceField.args) do
				local argName = ifaceArg.name
				local typeArg = Array.find(typeField.args, function(arg)
					return arg.name == argName
				end)

				if not typeArg then
					context:reportError(
						("Interface field argument %s.%s(%s:) expected but %s.%s does not provide it."):format(
							iface.name,
							fieldName,
							argName,
							type_.name,
							fieldName
						),
						{
							ifaceArg.astNode,
							typeField.astNode,
						}
					)
				elseif not isEqualType(ifaceArg.type, typeArg.type) then
					context:reportError(
						("Interface field argument %s.%s(%s:) "):format(iface.name, fieldName, argName)
							.. ("expects type %s but "):format(inspect(ifaceArg.type))
							.. ("%s.%s(%s:) is type "):format(type_.name, fieldName, argName)
							.. ("%s."):format(inspect(typeArg.type)),
						{
							if ifaceArg.astNode ~= nil then ifaceArg.astNode.type else nil,
							if typeArg.astNode ~= nil then typeArg.astNode.type else nil,
						}
					)
				end
			end

			for _, typeArg in ipairs(typeField.args) do
				local argName = typeArg.name
				local ifaceArg = Array.find(ifaceField.args, function(arg)
					return arg.name == argName
				end)

				if not ifaceArg and isRequiredArgument(typeArg) then
					context:reportError(
						("Object field %s.%s includes required argument %s that is missing from the Interface field %s.%s."):format(
							type_.name,
							fieldName,
							argName,
							iface.name,
							fieldName
						),
						{
							typeArg.astNode,
							ifaceField.astNode,
						}
					)
				end
			end
		end
	end
end

function validateTypeImplementsAncestors(context, type_, iface)
	local ifaceInterfaces = type_:getInterfaces()

	for _, transitive in ipairs(iface:getInterfaces()) do
		if Array.indexOf(ifaceInterfaces, transitive) == -1 then
			context:reportError(
				if transitive == type_ then ("Type %s cannot implement %s because it would create a circular reference."):format(
					type_.name,
					iface.name
				) else ("Type %s must implement %s because it is implemented by %s."):format(
					type_.name,
					transitive.name,
					iface.name
				),
				Array.concat(
					getAllImplementsInterfaceNodes(iface, transitive),
					getAllImplementsInterfaceNodes(type_, iface)
				)
			)
		end
	end
end

function validateUnionMembers(context, union)
	local memberTypes = union:getTypes()

	if #memberTypes == 0 then
		context:reportError(
			("Union type %s must define one or more member types."):format(union.name),
			getAllNodes(union)
		)
	end

	local includedTypeNames = {}

	for _, memberType in ipairs(memberTypes) do
		if includedTypeNames[tostring(memberType.name)] then
			context:reportError(
				("Union type %s can only include type %s once."):format(union.name, memberType.name),
				getUnionMemberTypeNodes(union, memberType.name)
			)
		else
			includedTypeNames[tostring(memberType.name)] = true

			if not isObjectType(memberType) then
				context:reportError(
					("Union type %s can only include Object types, "):format(union.name)
						.. ("it cannot include %s."):format(inspect(memberType)),
					getUnionMemberTypeNodes(union, tostring(memberType))
				)
			end
		end
	end
end
function validateEnumValues(context, enumType)
	local enumValues = enumType:getValues()

	if #enumValues == 0 then
		context:reportError(
			("Enum type %s must define one or more values."):format(enumType.name),
			getAllNodes(enumType)
		)
	end

	for _, enumValue in ipairs(enumValues) do
		local valueName = enumValue.name

		validateName(context, enumValue)

		if valueName == "true" or valueName == "false" or valueName == "null" then
			context:reportError(
				("Enum type %s cannot include value: %s."):format(enumType.name, valueName),
				enumValue.astNode
			)
		end
	end
end

function validateInputFields(context, inputObj)
	local fields = inputObj:getFields():values()

	if #fields == 0 then
		context:reportError(
			("Input Object type %s must define one or more fields."):format(inputObj.name),
			getAllNodes(inputObj)
		)
	end

	for _, field in ipairs(fields) do
		validateName(context, field)

		if not isInputType(field.type) then
			context:reportError(
				("The type of %s.%s must be Input Type "):format(inputObj.name, field.name)
					.. ("but got: %s."):format(inspect(field.type)),
				if field.astNode ~= nil then field.astNode.type else nil
			)
		end
		if isRequiredInputField(field) and isNotNillish(field.deprecationReason) then
			context:reportError(
				("Required input field %s.%s cannot be deprecated."):format(
					inputObj.name,
					field.name
				),
				{
					getDeprecatedDirectiveNode(field.astNode),
					if field.astNode ~= nil then field.astNode.type else nil,
				}
			)
		end
	end
end

function createInputObjectCircularRefsValidator(context)
	local visitedTypes = {}

	local fieldPath = {}

	local fieldPathIndexByTypeName = {}

	local function detectCycleRecursive(inputObj)
		if visitedTypes[tostring(inputObj.name)] then
			return
		end

		visitedTypes[tostring(inputObj.name)] = true

		fieldPathIndexByTypeName[tostring(inputObj.name)] = #fieldPath + 1

		local fields = inputObj:getFields():values()

		for _, field in ipairs(fields) do
			if isNonNullType(field.type) and isInputObjectType(field.type.ofType) then
				local fieldType = field.type.ofType

				local cycleIndex = fieldPathIndexByTypeName[tostring(fieldType.name)]

				table.insert(fieldPath, field)

				if cycleIndex == nil then
					detectCycleRecursive(fieldType)
				else
					local cyclePath = Array.slice(fieldPath, cycleIndex)
					local pathStr = Array.join(
						Array.map(cyclePath, function(p)
							return p.name
						end),
						"."
					)

					context:reportError(
						('Cannot reference Input Object "%s" within itself through a series of non-null fields: "%s".'):format(
							fieldType.name,
							pathStr
						),
						Array.map(cyclePath, function(p)
							return p.astNode
						end)
					)
				end

				table.remove(fieldPath)
			end
		end

		fieldPathIndexByTypeName[tostring(inputObj.name)] = nil
	end

	return detectCycleRecursive
end

function getAllNodes(object)
	local astNode, extensionASTNodes = object.astNode, object.extensionASTNodes

	if astNode then
		return if extensionASTNodes then Array.concat({ astNode }, extensionASTNodes) else { astNode }
	end
	return extensionASTNodes or {}
end

function getAllSubNodes(object, getter)
	local subNodes = {}

	for _, node in ipairs(getAllNodes(object)) do
		local ref = getter(node)
		subNodes = Array.concat(subNodes, ref or {})
	end

	return subNodes
end

function getAllImplementsInterfaceNodes(type_, iface)
	return Array.filter(
		getAllSubNodes(type_, function(p)
			return p.interfaces
		end),
		function(subNode)
			return subNode.name.value == iface.name
		end
	)
end

function getUnionMemberTypeNodes(union, typeName: string)
	return Array.filter(
		getAllSubNodes(union, function(node)
			return node.types
		end),
		function(subNode)
			return subNode.name.value == typeName
		end
	)
end

function getDeprecatedDirectiveNode(definitionNode)
	if definitionNode ~= nil and definitionNode.directives ~= nil then
		return Array.find(definitionNode.directives, function(directive)
			return directive.name.value == GraphQLDeprecatedDirective.name
		end)
	end
end

return {
	validateSchema = validateSchema,
	assertValidSchema = assertValidSchema,
}