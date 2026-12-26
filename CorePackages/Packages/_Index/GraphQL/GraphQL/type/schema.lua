-- 7 of 8 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local luaUtils = Package.luaUtils

local parent = Package.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Error = LuauPolyfill.Error
local Map = LuauPolyfill.Map
local Set = LuauPolyfill.Set

local luaUtilsIsNillish = require(luaUtils.isNillish)
local isNillish = luaUtilsIsNillish.isNillish
local isNotNillish = luaUtilsIsNillish.isNotNillish
local null = require(luaUtils.null)

local jsutils = Package.jsutils
local inspect = require(jsutils.inspect).inspect
local toObjMap = require(jsutils.toObjMap).toObjMap
local devAssert = require(jsutils.devAssert).devAssert
local instanceOf = require(jsutils.instanceOf)
local isObjectLike = require(jsutils.isObjectLike).isObjectLike

local introspection = require(script.Parent.introspection)
local __Schema = introspection.__Schema

local ast = require(Package.language.ast)

local GraphQLError = require(Package.error.GraphQLError)

local directives = require(script.Parent.directives)

local isDirective = directives.isDirective
local specifiedDirectives = directives.specifiedDirectives

local ObjMap = require(jsutils.ObjMap)

local definition = require(script.Parent.definition)

local isObjectType = definition.isObjectType
local isInterfaceType = definition.isInterfaceType
local isUnionType = definition.isUnionType
local isInputObjectType = definition.isInputObjectType
local getNamedType = definition.getNamedType

local GraphQLSchema
local collectReferencedTypes

local function isSchema(schema) -- 1 equivalent call inferred from this helper
	return instanceOf(schema, GraphQLSchema)
end

local function assertSchema(schema)
	if not isSchema(schema) then -- inferred equivalent call
		error(Error.new(("Expected %s to be a GraphQL schema."):format(inspect(schema))))
	end
	return schema
end

GraphQLSchema = {}
GraphQLSchema.__index = GraphQLSchema

function GraphQLSchema.new(config)
	local self = (setmetatable({}, GraphQLSchema))

	self.__validationErrors = nil
	if config.assumeValid == true then
		self.__validationErrors = {}
	end

	devAssert(isObjectLike(config), "Must provide configuration object.")
	devAssert(
		not config.types or Array.isArray(config.types),
		('"types" must be Array if provided but got: %s.'):format(inspect(config.types))
	)
	devAssert(
		not config.directives or Array.isArray(config.directives),
		'"directives" must be Array if provided but got: ' .. ("%s."):format(inspect(config.directives))
	)

	self.description = config.description
	self.extensions = if config.extensions then toObjMap(config.extensions) else nil
	self.astNode = config.astNode
	self.extensionASTNodes = config.extensionASTNodes

	self._queryType = config.query
	self._mutationType = config.mutation
	self._subscriptionType = config.subscription

	self._directives = config.directives or specifiedDirectives

	local allReferencedTypes = Set.new()
	for _, type_ in ipairs(config.types or {}) do
		allReferencedTypes:add(type_)
	end
	if config.types ~= nil then
		for _, type_ in ipairs(config.types) do
			allReferencedTypes:delete(type_)
			collectReferencedTypes(type_, allReferencedTypes)
		end
	end

	if isNotNillish(self._queryType) then
		collectReferencedTypes(self._queryType, allReferencedTypes)
	end
	if isNotNillish(self._mutationType) then
		collectReferencedTypes(self._mutationType, allReferencedTypes)
	end
	if isNotNillish(self._subscriptionType) then
		collectReferencedTypes(self._subscriptionType, allReferencedTypes)
	end

	for _, directive in ipairs(self._directives) do
		if isDirective(directive) then
			for _, arg in ipairs(directive.args) do
				collectReferencedTypes(arg.type, allReferencedTypes)
			end
		end
	end
	collectReferencedTypes(__Schema, allReferencedTypes)

	self._typeMap = Map.new()
	self._subTypeMap = Map.new()

	self._implementationsMap = Map.new()

	for _, namedType in allReferencedTypes do
		if isNillish(namedType) then
			continue
		end

		local typeName
		if typeof(namedType) == "table" then
			typeName = namedType.name
		else
			typeName = tostring(namedType)
		end

		devAssert(
			typeName and typeName ~= "",
			"One of the provided types for building the Schema is missing a name."
		)
		if self._typeMap:has(typeName) then
			error(
				Error.new(
					('Schema must contain uniquely named types but contains multiple types named "%s".'):format(typeName)
				)
			)
		end
		self._typeMap:set(typeName, namedType)

		if isInterfaceType(namedType) then
			for _, iface in ipairs(namedType:getInterfaces()) do
				if isInterfaceType(iface) then
					local implementations = self._implementationsMap:get(iface.name)

					if implementations == nil then
						implementations = {
							objects = {},
							interfaces = {},
						}
						self._implementationsMap:set(iface.name, implementations)
					end

					table.insert(implementations.interfaces, namedType)
				end
			end
		elseif isObjectType(namedType) then
			for _, iface in ipairs(namedType:getInterfaces()) do
				if isInterfaceType(iface) then
					local implementations = self._implementationsMap:get(iface.name)

					if implementations == nil then
						implementations = {
							objects = {},
							interfaces = {},
						}
						self._implementationsMap:set(iface.name, implementations)
					end

					table.insert(implementations.objects, namedType)
				end
			end
		end
	end

	return self
