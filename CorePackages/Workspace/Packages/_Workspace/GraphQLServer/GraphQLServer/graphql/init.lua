local parent = script:FindFirstAncestor("GraphQLServer").Parent
local mergeTypeDefs = require(parent.GraphqlToolsMerge).mergeTypeDefs
local GraphQL = require(parent.GraphQL)

local resolvers = require(script.resolvers)
local generatedTypes = require(script.generatedTypes)
local luaTypeDefs = require(script.luaTypeDefs)
local dataLoaders = require(script.dataLoaders)
local mocks = require(script.mocks)

return {
	typeDefs = "",
	generateTypeDefs = function()
		local mergedTypeDefs = mergeTypeDefs(luaTypeDefs)
		local typeDefs = GraphQL.print(mergedTypeDefs)
		return typeDefs
	end,
	resolvers = resolvers,
	generatedTypes = generatedTypes,
	dataLoaders = dataLoaders,
	mocks = mocks,
}