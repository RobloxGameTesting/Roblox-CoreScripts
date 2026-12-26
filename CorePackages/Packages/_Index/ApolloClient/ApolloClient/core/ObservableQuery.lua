-- 36 of 36 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent
local rootWorkspace = srcWorkspace.Parent
local exports = {}

local LuauPolyfill = require(rootWorkspace.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object
local Set = LuauPolyfill.Set
local setTimeout = LuauPolyfill.setTimeout
local clearTimeout = LuauPolyfill.clearTimeout

local isCallable = require(srcWorkspace.luaUtils.isCallable)

local Promise = require(rootWorkspace.Promise)

local invariantModule = require(srcWorkspace.jsutils.invariant)
local invariant = invariantModule.invariant
local equal = require(srcWorkspace.jsutils.equal)

local networkStatusModule = require(script.Parent.networkStatus)
local NetworkStatus = networkStatusModule.NetworkStatus

local isNetworkRequestInFlight = networkStatusModule.isNetworkRequestInFlight

local utilitiesModule = require(script.Parent.Parent.utilities)

local compact = utilitiesModule.compact
local cloneDeep = utilitiesModule.cloneDeep
local getOperationDefinition = utilitiesModule.getOperationDefinition
local Observable = utilitiesModule.Observable

local iterateObserversSafely = utilitiesModule.iterateObserversSafely
local isNonEmptyArray = utilitiesModule.isNonEmptyArray
local fixObservableSubclass = utilitiesModule.fixObservableSubclass

local errorsModule = require(script.Parent.Parent.errors)
local ApolloError = errorsModule.ApolloError

local types = require(script.Parent.types)

local watchQueryOptions_types = require(script.Parent.watchQueryOptions_types)

local QueryInfo = require(script.Parent.QueryInfo)

local ObservableQuery_types = require(script.Parent.ObservableQuery_types)

local defaultSubscriptionObserverErrorCallback

local warnedAboutUpdateQuery = false

local ObservableQuery = setmetatable({}, { __index = Observable })
function ObservableQuery.__index(t, key)
	if key == "variables" then
		return t.options.variables
	end
	if rawget(t, key) then
		return rawget(t, key)
	end
	if rawget(ObservableQuery, key) then
		return rawget(ObservableQuery, key)
	end
	return getmetatable(ObservableQuery).__index[key]
end
function ObservableQuery.__newindex(t, key, value)
	if key == "variables" then
		error("setting getter-only property 'variables'")
	end
	rawset(t, key, value)
end

function ObservableQuery.new(ref)
	local queryManager = ref.queryManager
	local queryInfo = ref.queryInfo
	local options = ref.options
	local self
	self = setmetatable(
		Observable.new(function(observer)
			xpcall(function()
				local subObserver = observer._subscription._observer
				if Boolean.toJSBoolean(subObserver) and not Boolean.toJSBoolean(subObserver.error) then
					subObserver.error = defaultSubscriptionObserverErrorCallback
				end
			end, function() end)

			local first = not Boolean.toJSBoolean(self.observers.size)
			self.observers:add(observer)

			if Boolean.toJSBoolean(self.lastError) then
				if Boolean.toJSBoolean(observer.error) then
					observer:error(self.lastError)
				end
			elseif Boolean.toJSBoolean(self.lastResult) and Boolean.toJSBoolean(observer.next) then
				observer:next(self.lastResult)
			end

			if first then
				self:reobserve():catch(function() end)
			end

			return function()
				if self.observers:delete(observer) and not Boolean.toJSBoolean(self.observers.size) then
					self:tearDownQuery()
				end
			end
		end),
		ObservableQuery
	)

	self.observers = Set.new()
	self.subscriptions = Set.new()

	self.observer = {
		next = function(_self, result)
			if Boolean.toJSBoolean(self.lastError) or self:isDifferentFromLastResult(result) then
				self:updateLastResult(result)
				iterateObserversSafely(self.observers, "next", result)
			end
		end,
		error = function(_self, error_)
			local v = self
			local assign = Object.assign
			local lastResult = self.lastResult
			local v2 = {}
			v2.error = error_
			v2.errors = error_.graphQLErrors
			v2.networkStatus = NetworkStatus.error
			v2.loading = false
			v:updateLastResult((assign({}, lastResult, v2)))

			self.lastError = error_
			iterateObserversSafely(self.observers, "error", self.lastError)
		end,
	}

	self.isTornDown = false

	self.options = options
	self.queryId = queryManager:generateQueryId()

	local opDef = getOperationDefinition(options.query)

	if not Boolean.toJSBoolean(opDef) then
		self.queryName = opDef
	elseif Boolean.toJSBoolean(opDef.name) then
		self.queryName = opDef.name.value
	else
		self.queryName = opDef.name
	end

	self.initialFetchPolicy = Boolean.toJSBoolean(options.fetchPolicy) and options.fetchPolicy or "cache-first"

	self.queryManager = queryManager
	self.queryInfo = queryInfo
	return self
end

function ObservableQuery:result()
	return Promise.new(function(resolve, reject)
		local subscription

		local observer
		local functions = {}
		function functions.next(_self, result)
			resolve(result)

			self.observers:delete(observer)
			if not Boolean.toJSBoolean(self.observers.size) then
				self.queryManager:removeQuery(self.queryId)
			end
			setTimeout(function()
				subscription:unsubscribe()
			end, 0)
		end
		function functions.error(_, err)
			reject(err)
		end

		observer = functions

		subscription = self:subscribe(observer)
	end)
end

function ObservableQuery:getCurrentResult(saveAsLastResult: boolean?)
	if saveAsLastResult == nil then
		saveAsLastResult = true
	end

	local lastResult = self.lastResult

	local fetchPolicy = self.options.fetchPolicy == nil and "cache-first" or self.options.fetchPolicy

	local networkStatus
	if Boolean.toJSBoolean(self.queryInfo.networkStatus) then
		networkStatus = self.queryInfo.networkStatus
	elseif Boolean.toJSBoolean(lastResult) and Boolean.toJSBoolean(lastResult.networkStatus) then
		networkStatus = lastResult.networkStatus
	else
		networkStatus = NetworkStatus.ready
	end

	local result = Object.assign(
		{},
		lastResult,
		{ loading = isNetworkRequestInFlight(networkStatus), networkStatus = networkStatus }
	)

	if not self.queryManager:transform(self.options.query).hasForcedResolvers then
		local diff = self.queryInfo:getDiff()

		if Boolean.toJSBoolean(diff.complete) or Boolean.toJSBoolean(self.options.returnPartialData) then
			result.data = diff.result
		else
			result.data = nil
		end

		if Boolean.toJSBoolean(diff.complete) then
			if
				result.networkStatus == NetworkStatus.loading
				and (fetchPolicy == "cache-first" or fetchPolicy == "cache-only")
			then
				result.networkStatus = NetworkStatus.ready
				result.loading = false
			end
			result.partial = nil
		elseif fetchPolicy ~= "no-cache" then
			result.partial = true
		end

		if
			not (
				Boolean.toJSBoolean(diff.complete)
				or Boolean.toJSBoolean(self.options.partialRefetch)
				or Boolean.toJSBoolean(result.loading)
				or Boolean.toJSBoolean(result.data)
				or Boolean.toJSBoolean(result.error)
			)
		then
			result.error = ApolloError.new({ clientErrors = diff.missing })
		end
	end

	if saveAsLastResult then
		self:updateLastResult(result)
	end

	return result
end

function ObservableQuery:isDifferentFromLastResult(result): boolean
	return not equal(self.lastResultSnapshot, result)
end

function ObservableQuery:getLastResult()
	return self.lastResult
end

function ObservableQuery:getLastError()
	return self.lastError
end

function ObservableQuery:resetLastResults()
	self.lastResult = nil
	self.lastResultSnapshot = nil
	self.lastError = nil
	self.isTornDown = false
end

function ObservableQuery:resetQueryStoreErrors()
	self.queryManager:resetErrors(self.queryId)
end

function ObservableQuery:refetch(variables)
	local reobserveOptions = { pollInterval = 0 }

	local fetchPolicy = self.options.fetchPolicy
	if fetchPolicy == "no-cache" then
		reobserveOptions.fetchPolicy = "no-cache"
	elseif fetchPolicy ~= "cache-and-network" then
		reobserveOptions.fetchPolicy = "network-only"
	end

	if Boolean.toJSBoolean(variables) and not equal(self.options.variables, variables) then
		self.options.variables = Object.assign({}, self.options.variables, variables)
		reobserveOptions.variables = self.options.variables
	end

	self.queryInfo:resetLastWrite()
	return self:reobserve(reobserveOptions, NetworkStatus.refetch)
end

function ObservableQuery:fetchMore(fetchMoreOptions)
	local combinedOptions = Object.assign(
		{},
		if Boolean.toJSBoolean(fetchMoreOptions.query) then fetchMoreOptions else Object.assign({}, self.options, fetchMoreOptions, {
			variables = Object.assign(
				{},
				self.options.variables,
				fetchMoreOptions.variables
			),
		}),
		{ fetchPolicy = "no-cache" }
	)
	local qid = self.queryManager:generateQueryId()

	if Boolean.toJSBoolean(combinedOptions.notifyOnNetworkStatusChange) then
		self.queryInfo.networkStatus = NetworkStatus.fetchMore
		self:observe()
	end

	return self.queryManager:fetchQuery(qid, combinedOptions, NetworkStatus.fetchMore)
		:andThen(function(fetchMoreResult)
			local data = fetchMoreResult.data
			local updateQuery = fetchMoreOptions.updateQuery

			if Boolean.toJSBoolean(updateQuery) then
				if
					_G.__DEV__
					and (not warnedAboutUpdateQuery or not _G.__WARNED_ABOUT_OBSERVABLE_QUERY_UPDATE_QUERY__)
				then
					invariant.warn([[
The updateQuery callback for fetchMore is deprecated, and will be removed
in the next major version of Apollo Client.

Please convert updateQuery functions to field policies with appropriate
read and merge functions, or use/adapt a helper function (such as
concatPagination, offsetLimitPagination, or relayStylePagination) from
@apollo/client/utilities.

The field policy system handles pagination more effectively than a
hand-written updateQuery function, and you only need to define the policy
once, rather than every time you call fetchMore.]])

					warnedAboutUpdateQuery = true
					_G.__WARNED_ABOUT_OBSERVABLE_QUERY_UPDATE_QUERY__ = warnedAboutUpdateQuery
				end

				self:updateQuery(function(previous)
					return updateQuery(fetchMoreOptions, previous, {
						fetchMoreResult = data,
						variables = combinedOptions.variables,
					})
				end)
			else
				self.queryManager.cache:writeQuery({
					query = combinedOptions.query,
					variables = combinedOptions.variables,
					data = data,
				})
			end
			return fetchMoreResult
		end)
		:andThen(function(result)
			self.queryManager:stopQuery(qid)
			self:reobserve()
			return result
		end)
		:catch(function(err)
			self.queryManager:stopQuery(qid)
			self:reobserve()
			error(err)
		end)
end

function ObservableQuery:subscribeToMore(options)
	local subscription = self.queryManager:startGraphQLSubscription({
		query = options.document,
		variables = options.variables,
		context = options.context,
	}):subscribe({
		next = function(_self, subscriptionData)
			local updateQuery = options.updateQuery
			if Boolean.toJSBoolean(updateQuery) then
				self:updateQuery(function(previous, ref)
					local variables = ref.variables
					return updateQuery(previous, { subscriptionData = subscriptionData, variables = variables })
				end)
			end
		end,
		error = function(_self, err)
			if Boolean.toJSBoolean(options.onError) then
				options:onError(err)
				return
			end
			invariant.error("Unhandled GraphQL subscription error", err)
		end,
	})

	self.subscriptions:add(subscription)

	return function()
		if Boolean.toJSBoolean(self.subscriptions:delete(subscription)) then
			subscription:unsubscribe()
		end
	end
end

function ObservableQuery:setOptions(newOptions)
	return self:reobserve(newOptions)
end

function ObservableQuery:setVariables(variables)
	if equal(self.variables, variables) then
		if Boolean.toJSBoolean(self.observers.size) then
			return self:result()
		end
		return Promise.resolve()
	end

	self.options.variables = variables

	if not Boolean.toJSBoolean(self.observers.size) then
		return Promise.resolve()
	end

	return self:reobserve({
		fetchPolicy = self.initialFetchPolicy,
		variables = variables,
	}, NetworkStatus.setVariables)
end

function ObservableQuery:updateQuery(mapFn)
	local queryManager = self.queryManager

	local result = queryManager.cache:diff({
		query = self.options.query,
		variables = self.variables,
		previousResult = Boolean.toJSBoolean(self.lastResult) and self.lastResult.data or nil,
		returnPartialData = true,
		optimistic = false,
	}).result

	local newResult = mapFn(result, { variables = self.variables })

	if Boolean.toJSBoolean(newResult) then
		queryManager.cache:writeQuery({
			query = self.options.query,
			data = newResult,
			variables = self.variables,
		})

		queryManager:broadcastQueries()
	end
end

function ObservableQuery:startPolling(pollInterval: number)
	self.options.pollInterval = pollInterval
	self:updatePolling()
end

function ObservableQuery:stopPolling()
	self.options.pollInterval = 0
	self:updatePolling()
end

function ObservableQuery:fetch(options, newNetworkStatus)
	self.queryManager:setObservableQuery(self)
	return self.queryManager:fetchQueryObservable(self.queryId, options, newNetworkStatus)
end

function ObservableQuery:updatePolling()
	local poll

	if Boolean.toJSBoolean(self.queryManager.ssrMode) then
		return
	end

	local pollingInfo = self.pollingInfo
	local pollInterval = self.options.pollInterval

	if not Boolean.toJSBoolean(pollInterval) then
		if Boolean.toJSBoolean(pollingInfo) then
			clearTimeout(pollingInfo.timeout)
			self.pollingInfo = nil
		end
		return
	end

	if Boolean.toJSBoolean(pollingInfo) and pollingInfo.interval == pollInterval then
		return
	end

	invariant(pollInterval, "Attempted to start a polling query without a polling interval.")

	local info = Boolean.toJSBoolean(pollingInfo) and pollingInfo
	if not info then
		self.pollingInfo = {}
		info = self.pollingInfo
	end
	info.interval = pollInterval

	local function maybeFetch()
		if Boolean.toJSBoolean(self.pollingInfo) then
			if isNetworkRequestInFlight(self.queryInfo.networkStatus) then
				poll()
			else
				self:reobserve({ fetchPolicy = "network-only" }, NetworkStatus.poll):andThen(poll, poll)
			end
		end
	end

	function poll()
		local info = self.pollingInfo
		if Boolean.toJSBoolean(info) then
			if info.timeout then
				clearTimeout(info.timeout)
			end
			info.timeout = setTimeout(maybeFetch, info.interval)
		end
	end

	poll()
end

function ObservableQuery:updateLastResult(newResult)
	local previousResult = self.lastResult
	self.lastResult = newResult

	if Boolean.toJSBoolean(self.queryManager.assumeImmutableResults) then
		self.lastResultSnapshot = newResult
	else
		self.lastResultSnapshot = cloneDeep(newResult)
	end

	if not isNonEmptyArray(newResult.errors) then
		self.lastError = nil
	end
	return previousResult
end

function ObservableQuery:reobserve(newOptions, newNetworkStatus)
	self.isTornDown = false

	local useDisposableConcast = newNetworkStatus == NetworkStatus.refetch
		or newNetworkStatus == NetworkStatus.fetchMore
		or newNetworkStatus == NetworkStatus.poll

	local oldVariables = self.options.variables

	local options
	if useDisposableConcast then
		options = compact(self.options, newOptions)
	else
		options = Object.assign(self.options, compact(newOptions))
	end

	if not useDisposableConcast then
		self:updatePolling()

		if
			newOptions ~= nil
			and Boolean.toJSBoolean(newOptions.variables)
			and not Boolean.toJSBoolean(newOptions.fetchPolicy)
			and not equal(newOptions.variables, oldVariables)
		then
			options.fetchPolicy = self.initialFetchPolicy
			if newNetworkStatus == nil then
				newNetworkStatus = NetworkStatus.setVariables
			end
		end
	end

	local concast = self:fetch(options, newNetworkStatus)

	if not useDisposableConcast then
		if self.concast then
			self.concast:removeObserver(self.observer, true)
		end

		self.concast = concast
	end

	concast:addObserver(self.observer)

	return concast.promise
end

function ObservableQuery:observe()
	self.observer:next(self:getCurrentResult(false))
end

function ObservableQuery:hasObservers(): boolean
	return self.observers.size > 0
end

function ObservableQuery:tearDownQuery()
	if Boolean.toJSBoolean(self.isTornDown) then
		return
	end
	if Boolean.toJSBoolean(self.concast) then
		self.concast:removeObserver(self.observer)
		self.concast = nil
	end

	self:stopPolling()

	self.subscriptions:forEach(function(object)
		return object:unsubscribe()
	end)
	self.subscriptions:clear()
	self.queryManager:stopQuery(self.queryId)
	self.observers:clear()
	self.isTornDown = true
end

fixObservableSubclass(ObservableQuery)

exports.ObservableQuery = ObservableQuery

function defaultSubscriptionObserverErrorCallback(_self, error_)
	invariant.error("Unhandled error", error_.message, error_.stack)
end

function exports.applyNextFetchPolicy(options)
	local fetchPolicy = options.fetchPolicy == nil and "cache-first" or options.fetchPolicy

	local nextFetchPolicy = options.nextFetchPolicy

	if Boolean.toJSBoolean(nextFetchPolicy) then
		if isCallable(nextFetchPolicy) then
			options.fetchPolicy = nextFetchPolicy(options, fetchPolicy)
		else
			options.fetchPolicy = nextFetchPolicy
		end
	end
end

return exports