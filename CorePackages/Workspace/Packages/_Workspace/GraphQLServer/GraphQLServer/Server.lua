local HttpService = game:GetService("HttpService")

local graphQLServer = script:FindFirstAncestor("GraphQLServer")
local parent = graphQLServer.Parent
local GraphQL = require(parent.GraphQL)

local Promise = require(parent.Promise)
local LuauPolyfill = require(parent.LuauPolyfill)
local Object = LuauPolyfill.Object

local Fetch = require(parent.Fetch)

local fetch = Fetch.fetch
local DataLoader = require(parent.DataLoader)

local Response = require(script.Parent.Response)
local graphql = require(script.Parent.graphql)
local typeDefs = graphql.typeDefs

local resolvers = graphql.resolvers
local dataLoaders = graphql.dataLoaders

local buildTypeResolver = require(script.Parent.schemaUtils.buildTypeResolver)
local buildRootValue = require(script.Parent.schemaUtils.buildRootValue)
local buildFieldResolver = require(script.Parent.schemaUtils.buildFieldResolver)
local addMockResolvers = require(script.Parent.schemaUtils.addMockResolvers)

local getFFlagUserProfilesDataLoaderEnabled = require(parent.SharedFlags).getFFlagUserProfilesDataLoaderEnabled

local GraphQLServer = {}
GraphQLServer.__index = GraphQLServer

function GraphQLServer.new(data)
	local self = {}
	self.port = if data.port then data.port else 4000

	local success = false
	local result
	if not data.typeDefs then
		success, result = pcall(function()
			return require(script.Parent.compiled_schema)
		end)
	end

	if success and result then
		self.schema = GraphQL.buildASTSchema(result, {
			assumeValid = true,
			assumeValidSDL = true,
		})
	else
		local typeDefs2 = if data.typeDefs then data.typeDefs else typeDefs
		self.schema = GraphQL.buildSchema(typeDefs2)
	end

	local resolvers2 = if data.resolvers then data.resolvers else resolvers
	if type(data.mockResolvers) == "table" then
		resolvers2 = addMockResolvers(resolvers2, data.mockResolvers)
	end

	self.rootValue = buildRootValue(resolvers2)
	self.typeResolver = buildTypeResolver(resolvers2)
	self.fieldResolver = buildFieldResolver(resolvers2)
	self.fetchImpl = if data.fetchImpl then data.fetchImpl else fetch

	if getFFlagUserProfilesDataLoaderEnabled() then
		self.clientLoaders = Object.assign(
			{},
			{ userProfiles = dataLoaders.userProfilesDataLoader.new() },
			data.dataLoaderInitializers or {}
		)
	end

	setmetatable(self, GraphQLServer)
	return self
end

function GraphQLServer:fetchLocal(node)
	local decoded = if node then HttpService:JSONDecode(node.body) else {}

	local v = {}
	return Promise.new(function(resolve, _)
		GraphQL.graphql({
			schema = self.schema,
			source = decoded.query or decoded.mutation,
			rootValue = self.rootValue,
			contextValue = {
				fetchImpl = self.fetchImpl,
				dataLoaders =
					if getFFlagUserProfilesDataLoaderEnabled() then Object.assign({}, v, self.clientLoaders) else v,
			},

			typeResolver = self.typeResolver,
			fieldResolver = self.fieldResolver,
			variableValues = decoded.variables,
		}):andThen(function(p)
			resolve(Response.new(p))
		end)
	end)
end

return GraphQLServer