end

function GraphQLSchema:getQueryType()
	return self._queryType
end

function GraphQLSchema:getMutationType()
	return self._mutationType
end

function GraphQLSchema:getSubscriptionType()
	return self._subscriptionType
end

function GraphQLSchema:getTypeMap()
	return self._typeMap
end

function GraphQLSchema:getType(key: string)
	return self:getTypeMap()[key]
end

function GraphQLSchema:getPossibleTypes(abstractType)
	if isUnionType(abstractType) then
		return abstractType:getTypes()
	end
	return self:getImplementations(abstractType).objects
end

function GraphQLSchema:getImplementations(interfaceType)
	local implementations = self._implementationsMap:get(interfaceType.name)
	return implementations or { objects = {}, interfaces = {} }
end

function GraphQLSchema:isSubType(abstractType, maybeSubType): boolean
	local map = self._subTypeMap[abstractType.name]
	if map == nil then
		map = {}

		if isUnionType(abstractType) then
			for _, type_ in ipairs(abstractType:getTypes()) do
				map[type_.name] = true
			end
		else
			local implementations = self:getImplementations(abstractType)
			for _, type_ in ipairs(implementations.objects) do
				map[type_.name] = true
			end
			for _, type_ in ipairs(implementations.interfaces) do
				map[type_.name] = true
			end
		end

		self._subTypeMap:set(abstractType.name, map)
	end

	return map[maybeSubType.name] ~= nil
end

function GraphQLSchema:getDirectives()
	return self._directives
end

function GraphQLSchema:getDirective(name)
	return Array.find(self:getDirectives(), function(directive)
		return directive.name == name
	end)
end

function GraphQLSchema:toConfig()
	return {
		description = self.description,
		query = self:getQueryType(),
		mutation = self:getMutationType(),
		subscription = self:getSubscriptionType(),

		types = self:getTypeMap():values(),
		directives = Array.slice(self:getDirectives()),
		extensions = self.extensions,
		astNode = self.astNode,
		extensionASTNodes = self.extensionASTNodes or {},
		assumeValid = self.__validationErrors ~= nil,
	}
end

function GraphQLSchema:__tostring(): string
	return "GraphQLSchema"
end

function collectReferencedTypes(type_, typeSet)
	local namedType = getNamedType(type_)

	if not typeSet:has(namedType) then
		typeSet:add(namedType)
		if isUnionType(namedType) then
			for _, memberType in ipairs(namedType:getTypes()) do
				collectReferencedTypes(memberType, typeSet)
			end
		elseif isObjectType(namedType) or isInterfaceType(namedType) then
			for _, interfaceType in ipairs(namedType:getInterfaces()) do
				collectReferencedTypes(interfaceType, typeSet)
			end

			for _, field in ipairs(namedType:getFields():values()) do
				collectReferencedTypes(field.type, typeSet)
				for _, arg in ipairs(field.args) do
					collectReferencedTypes(arg.type, typeSet)
				end
			end
		elseif isInputObjectType(namedType) then
			for _, field in ipairs(namedType:getFields():values()) do
				collectReferencedTypes(field.type, typeSet)
			end
		end
	end

	return typeSet
end

return {
	isSchema = isSchema,
	assertSchema = assertSchema,
	GraphQLSchema = GraphQLSchema,
}