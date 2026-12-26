local RobloxApolloClient = script:FindFirstAncestor("RobloxApolloClient")
local parent = RobloxApolloClient.Parent

local ApolloClient = require(parent.ApolloClient)
local ApolloLocalState = require(parent.ApolloLocalState)
local GraphQLServer = require(parent.GraphQLServer)

local graphQLServer = GraphQLServer.GraphQLServer
local apolloClient = ApolloClient.ApolloClient
local HttpLink = ApolloClient.HttpLink
local InMemoryCache = ApolloClient.InMemoryCache
local typePolicies = ApolloLocalState.typePolicies

function initalizeApolloClient(p)
	local graphQLServer2 = graphQLServer.new(p)
	local httpLink = HttpLink.new({
		uri = "/api",
		fetch = function(_, p)
			return graphQLServer2:fetchLocal(p)
		end,
	})

	local inMemoryCache = InMemoryCache.new({ typePolicies = typePolicies })

	local apolloClient2 = apolloClient.new({
		link = httpLink,
		cache = inMemoryCache,
	})

	return apolloClient2
end

return initalizeApolloClient