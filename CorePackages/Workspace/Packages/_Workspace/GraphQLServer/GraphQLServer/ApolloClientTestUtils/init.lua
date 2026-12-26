local HttpService = game:GetService("HttpService")
local parent = script:FindFirstAncestor("GraphQLServer").Parent

local ApolloClient = require(parent.ApolloClient)
local apolloClient = ApolloClient.ApolloClient
local HttpLink = ApolloClient.HttpLink
local InMemoryCache = ApolloClient.InMemoryCache

local ApolloLocalState = require(parent.ApolloLocalState)
local typePolicies = ApolloLocalState.typePolicies

local Server = require(script.Parent.Server)
local buildFetch = require(parent.Fetch).buildFetch

local LuauPolyfill = require(parent.LuauPolyfill)
local Object = LuauPolyfill.Object

local ApolloClientTestUtilsTypes = require(script.ApolloClientTestUtilsTypes)

local function mockHttpService(data) -- 1 equivalent call inferred from this helper
	return {
		RequestInternal = function(_, p)
			return {
				Start = function(_, callback)
					local response
					if data.responseMap and data.responseMap[p.Url] then
						response = data.responseMap[p.Url]
					else
						response = data.defaultResponse or {}
					end

					callback(true, {
						Body = HttpService:JSONEncode(response.Body),
						Success = response.Success == nil or response.Success,
						StatusCode = if response.StatusCode then response.StatusCode else 200,
						StatusMessage = if response.StatusMessage then response.StatusMessage else "OK",
						Headers = if response.Headers then response.Headers else {},
					})
					if data.responseSpy then
						data.responseSpy(p)
					end
				end,
			}
		end,
	}
end

local function mockApolloClient(data)
	local mockHttpService2 = mockHttpService(data) -- inferred equivalent call
	local server = Server.new({
		mockResolvers = data.mockResolvers,
		fetchImpl = buildFetch(mockHttpService2),
	})
	local apolloClient2 = apolloClient.new({
		cache = InMemoryCache.new({ typePolicies = typePolicies }),
		link = HttpLink.new({
			uri = "/api",
			fetch = function(_, p)
				return server:fetchLocal(p)
			end,
		}),
	})

	return apolloClient2
end

local function appendApolloClientToReducer(callback, apolloClient)
	return function(options, p)
		options = callback(options or {}, p)
		local result = Object.assign(table.clone(options), {
			ApolloClient = { apolloClient = apolloClient },
		})
		return result
	end
end

return {
	mockApolloClient = mockApolloClient,
	mockHttpService = mockHttpService,
	appendApolloClientToReducer = appendApolloClientToReducer,
}