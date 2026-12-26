local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Error = LuauPolyfill.Error
local Object = LuauPolyfill.Object
local RenameType = {}
local GraphQL = require(Package.GraphQL)
local GraphQLEnumType = GraphQL.GraphQLEnumType
local GraphQLInputObjectType = GraphQL.GraphQLInputObjectType
local GraphQLInterfaceType = GraphQL.GraphQLInterfaceType
local GraphQLObjectType = GraphQL.GraphQLObjectType

local GraphQLScalarType = GraphQL.GraphQLScalarType
local GraphQLUnionType = GraphQL.GraphQLUnionType
local isEnumType = GraphQL.isEnumType
local isInterfaceType = GraphQL.isInterfaceType
local isInputObjectType = GraphQL.isInputObjectType
local isObjectType = GraphQL.isObjectType
local isScalarType = GraphQL.isScalarType
local isUnionType = GraphQL.isUnionType

function RenameType.renameType(object, name: string)
	if Boolean.toJSBoolean(isObjectType(object)) then
		return GraphQLObjectType.new(Object.assign({}, object:toConfig(), {
			name = name,
			astNode = if object.astNode == nil
				then object.astNode
				else Object.assign(
					{},
					object.astNode,
					{ name = Object.assign({}, object.astNode.name, { value = name }) }
				),
			extensionASTNodes = if object.extensionASTNodes == nil
				then object.extensionASTNodes
				else Array.map(object.extensionASTNodes, function(extensionASTNode)
					return Object.assign({}, extensionASTNode, {
						name = Object.assign({}, extensionASTNode.name, { value = name }),
					})
				end),
		}))
	end
	if Boolean.toJSBoolean(isInterfaceType(object)) then
		return GraphQLInterfaceType.new(Object.assign({}, object:toConfig(), {
			name = name,
			astNode = if object.astNode == nil
				then object.astNode
				else Object.assign(
					{},
					object.astNode,
					{ name = Object.assign({}, object.astNode.name, { value = name }) }
				),
			extensionASTNodes = if object.extensionASTNodes == nil
				then object.extensionASTNodes
				else Array.map(object.extensionASTNodes, function(extensionASTNode)
					return Object.assign({}, extensionASTNode, {
						name = Object.assign({}, extensionASTNode.name, { value = name }),
					})
				end),
		}))
	end
	if Boolean.toJSBoolean(isUnionType(object)) then
		return GraphQLUnionType.new(Object.assign({}, object:toConfig(), {
			name = name,
			astNode = if object.astNode == nil
				then object.astNode
				else Object.assign(
					{},
					object.astNode,
					{ name = Object.assign({}, object.astNode.name, { value = name }) }
				),
			extensionASTNodes = if object.extensionASTNodes == nil
				then object.extensionASTNodes
				else Array.map(object.extensionASTNodes, function(extensionASTNode)
					return Object.assign({}, extensionASTNode, {
						name = Object.assign({}, extensionASTNode.name, { value = name }),
					})
				end),
		}))
	end
	if Boolean.toJSBoolean(isInputObjectType(object)) then
		return GraphQLInputObjectType.new(Object.assign({}, object:toConfig(), {
			name = name,
			astNode = if object.astNode == nil
				then object.astNode
				else Object.assign(
					{},
					object.astNode,
					{ name = Object.assign({}, object.astNode.name, { value = name }) }
				),
			extensionASTNodes = if object.extensionASTNodes == nil
				then object.extensionASTNodes
				else Array.map(object.extensionASTNodes, function(extensionASTNode)
					return Object.assign({}, extensionASTNode, {
						name = Object.assign({}, extensionASTNode.name, { value = name }),
					})
				end),
		}))
	end
	if Boolean.toJSBoolean(isEnumType(object)) then
		return GraphQLEnumType.new(Object.assign({}, object:toConfig(), {
			name = name,
			astNode = if object.astNode == nil
				then object.astNode
				else Object.assign(
					{},
					object.astNode,
					{ name = Object.assign({}, object.astNode.name, { value = name }) }
				),
			extensionASTNodes = if object.extensionASTNodes == nil
				then object.extensionASTNodes
				else Array.map(object.extensionASTNodes, function(extensionASTNode)
					return Object.assign({}, extensionASTNode, {
						name = Object.assign({}, extensionASTNode.name, { value = name }),
					})
				end),
		}))
	end
	if Boolean.toJSBoolean(isScalarType(object)) then
		return GraphQLScalarType.new(Object.assign({}, object:toConfig(), {
			name = name,
			astNode = if object.astNode == nil
				then object.astNode
				else Object.assign(
					{},
					object.astNode,
					{ name = Object.assign({}, object.astNode.name, { value = name }) }
				),
			extensionASTNodes = if object.extensionASTNodes == nil
				then object.extensionASTNodes
				else Array.map(object.extensionASTNodes, function(extensionASTNode)
					return Object.assign({}, extensionASTNode, {
						name = Object.assign({}, extensionASTNode.name, { value = name }),
					})
				end),
		}))
	end
	error(Error.new(("Unknown type %s."):format(tostring(object))))
end

return RenameType