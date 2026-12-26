-- 2 of 2 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent
local inspect = require(srcWorkspace.jsutils.inspect).inspect
local invariant = require(srcWorkspace.jsutils.invariant).invariant
local languageWorkspace = srcWorkspace.language
local astImport = require(languageWorkspace.ast)

local Kind = require(srcWorkspace.language.kinds).Kind
local definitionImport = require(srcWorkspace.type.definition)
local GraphQLList = definitionImport.GraphQLList
local GraphQLNonNull = definitionImport.GraphQLNonNull

local typeWorkspace = srcWorkspace.type
local schema2 = require(typeWorkspace.schema)

local function typeFromAST(schema, typeNode)
	if typeNode.kind == Kind.LIST_TYPE then
		local innerType = typeFromAST(schema, typeNode.type)
		return innerType and GraphQLList.new(innerType)
	end
	if typeNode.kind == Kind.NON_NULL_TYPE then
		local innerType = typeFromAST(schema, typeNode.type)
		return innerType and GraphQLNonNull.new(innerType)
	end

	if typeNode.kind == Kind.NAMED_TYPE then
		return schema:getType(typeNode.name.value)
	end

	invariant(false, "Unexpected type node: " .. inspect(typeNode))
	return nil
end

return { typeFromAST = typeFromAST }