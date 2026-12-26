-- 19 of 20 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local ApolloClient2 = {}
local Package = script.Parent.Parent
local parent = Package.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object
local setTimeout = LuauPolyfill.setTimeout

local Promise = require(parent.Promise)

local GraphQL = require(parent.GraphQL)

local jsutilsInvariant = require(Package.jsutils.invariant)
local invariant = jsutilsInvariant.invariant
local InvariantError = jsutilsInvariant.InvariantError

local core = require(script.Parent.Parent.link.core)
local ApolloLink = core.ApolloLink

local execute = core.execute

local cache2 = require(script.Parent.Parent.cache)

local utilities = require(script.Parent.Parent.utilities)

local compact = utilities.compact
local version = require(script.Parent.Parent.version).version

local http = require(script.Parent.Parent.link.http)
local HttpLink = http.HttpLink

local QueryManager = require(script.Parent.QueryManager).QueryManager

local ObservableQuery_types = require(script.Parent.ObservableQuery_types)

local types = require(Package.core.types)

local watchQueryOptions_types = require(script.Parent.watchQueryOptions_types)

local watchQueryOptions = require(script.Parent.watchQueryOptions)

local LocalState2 = require(script.Parent.LocalState)
local LocalState = LocalState2.LocalState

local ApolloClient_types = require(script.Parent.ApolloClient_types)

local function mergeOptions(defaults, options)
	return compact(
		defaults,
		options,
		Boolean.toJSBoolean(options.variables)
			and { variables = Object.assign({}, defaults.variables, options.variables) }
			or options.variables
	)
end
ApolloClient2.mergeOptions = mergeOptions

local ApolloClient = {}
ApolloClient.__index = ApolloClient

function ApolloClient.new(options)
	local self = setmetatable({}, ApolloClient)
	self.defaultOptions = {}
	self.resetStoreCallbacks = {}
	self.clearStoreCallbacks = {}

	local uri = options.uri
	local credentials = options.credentials
	local headers = options.headers
	local cache = options.cache
	local defaultOptions = options.defaultOptions
	local resolvers = options.resolvers
	local typeDefs = options.typeDefs
	local fragmentMatcher = options.fragmentMatcher
	local clientAwarenessName = options.name
	local clientAwarenessVersion = options.version

	local ssrMode = options.ssrMode ~= nil and options.ssrMode

	local ssrForceFetchDelay
	if options.ssrForceFetchDelay == nil then
		ssrForceFetchDelay = 0
	else
		ssrForceFetchDelay = options.ssrForceFetchDelay
	end

	local connectToDevTools
	if options.connectToDevTools == nil then
		connectToDevTools = typeof(_G) == "table" and not Boolean.toJSBoolean(_G.__APOLLO_CLIENT__) and _G.__DEV__
	else
		connectToDevTools = options.connectToDevTools
	end

	local queryDeduplication = options.queryDeduplication == nil or options.queryDeduplication

	local assumeImmutableResults = options.assumeImmutableResults ~= nil and options.assumeImmutableResults

	local link = options.link

	if not Boolean.toJSBoolean(link) then
		if Boolean.toJSBoolean(uri) then
			link = HttpLink.new({ uri = uri, credentials = credentials, headers = headers })
		else
			link = ApolloLink.empty()
		end
	end

	if not Boolean.toJSBoolean(cache) then
		error(
			InvariantError.new(
				"To initialize Apollo Client, you must specify a 'cache' property in the options object. \nFor more information, please visit: https://go.apollo.dev/c/docs"
			)
		)
	end

	self.link = link
	self.cache = cache
	self.disableNetworkFetches = Boolean.toJSBoolean(ssrMode) and ssrMode or ssrForceFetchDelay > 0
	self.queryDeduplication = queryDeduplication
	self.defaultOptions = Boolean.toJSBoolean(defaultOptions) and defaultOptions or {}
	self.typeDefs = typeDefs

	if Boolean.toJSBoolean(ssrForceFetchDelay) then
		setTimeout(function()
			self.disableNetworkFetches = false
			return self.disableNetworkFetches
		end, ssrForceFetchDelay)
	end

	self.version = version

	self.localState = LocalState.new({
		cache = cache,
		client = self,
		resolvers = resolvers,
		fragmentMatcher = fragmentMatcher,
	})

	self.queryManager = QueryManager.new({
		cache = self.cache,
		link = self.link,
		queryDeduplication = queryDeduplication,
		ssrMode = ssrMode,
		clientAwareness = {
			name = clientAwarenessName,
			version = clientAwarenessVersion,
		},
		localState = self.localState,
		assumeImmutableResults = assumeImmutableResults,
		onBroadcast = if connectToDevTools then function() end else nil,
	})

	return self
end

function ApolloClient:stop()
	self.queryManager:stop()
end

