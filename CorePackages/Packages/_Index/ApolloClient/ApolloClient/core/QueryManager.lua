-- 66 of 66 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local exports = {}

local srcWorkspace = script.Parent.Parent
local rootWorkspace = srcWorkspace.Parent

local LuauPolyfill = require(rootWorkspace.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local instanceOf = LuauPolyfill.instanceof
local Map = LuauPolyfill.Map
local Object = LuauPolyfill.Object
local Set = LuauPolyfill.Set
local WeakMap = LuauPolyfill.WeakMap

local Promise = require(rootWorkspace.Promise)
local HttpService = game:GetService("HttpService")

local isCallable = require(srcWorkspace.luaUtils.isCallable)
local toJSBoolean = require(srcWorkspace.utilities.globals.null).toJSBoolean

local graphQLModule = require(rootWorkspace.GraphQL)

local invariantModule = require(srcWorkspace.jsutils.invariant)
local invariant = invariantModule.invariant
local InvariantError = invariantModule.InvariantError
local equal = require(srcWorkspace.jsutils.equal)

local linkCoreModule = require(script.Parent.Parent.link.core)

local execute = linkCoreModule.execute

local cacheModule = require(script.Parent.Parent.cache)

local canonicalStringify = cacheModule.canonicalStringify

local utilitiesModule = require(script.Parent.Parent.utilities)
local getDefaultValues = utilitiesModule.getDefaultValues
local getOperationDefinition = utilitiesModule.getOperationDefinition
local getOperationName = utilitiesModule.getOperationName
local hasClientExports = utilitiesModule.hasClientExports
local graphQLResultHasError = utilitiesModule.graphQLResultHasError
local removeConnectionDirectiveFromDocument = utilitiesModule.removeConnectionDirectiveFromDocument
local _canUseWeakMap = utilitiesModule.canUseWeakMap

local Observable = utilitiesModule.Observable

local asyncMap = utilitiesModule.asyncMap
local isNonEmptyArray = utilitiesModule.isNonEmptyArray
local Concast = utilitiesModule.Concast

local makeUniqueId = utilitiesModule.makeUniqueId
local isDocumentNode = utilitiesModule.isDocumentNode
local isNonNullObject = utilitiesModule.isNonNullObject
local errorsModule = require(script.Parent.Parent.errors)
local ApolloError = errorsModule.ApolloError

local isApolloError = errorsModule.isApolloError
local watchQueryOptions_types = require(script.Parent.watchQueryOptions_types)

local observableQueryModule = require(script.Parent.ObservableQuery)
local observableQueryTypesModule = require(script.Parent.ObservableQuery_types)
local ObservableQuery = observableQueryModule.ObservableQuery

local applyNextFetchPolicy = observableQueryModule.applyNextFetchPolicy
local networkStatusModule = require(script.Parent.networkStatus)
local NetworkStatus = networkStatusModule.NetworkStatus

local isNetworkRequestInFlight = networkStatusModule.isNetworkRequestInFlight
local types = require(script.Parent.types)

local localStateModule = require(script.Parent.LocalState)
local LocalState = localStateModule.LocalState

local queryInfoModule = require(script.Parent.QueryInfo)
local QueryInfo = queryInfoModule.QueryInfo

local shouldWriteResult = queryInfoModule.shouldWriteResult
local CacheWriteBehavior = queryInfoModule.CacheWriteBehavior

local hasOwnProperty = require(srcWorkspace.luaUtils.hasOwnProperty)

local QueryManager = {}
QueryManager.__index = QueryManager

function QueryManager.new(ref)
	local cache = ref.cache
	local link = ref.link
	local queryDeduplication = ref.queryDeduplication
	local onBroadcast = ref.onBroadcast
	local ssrMode = ref.ssrMode
	local clientAwareness = ref.clientAwareness
	local localState = ref.localState
	local assumeImmutableResults = ref.assumeImmutableResults
	if queryDeduplication == nil then
		queryDeduplication = false
	end
	if ssrMode == nil then
		ssrMode = false
	end
	if clientAwareness == nil then
		clientAwareness = {}
	end

	local self = setmetatable({}, QueryManager)

	self.clientAwareness = {}

	self.queries = Map.new()

	self.fetchCancelFns = Map.new()

	self.transformCache = WeakMap.new()

	self.queryIdCounter = 1
	self.requestIdCounter = 1
	self.mutationIdCounter = 1
	self.inFlightLinkObservables = Map.new()

	self.cache = cache
	self.link = link
	self.queryDeduplication = queryDeduplication
	self.clientAwareness = clientAwareness
	self.localState = localState or LocalState.new({ cache = cache })
	self.ssrMode = ssrMode
	self.assumeImmutableResults = Boolean.toJSBoolean(assumeImmutableResults)
	self.onBroadcast = onBroadcast
	if Boolean.toJSBoolean(self.onBroadcast) then
		self.mutationStore = {}
	end

	return self
end

function QueryManager:stop()
	self.queries:forEach(function(_, queryId)
		self:stopQueryNoBroadcast(queryId)
	end)

	self:cancelPendingFetches(InvariantError.new("QueryManager stopped while query was in flight"))
end

function QueryManager:cancelPendingFetches(error_)
	self.fetchCancelFns:forEach(function(callback)
		return callback(error_)
	end)
	self.fetchCancelFns:clear()
end

function QueryManager:mutate(ref)
	return Promise.resolve():andThen(function()
		local mutation = ref.mutation
		local variables = ref.variables
		local optimisticResponse = ref.optimisticResponse
		local updateQueries = ref.updateQueries
		local refetchQueries_ = ref.refetchQueries
		local awaitRefetchQueries = ref.awaitRefetchQueries
		local updateWithProxyFn = ref.update
		local onQueryUpdated = ref.onQueryUpdated
		local errorPolicy = ref.errorPolicy
		local fetchPolicy = ref.fetchPolicy
		local keepRootFields = ref.keepRootFields
		local context = ref.context

		local refetchQueries = if refetchQueries_ == nil then {} else refetchQueries_

		if awaitRefetchQueries == nil then
			awaitRefetchQueries = false
		end

		if errorPolicy == nil then
			errorPolicy = "none"
		end

		invariant(
			mutation,
			"mutation option is required. You must specify your GraphQL document in the mutation option."
		)
		invariant(
			not Boolean.toJSBoolean(fetchPolicy) or fetchPolicy == "no-cache",
			"Mutations only support a 'no-cache' fetchPolicy. If you don't want to disable the cache, remove your fetchPolicy setting to proceed with the default mutation behavior."
		)

		local mutationId = self:generateMutationId()
		mutation = self:transform(mutation).document

		local variables = self:getVariables(mutation, variables)

		if self:transform(mutation).hasClientExports then
			variables = self.localState:addExportedVariables(mutation, variables, context):expect()
		end

		local mutationStoreValue

		if Boolean.toJSBoolean(self.mutationStore) then
			self.mutationStore[mutationId] = {
				mutation = mutation,
				variables = variables,
				loading = true,
				error = nil,
			}

			mutationStoreValue = self.mutationStore[mutationId]
		else
			mutationStoreValue = self.mutationStore
		end

		if Boolean.toJSBoolean(optimisticResponse) then
			self:markMutationOptimistic(optimisticResponse, {
				mutationId = mutationId,
				document = mutation,
				variables = variables,
				fetchPolicy = fetchPolicy,
				errorPolicy = errorPolicy,
				context = context,
				updateQueries = updateQueries,
				update = updateWithProxyFn,
				keepRootFields = keepRootFields,
			})
		end

		self:broadcastQueries()

		local self_ = self

		return Promise.new(function(resolve, reject)
			return asyncMap(
				self:getObservableFromLink(
					mutation,
					Object.assign({}, context, { optimisticResponse = optimisticResponse }),
					variables,
					false
				),
				function(result)
					if graphQLResultHasError(result) and errorPolicy == "none" then
						error(ApolloError.new({ graphQLErrors = result.errors }))
					end

					if Boolean.toJSBoolean(mutationStoreValue) then
						mutationStoreValue.loading = false
						mutationStoreValue.error = nil
					end

					local storeResult = Object.assign({}, result)

					if isCallable(refetchQueries) then
						refetchQueries = refetchQueries(storeResult)
					end

					if errorPolicy == "ignore" and graphQLResultHasError(storeResult) then
						storeResult.errors = nil
					end

					return self:markMutationResult({
						mutationId = mutationId,
						result = storeResult,
						document = mutation,
						variables = variables,
						fetchPolicy = fetchPolicy,
						errorPolicy = errorPolicy,
						context = context,
						update = updateWithProxyFn,
						updateQueries = updateQueries,
						awaitRefetchQueries = awaitRefetchQueries,
						refetchQueries = refetchQueries,
						removeOptimistic = Boolean.toJSBoolean(optimisticResponse) and mutationId or nil,
						onQueryUpdated = onQueryUpdated,
						keepRootFields = keepRootFields,
					})
				end
			):subscribe({
				next = function(_, arg)
					self_:broadcastQueries()

					resolve(arg)
				end,
				error = function(_self, err)
					if Boolean.toJSBoolean(mutationStoreValue) then
						mutationStoreValue.loading = false
						mutationStoreValue.error = err
					end

					if Boolean.toJSBoolean(optimisticResponse) then
						self_.cache:removeOptimistic(mutationId)
					end

					self_:broadcastQueries()

					reject(instanceOf(err, ApolloError) and err or ApolloError.new({ networkError = err }))
				end,
			})
		end)
	end)
end

function QueryManager:markMutationResult(mutation, cache)
	if cache == nil then
		cache = self.cache
	end

	local result = mutation.result
	local cacheWrites = {}
	local skipCache = mutation.fetchPolicy == "no-cache"

	if not skipCache and shouldWriteResult(result, mutation.errorPolicy) then
		table.insert(cacheWrites, {
			result = result.data,
			dataId = "ROOT_MUTATION",
			query = mutation.document,
			variables = mutation.variables,
		})

		local updateQueries = mutation.updateQueries
		if updateQueries ~= nil then
			self.queries:forEach(function(ref, queryId)
				local observableQuery = ref.observableQuery

				local queryName
				if Boolean.toJSBoolean(observableQuery) then
					queryName = observableQuery.queryName
				else
					queryName = observableQuery
				end

				if not Boolean.toJSBoolean(queryName) or not hasOwnProperty(updateQueries, queryName) then
					return
				end
				local updater = updateQueries[queryName]
				local ref_ = self.queries:get(queryId)
				local document, variables = ref_.document, ref_.variables

				local ref__ = cache:diff({
					query = document,
					variables = variables,
					returnPartialData = true,
					optimistic = false,
				})
				local currentQueryResult, complete = ref__.result, ref__.complete

				if complete and Boolean.toJSBoolean(currentQueryResult) then
					local mutationResult = result
					local queryName2

					if Boolean.toJSBoolean(document) then
						local ref___ = getOperationName(document)
						if Boolean.toJSBoolean(ref___) then
							queryName2 = ref___
						else
							queryName2 = nil
						end
					else
						queryName2 = nil
					end

					local v = {
						mutationResult = mutationResult,
						queryName = queryName2,
						queryVariables = variables,
					}
					local nextQueryResult = updater(updateQueries, currentQueryResult, v)

					if Boolean.toJSBoolean(nextQueryResult) then
						table.insert(cacheWrites, {
							result = nextQueryResult,
							dataId = "ROOT_QUERY",
							query = document,
							variables = variables,
						})
					end
				end
			end)
		end
	end

	if
		#cacheWrites > 0
		or Boolean.toJSBoolean(mutation.refetchQueries)
		or Boolean.toJSBoolean(mutation.update)
		or Boolean.toJSBoolean(mutation.onQueryUpdated)
		or Boolean.toJSBoolean(mutation.removeOptimistic)
	then
		local results = {}

		self:refetchQueries({
			updateCache = function(_self, cache)
				if not skipCache then
					Array.forEach(cacheWrites, function(cacheWrite)
						return cache:write(cacheWrite)
					end)
				end

				local update = mutation.update
				if update ~= nil and Boolean.toJSBoolean(update) then
					if not skipCache then
						local diff = cache:diff({
							id = "ROOT_MUTATION",

							query = self:transform(mutation.document).asQuery,
							variables = mutation.variables,
							optimistic = false,
							returnPartialData = true,
						})

						if diff.complete then
							result = Object.assign({}, result, { data = diff.result })
						end
					end

					update(mutation, cache, result, {
						context = mutation.context,
						variables = mutation.variables,
					})
				end

				if not skipCache and not mutation.keepRootFields then
					cache:modify({
						id = "ROOT_MUTATION",
						fields = function(__self, value, ref)
							local fieldName, DELETE = ref.fieldName, ref.DELETE
							if fieldName == "__typename" then
								return value
							end
							return DELETE
						end,
					})
				end
			end,

			include = mutation.refetchQueries,
			optimistic = false,

			removeOptimistic = mutation.removeOptimistic,

			onQueryUpdated = Boolean.toJSBoolean(mutation.onQueryUpdated) and mutation.onQueryUpdated or nil,
		}):forEach(function(p)
			return table.insert(results, p)
		end)

		if mutation.awaitRefetchQueries or Boolean.toJSBoolean(mutation.onQueryUpdated) then
			return Promise.all(Array.filter(results, toJSBoolean)):andThen(function()
				return result
			end)
		end
	end

	return Promise.resolve(result)
end

function QueryManager:markMutationOptimistic(optimisticResponse, mutation)
	local data = if isCallable(optimisticResponse) then optimisticResponse(mutation.variables) else optimisticResponse

	return self.cache:recordOptimisticTransaction(function(cache)
		local ok, error_ = pcall(function()
			self:markMutationResult(Object.assign({}, mutation, { result = { data = data } }), cache)
		end)
		if not ok then
			invariant.error(error_)
		end
	end, mutation.mutationId)
end

function QueryManager:fetchQuery(queryId: string, options, networkStatus)
	return self:fetchQueryObservable(queryId, options, networkStatus).promise
end

function QueryManager:getQueryStore()
	local store = {}
	self.queries:forEach(function(info, queryId)
		store[queryId] = {
			variables = info.variables,
			networkStatus = info.networkStatus,
			networkError = info.networkError,
			graphQLErrors = info.graphQLErrors,
		}
	end)
	return store
end

function QueryManager:resetErrors(queryId: string)
	local queryInfo = self.queries:get(queryId)
	if Boolean.toJSBoolean(queryInfo) then
		queryInfo.networkError = nil
		queryInfo.graphQLErrors = {}
	end
end

function QueryManager:transform(document)
	local transformCache = self.transformCache

	if not transformCache:has(document) then
		local transformed = self.cache:transformDocument(document)
		local forLink = removeConnectionDirectiveFromDocument(self.cache:transformForLink(transformed))

		local clientQuery = self.localState:clientQuery(transformed)

		local serverQuery
		if Boolean.toJSBoolean(forLink) then
			serverQuery = self.localState:serverQuery(forLink)
		else
			serverQuery = forLink
		end

		local cacheEntry = {
			document = transformed,
			hasClientExports = hasClientExports(transformed),
			hasForcedResolvers = self.localState:shouldForceResolvers(transformed),
			clientQuery = clientQuery,
			serverQuery = serverQuery,
			defaultVars = getDefaultValues(getOperationDefinition(transformed)),

			asQuery = Object.assign({}, transformed, {
				definitions = Array.map(transformed.definitions, function(def)
					if def.kind == "OperationDefinition" and def.operation ~= "query" then
						return (Object.assign({}, def, { operation = "query" }))
					end
					return def
				end),
			}),
		}

		local function add(doc) -- 4 equivalent calls inferred from this helper
			if doc ~= nil and not transformCache:has(doc) then
				transformCache:set(doc, cacheEntry)
			end
		end

		add(document) -- inferred equivalent call
		add(transformed) -- inferred equivalent call
		add(clientQuery) -- inferred equivalent call
		add(serverQuery) -- inferred equivalent call
	end

	return transformCache:get(document)
end

function QueryManager:getVariables(document, variables)
	return Object.assign({}, self:transform(document).defaultVars, variables)
end

function QueryManager:watchQuery(options)
	options = Object.assign({}, options, {
		variables = self:getVariables(options.query, options.variables),
	})

	if typeof(options.notifyOnNetworkStatusChange) == "nil" then
		options.notifyOnNetworkStatusChange = false
	end

	local queryInfo = QueryInfo.new(self.cache)
	local observable = ObservableQuery.new({
		queryManager = self,
		queryInfo = queryInfo,
		options = options,
	})

	self.queries:set(observable.queryId, queryInfo)

	queryInfo:init({
		document = options.query,
		observableQuery = observable,
		variables = options.variables,
	})

	return observable
end

function QueryManager:query(options, queryId: string?)
	if queryId == nil then
		queryId = self:generateQueryId()
	end

	invariant(
		options.query,
		"query option is required. You must specify your GraphQL document in the query option."
	)

	invariant(options.query.kind == "Document", 'You must wrap the query string in a "gql" tag.')

	invariant(
		not Boolean.toJSBoolean(options.returnPartialData),
		"returnPartialData option only supported on watchQuery."
	)

	invariant(
		not Boolean.toJSBoolean(options.pollInterval),
		"pollInterval option only supported on watchQuery."
	)

	return self:fetchQuery(queryId, options)
		:andThen(function(p)
			self:stopQuery(queryId)
			return p
		end)
		:catch(function(message)
			self:stopQuery(queryId)
			error(message)
		end)
end

function QueryManager:generateQueryId(): string
	local result = self.queryIdCounter
	self.queryIdCounter += 1
	return tostring(result)
end

function QueryManager:generateRequestId()
	local result = self.requestIdCounter
	self.requestIdCounter += 1
	return result
end

function QueryManager:generateMutationId(): string
	local result = self.mutationIdCounter
	self.mutationIdCounter += 1
	return tostring(result)
end

function QueryManager:stopQueryInStore(queryId: string)
	self:stopQueryInStoreNoBroadcast(queryId)
	self:broadcastQueries()
end

function QueryManager:stopQueryInStoreNoBroadcast(queryId: string)
	local queryInfo = self.queries:get(queryId)
	if Boolean.toJSBoolean(queryInfo) then
		queryInfo:stop()
	end
end

function QueryManager:clearStore()
	self:cancelPendingFetches(InvariantError.new("Store reset while query was in flight (not completed in link chain)"))

	self.queries:forEach(function(queryInfo, _)
		if Boolean.toJSBoolean(queryInfo.observableQuery) then
			queryInfo.networkStatus = NetworkStatus.loading
		else
			queryInfo:stop()
		end
	end)

	if Boolean.toJSBoolean(self.mutationStore) then
		self.mutationStore = {}
	end

	return self.cache:reset()
end

function QueryManager:resetStore()
	return self:clearStore():andThen(function()
		return self:reFetchObservableQueries()
	end)
end

function QueryManager:getObservableQueries(include)
	if include == nil then
		include = "active"
	end

	local queries = Map.new(nil)

	local queryNamesAndDocs = Map.new(nil)

	local legacyQueryOptions = Set.new()

	if Array.isArray(include) then
		Array.forEach(include, function(desc)
			if typeof(desc) == "string" then
				queryNamesAndDocs:set(desc, false)
			elseif isDocumentNode(desc) then
				queryNamesAndDocs:set(self:transform(desc).document, false)
			elseif isNonNullObject(desc) and Boolean.toJSBoolean(desc.query) then
				legacyQueryOptions:add(desc)
			end
		end)
	end

	self.queries:forEach(function(ref, queryId)
		local oq, document = ref.observableQuery, ref.document
		if Boolean.toJSBoolean(oq) then
			if include == "all" then
				queries:set(queryId, oq)
				return
			end

			local queryName = oq.queryName
			local fetchPolicy = oq.options.fetchPolicy

			if fetchPolicy == "standby" or not oq:hasObservers() then
				return
			end

			if
				include == "active"
				or Boolean.toJSBoolean(queryName) and queryNamesAndDocs:has(queryName)
				or Boolean.toJSBoolean(document) and queryNamesAndDocs:has(document)
			then
				queries:set(queryId, oq)
				if Boolean.toJSBoolean(queryName) then
					queryNamesAndDocs:set(queryName, true)
				end
				if Boolean.toJSBoolean(document) then
					queryNamesAndDocs:set(document, true)
				end
			end
		end
	end)

	if Boolean.toJSBoolean(legacyQueryOptions.size) then
		for _, options in legacyQueryOptions do
			local queryId = makeUniqueId("legacyOneTimeQuery")
			local queryInfo = self:getQuery(queryId):init({
				document = options.query,
				variables = options.variables,
			})
			local oq = ObservableQuery.new({
				queryManager = self,
				queryInfo = queryInfo,
				options = Object.assign({}, options, { fetchPolicy = "network-only" }),
			})
			queryInfo:setObservableQuery(oq)
			queries:set(queryId, oq)
		end
	end

	if _G.__DEV__ and Boolean.toJSBoolean(queryNamesAndDocs.size) then
		queryNamesAndDocs:forEach(function(included, nameOrDoc)
			if not included then
				invariant.warn(
					("Unknown query %s%s requested in refetchQueries options.include array"):format(
						typeof(nameOrDoc) == "string" and "named " or "",
						HttpService:JSONEncode(nameOrDoc)
					)
				)
			end
		end)
	end

	return queries
end

function QueryManager:reFetchObservableQueries(includeStandby: boolean?)
	if includeStandby == nil then
		includeStandby = false
	end

	local observableQueryPromises = {}

	self:getObservableQueries(Boolean.toJSBoolean(includeStandby) and "all" or "active")
		:forEach(function(observableQuery, queryId)
			local fetchPolicy = observableQuery.options.fetchPolicy
			observableQuery:resetLastResults()
			if Boolean.toJSBoolean(includeStandby) or fetchPolicy ~= "standby" and fetchPolicy ~= "cache-only" then
				table.insert(observableQueryPromises, observableQuery:refetch())
			end
			self:getQuery(queryId):setDiff(nil)
		end)

	self:broadcastQueries()

	return Promise.all(Array.filter(observableQueryPromises, toJSBoolean))
end

function QueryManager:setObservableQuery(observableQuery)
	self:getQuery(observableQuery.queryId):setObservableQuery(observableQuery)
end

function QueryManager:startGraphQLSubscription(ref)
	local query = ref.query
	local fetchPolicy = ref.fetchPolicy
	local errorPolicy = ref.errorPolicy
	local variables = ref.variables
	local context = ref.context
	if ref.context == nil then
		context = {}
	end

	local query = self:transform(query).document
	variables = self:getVariables(query, variables)

	local function makeObservable(variables)
		return self:getObservableFromLink(query, context, variables):map(function(result)
			if fetchPolicy ~= "no-cache" then
				if shouldWriteResult(result, errorPolicy) then
					self.cache:write({
						query = query,
						result = result.data,
						dataId = "ROOT_SUBSCRIPTION",
						variables = variables,
					})
				end

				self:broadcastQueries()
			end

			if graphQLResultHasError(result) then
				error(ApolloError.new({ graphQLErrors = result.errors }))
			end

			return result
		end)
	end

	if self:transform(query).hasClientExports then
		local observablePromise = self.localState
			:addExportedVariables(query, variables, context)
			:andThen(makeObservable)

		return Observable.new(function(observer)
			local sub
			observablePromise:andThen(function(object)
				sub = object:subscribe(observer)
				return sub
			end, observer.error)
			return function()
				if sub ~= nil then
					return sub:unsubscribe()
				end
				return sub
			end
		end)
	end

	return makeObservable(variables)
end

function QueryManager:stopQuery(queryId: string)
	self:stopQueryNoBroadcast(queryId)
	self:broadcastQueries()
end

function QueryManager:stopQueryNoBroadcast(queryId: string)
	self:stopQueryInStoreNoBroadcast(queryId)
	self:removeQuery(queryId)
end

function QueryManager:removeQuery(queryId: string)
	self.fetchCancelFns:delete(queryId)
	self:getQuery(queryId):stop()
	self.queries:delete(queryId)
end

function QueryManager:broadcastQueries()
	if Boolean.toJSBoolean(self.onBroadcast) then
		self:onBroadcast()
	end

	self.queries:forEach(function(object, _)
		return object:notify()
	end)
end

function QueryManager:getLocalState()
	return self.localState
end

function QueryManager:getObservableFromLink(query, context, variables, deduplication: boolean?)
	if deduplication == nil then
		if Boolean.toJSBoolean(context) then
			if context.queryDeduplication ~= nil then
				deduplication = context.queryDeduplication
			else
				deduplication = self.queryDeduplication
			end
		else
			deduplication = self.queryDeduplication
		end
	end

	local observable
	local serverQuery = self:transform(query).serverQuery

	if Boolean.toJSBoolean(serverQuery) then
		local inFlightLinkObservables = self.inFlightLinkObservables
		local link = self.link

		local operation = {
			query = serverQuery,
			variables = variables,
			operationName = Boolean.toJSBoolean(getOperationName(serverQuery)) and getOperationName(serverQuery) or nil,
			context = self:prepareContext(Object.assign({}, context, {
				forceFetch = not deduplication,
			})),
		}

		context = operation.context

		if deduplication then
			local ref = inFlightLinkObservables:get(serverQuery)
			local byVariables = Boolean.toJSBoolean(ref) and ref or Map.new(nil)
			inFlightLinkObservables:set(serverQuery, byVariables)

			local varJson = canonicalStringify(variables)
			observable = byVariables:get(varJson)

			if not Boolean.toJSBoolean(observable) then
				local concast = Concast.new({ (execute(link, operation)) })

				observable = concast
				byVariables:set(varJson, observable)

				concast:cleanup(function()
					if Boolean.toJSBoolean(byVariables:delete(varJson)) and byVariables.size < 1 then
						inFlightLinkObservables:delete(serverQuery)
					end
				end)
			end
		else
			observable = Concast.new({ (execute(link, operation)) })
		end
	else
		observable = Concast.new({
			Observable.of({ data = {} }),
		})
		context = self:prepareContext(context)
	end

	local clientQuery = self:transform(query).clientQuery

	if toJSBoolean(clientQuery) then
		observable = asyncMap(observable, function(result)
			return self.localState:runResolvers({
				document = clientQuery,
				remoteResult = result,
				context = context,
				variables = variables,
			})
		end)
	end

	return observable
end

function QueryManager:getResultsFromLink(queryInfo, cacheWriteBehavior, options)
	queryInfo.lastRequestId = self:generateRequestId()
	local requestId = queryInfo.lastRequestId

	return asyncMap(
		self:getObservableFromLink(queryInfo.document, options.context, options.variables),
		function(result)
			local hasErrors = isNonEmptyArray(result.errors)

			if requestId >= queryInfo.lastRequestId then
				if hasErrors and options.errorPolicy == "none" then
					error(queryInfo:markError(ApolloError.new({ graphQLErrors = result.errors })))
				end
				queryInfo:markResult(result, options, cacheWriteBehavior)
				queryInfo:markReady()
			end

			local aqr = {
				data = result.data,
				loading = false,
				networkStatus = Boolean.toJSBoolean(queryInfo.networkStatus) and queryInfo.networkStatus
					or NetworkStatus.ready,
			}

			if hasErrors and options.errorPolicy ~= "ignore" then
				aqr.errors = result.errors
			end

			return aqr
		end,
		function(networkError)
			local error_
			if isApolloError(networkError) then
				error_ = networkError
			else
				error_ = ApolloError.new({ networkError = networkError })
			end

			if requestId >= queryInfo.lastRequestId then
				queryInfo:markError(error_)
			end

			error(error_)
		end
	)
end

function QueryManager:fetchQueryObservable(queryId: string, options, networkStatus)
	if networkStatus == nil then
		networkStatus = NetworkStatus.loading
	end

	local query = self:transform(options.query).document
	local variables = self:getVariables(query, options.variables)
	local queryInfo = self:getQuery(queryId)

	local fetchPolicy = options.fetchPolicy
	local errorPolicy = options.errorPolicy
	local returnPartialData = options.returnPartialData
	local notifyOnNetworkStatusChange = options.notifyOnNetworkStatusChange
	local context = options.context

	if fetchPolicy == nil then
		fetchPolicy = "cache-first"
	end
	if errorPolicy == nil then
		errorPolicy = "none"
	end
	if returnPartialData == nil then
		returnPartialData = false
	end
	if notifyOnNetworkStatusChange == nil then
		notifyOnNetworkStatusChange = false
	end
	if context == nil then
		context = {}
	end

	local normalized = Object.assign({}, options, {
		query = query,
		variables = variables,
		fetchPolicy = fetchPolicy,
		errorPolicy = errorPolicy,
		returnPartialData = returnPartialData,
		notifyOnNetworkStatusChange = notifyOnNetworkStatusChange,
		context = context,
	})

	local function fromVariables(variables)
		normalized.variables = variables
		return self:fetchQueryByPolicy(queryInfo, normalized, networkStatus)
	end

	local concast

	self.fetchCancelFns:set(queryId, function(p)
		Promise.delay(0):andThen(function()
			return concast:cancel(p)
		end)
	end)

	concast = Concast.new((function()
		if self:transform(normalized.query).hasClientExports then
			return self.localState:addExportedVariables(normalized.query, normalized.variables, normalized.context)
				:andThen(fromVariables)
		end
		return fromVariables(normalized.variables)
	end)())

	concast:cleanup(function()
		self.fetchCancelFns:delete(queryId)
		applyNextFetchPolicy(options)
	end)

	return concast
end

function QueryManager:refetchQueries(ref)
	local updateCache = ref.updateCache
	local include = ref.include
	local optimistic = ref.optimistic
	local removeOptimistic = ref.removeOptimistic
	local onQueryUpdated = ref.onQueryUpdated
	if optimistic == nil then
		optimistic = false
	end
	if removeOptimistic == nil then
		if Boolean.toJSBoolean(optimistic) then
			removeOptimistic = makeUniqueId("refetchQueries")
		else
			removeOptimistic = nil
		end
	end

	local includedQueriesById = Map.new(nil)

	if Boolean.toJSBoolean(include) then
		self:getObservableQueries(include):forEach(function(oq, queryId)
			includedQueriesById:set(queryId, {
				oq = oq,
				lastDiff = self:getQuery(queryId):getDiff(),
			})
		end)
	end

	local results = Map.new(nil)

	if Boolean.toJSBoolean(updateCache) then
		self.cache:batch({
			update = updateCache,
			optimistic = if optimistic and Boolean.toJSBoolean(removeOptimistic) then removeOptimistic else false,

			removeOptimistic = removeOptimistic,
			onWatchUpdated = function(_self, watch, diff, lastDiff): boolean?
				local oq
				if instanceOf(watch.watcher, QueryInfo) then
					oq = watch.watcher.observableQuery
				else
					oq = instanceOf(watch.watcher, QueryInfo)
				end

				if Boolean.toJSBoolean(oq) then
					if onQueryUpdated then
						includedQueriesById:delete(oq.queryId)

						local result = onQueryUpdated(ref, oq, diff, lastDiff)

						if result == true then
							result = oq:refetch()
						end

						if result ~= false then
							results:set(oq, result)
						end

						return false
					end

					if onQueryUpdated then
						includedQueriesById:set(oq.queryId, { oq = oq, lastDiff = lastDiff, diff = diff })
					end
				end

				return nil
			end,
		})
	end

	if Boolean.toJSBoolean(includedQueriesById.size) then
		includedQueriesById:forEach(function(ref__, queryId: string)
			local oq, lastDiff, diff = ref__.oq, ref__.lastDiff, ref__.diff
			local result

			if onQueryUpdated ~= nil then
				if diff == nil then
					local info = oq.queryInfo
					info:reset()
					diff = info:getDiff()
				end

				result = onQueryUpdated(ref, oq, diff, lastDiff)
			end

			if onQueryUpdated == nil or result == true then
				result = oq:refetch()
			end

			if result ~= false then
				results:set(oq, result)
			end

			local ref___ = string.find(queryId, "legacyOneTimeQuery")
			if ref___ ~= nil and ref___ >= 1 then
				self:stopQueryNoBroadcast(queryId)
			end
		end)
	end

	if Boolean.toJSBoolean(removeOptimistic) then
		self.cache:removeOptimistic(removeOptimistic)
	end

	return results
end

function QueryManager:fetchQueryByPolicy(queryInfo, ref, networkStatus)
	local query = ref.query
	local variables = ref.variables
	local fetchPolicy = ref.fetchPolicy
	local refetchWritePolicy = ref.refetchWritePolicy
	local errorPolicy = ref.errorPolicy
	local returnPartialData = ref.returnPartialData
	local context = ref.context
	local notifyOnNetworkStatusChange = ref.notifyOnNetworkStatusChange

	local oldNetworkStatus = queryInfo.networkStatus

	queryInfo:init({
		document = query,
		variables = variables,
		networkStatus = networkStatus,
	})

	local function readCache() -- 4 equivalent calls inferred from this helper
		return queryInfo:getDiff(variables)
	end

	local function resultsFromCache(diff, networkStatus)
		if networkStatus == nil then
			networkStatus = Boolean.toJSBoolean(queryInfo.networkStatus) and queryInfo.networkStatus
				or NetworkStatus.loading
		end

		local data = diff.result

		if
			_G.__DEV__
			and diff.missing ~= nil
			and isNonEmptyArray(diff.missing)
			and not equal(data, {})
			and not Boolean.toJSBoolean(returnPartialData)
		then
			invariant.debug(
				("Missing cache result fields: %s"):format(Array.join(
					Array.map(diff.missing, function(p)
						return Array.join(p.path, ".")
					end),
					", "
				)),
				diff.missing
			)
		end

		local function fromData(data)
			return Observable.of((Object.assign(
				{},
				{
					data = data,
					loading = isNetworkRequestInFlight(networkStatus),
					networkStatus = networkStatus,
				},
				if Boolean.toJSBoolean(diff.complete) then nil else { partial = true }
			)))
		end

		if Boolean.toJSBoolean(data) and self:transform(query).hasForcedResolvers then
			return self.localState:runResolvers({
				document = query,
				remoteResult = { data = data },
				context = context,
				variables = variables,
				onlyRunForcedResolvers = true,
			}):andThen(function(resolved)
				return fromData(Boolean.toJSBoolean(resolved.data) and resolved.data or nil)
			end)
		end

		return fromData(data)
	end

	local cacheWriteBehavior = if fetchPolicy == "no-cache"
		then CacheWriteBehavior.FORBID
		elseif networkStatus == NetworkStatus.refetch and refetchWritePolicy ~= "merge"
		then CacheWriteBehavior.OVERWRITE
		else CacheWriteBehavior.MERGE

	local function resultsFromLink()
		return self:getResultsFromLink(queryInfo, cacheWriteBehavior, {
			variables = variables,
			context = context,
			fetchPolicy = fetchPolicy,
			errorPolicy = errorPolicy,
		})
	end

	local shouldNotify = notifyOnNetworkStatusChange
		and typeof(oldNetworkStatus) == "number"
		and oldNetworkStatus ~= networkStatus
		and isNetworkRequestInFlight(networkStatus)

	if fetchPolicy == "cache-first" then
		local diff = readCache() -- inferred equivalent call
		if Boolean.toJSBoolean(diff.complete) then
			return { resultsFromCache(diff, queryInfo:markReady()) }
		end

		if Boolean.toJSBoolean(returnPartialData) or Boolean.toJSBoolean(shouldNotify) then
			return { resultsFromCache(diff), resultsFromLink() }
		end

		return { resultsFromLink() }
	elseif fetchPolicy == "cache-and-network" then
		local diff = readCache() -- inferred equivalent call
		if
			Boolean.toJSBoolean(diff.complete)
			or Boolean.toJSBoolean(returnPartialData)
			or Boolean.toJSBoolean(shouldNotify)
		then
			return { resultsFromCache(diff), resultsFromLink() }
		end

		return { resultsFromLink() }
	elseif fetchPolicy == "cache-only" then
		return { resultsFromCache(readCache(), queryInfo:markReady()) } -- inferred equivalent call
	elseif fetchPolicy == "network-only" then
		if Boolean.toJSBoolean(shouldNotify) then
			return { resultsFromCache(readCache()), resultsFromLink() }
		end

		return { resultsFromLink() }
	elseif fetchPolicy == "no-cache" then
		if Boolean.toJSBoolean(shouldNotify) then
			return {
				resultsFromCache(queryInfo:getDiff()),
				resultsFromLink(),
			}
		end

		return { resultsFromLink() }
	elseif fetchPolicy == "standby" then
		return {}
	end
	local diff = readCache() -- inferred equivalent call
	if Boolean.toJSBoolean(diff.complete) then
		return { resultsFromCache(diff, queryInfo:markReady()) }
	end

	if Boolean.toJSBoolean(returnPartialData) or Boolean.toJSBoolean(shouldNotify) then
		return { resultsFromCache(diff), resultsFromLink() }
	end

	return { resultsFromLink() }
end

function QueryManager:getQuery(queryId: string)
	if Boolean.toJSBoolean(queryId) and not self.queries:has(queryId) then
		self.queries:set(queryId, QueryInfo.new(self.cache))
	end
	return self.queries:get(queryId)
end

function QueryManager:prepareContext(context)
	if context == nil then
		context = {}
	end
	local newContext = self.localState:prepareContext(context)
	return Object.assign({}, newContext, { clientAwareness = self.clientAwareness })
end

exports.QueryManager = QueryManager

return exports