function ApolloClient:watchQuery(options)
	if Boolean.toJSBoolean(self.defaultOptions.watchQuery) then
		options = mergeOptions(self.defaultOptions.watchQuery, options)
	end

	if
		self.disableNetworkFetches
		and (options.fetchPolicy == "network-only" or options.fetchPolicy == "cache-and-network")
	then
		options = Object.assign({}, options, { fetchPolicy = "cache-first" })
	end
	return self.queryManager:watchQuery(options)
end

function ApolloClient:query(options)
	if Boolean.toJSBoolean(self.defaultOptions.query) then
		options = mergeOptions(self.defaultOptions.query, options)
	end

	invariant(
		options.fetchPolicy ~= "cache-and-network",
		"The cache-and-network fetchPolicy does not work with client.query, because client.query can only return a single result. Please use client.watchQuery to receive multiple results from the cache and the network, or consider using a different fetchPolicy, such as cache-first or network-only."
	)

	if self.disableNetworkFetches and options.fetchPolicy == "network-only" then
		options = Object.assign({}, options, { fetchPolicy = "cache-first" })
	end
	return self.queryManager:query(options)
end

function ApolloClient:mutate(options)
	if Boolean.toJSBoolean(self.defaultOptions.mutate) then
		options = mergeOptions(self.defaultOptions.mutate, options)
	end
	return self.queryManager:mutate(options)
end

function ApolloClient:subscribe(p)
	return self.queryManager:startGraphQLSubscription(p)
end

function ApolloClient:readQuery(options, optimistic: boolean?)
	if optimistic == nil then
		optimistic = false
	end
	return self.cache:readQuery(options, optimistic)
end

function ApolloClient:readFragment(options, optimistic: boolean?)
	if optimistic == nil then
		optimistic = false
	end
	return self.cache:readFragment(options, optimistic)
end

function ApolloClient:writeQuery(options)
	self.cache:writeQuery(options)
	self.queryManager:broadcastQueries()
end

function ApolloClient:writeFragment(options)
	self.cache:writeFragment(options)
	self.queryManager:broadcastQueries()
end

function ApolloClient:__actionHookForDevTools(devToolsHookCb)
	self.devToolsHookCb = devToolsHookCb
end

function ApolloClient:__requestRaw(p)
	return execute(self.link, p)
end

function ApolloClient:resetStore()
	return Promise.delay(0)
		:andThen(function()
			return self.queryManager:clearStore()
		end)
		:andThen(function()
			return Promise.all(Array.map(self.resetStoreCallbacks, function(resetStoreCallback)
				return resetStoreCallback()
			end))
		end)
		:andThen(function()
			return self:reFetchObservableQueries()
		end)
end

function ApolloClient:clearStore()
	return Promise.delay(0)
		:andThen(function()
			return self.queryManager:clearStore()
		end)
		:andThen(function()
			return Promise.all(Array.map(self.clearStoreCallbacks, function(clearStoreCallback)
				return clearStoreCallback()
			end))
		end)
end

function ApolloClient:onResetStore(cb)
	table.insert(self.resetStoreCallbacks, cb)
	return function()
		self.resetStoreCallbacks = Array.filter(self.resetStoreCallbacks, function(resetStoreCallback)
			return resetStoreCallback ~= cb
		end)
	end
end

function ApolloClient:onClearStore(cb)
	table.insert(self.clearStoreCallbacks, cb)
	return function()
		self.clearStoreCallbacks = Array.filter(self.clearStoreCallbacks, function(clearStoreCallback)
			return clearStoreCallback ~= cb
		end)
	end
end

function ApolloClient:reFetchObservableQueries(flag: boolean?)
	return self.queryManager:reFetchObservableQueries(flag)
end

function ApolloClient:refetchQueries(options)
	local map = self.queryManager:refetchQueries(options)
	local queries = {}
	local results = {}

	map:forEach(function(result, obsQuery)
		table.insert(queries, obsQuery)
		table.insert(results, result)
	end)

	local result = Promise.all(results)

	result.queries = queries
	result.results = results

	result:catch(function(err)
		invariant.debug(("In client.refetchQueries, Promise.all promise rejected with error %s"):format(err.message))
	end)

	return result
end

function ApolloClient:getObservableQueries(include)
	if include == nil then
		include = "active"
	end
	return self.queryManager:getObservableQueries(include)
end

function ApolloClient:extract(flag: boolean?)
	return self.cache:extract(flag)
end

function ApolloClient:restore(p)
	return self.cache:restore(p)
end

function ApolloClient:addResolvers(p)
	self.localState:addResolvers(p)
end

function ApolloClient:setResolvers(resolvers)
	self.localState:setResolvers(resolvers)
end

function ApolloClient:getResolvers()
	return self.localState:getResolvers()
end

function ApolloClient:setLocalStateFragmentMatcher(fragmentMatcher)
	self.localState:setFragmentMatcher(fragmentMatcher)
end

function ApolloClient:setLink(newLink)
	self.queryManager.link = newLink
	self.link = self.queryManager.link
end

ApolloClient2.ApolloClient = ApolloClient

return ApolloClient2