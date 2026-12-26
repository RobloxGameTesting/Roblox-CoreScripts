-- 25 of 28 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: getExecuteSsrResult, getExecuteResult, the main chunk

local QueryData2 = {}
local Package = script.Parent.Parent.Parent
local parent = Package.Parent
local Promise = require(parent.Promise)
local LuauPolyfill = require(parent.LuauPolyfill)
local Boolean, Object = LuauPolyfill.Boolean, LuauPolyfill.Object

local hasOwnProperty = require(Package.luaUtils.hasOwnProperty)

local equal = require(Package.jsutils.equal)

local errors = require(Package.errors)
local ApolloError = errors.ApolloError

local core = require(script.Parent.Parent.Parent.core)

local NetworkStatus = core.NetworkStatus

local utilities = require(Package.utilities)

local DocumentType = require(script.Parent.Parent.parser).DocumentType
local types = require(script.Parent.Parent.types.types)

local OperationData2 = require(script.Parent.OperationData)
local OperationData = OperationData2.OperationData

local QueryData = setmetatable({}, { __index = OperationData })
QueryData.__index = QueryData

function QueryData.new(ref)
	local options, context, onNewData = ref.options, ref.context, ref.onNewData
	local self = OperationData.new(options, context)
	self.runLazy = false
	self.previous = {}

	self.onNewData = onNewData

	function self.runLazyQuery(options)
		self:cleanup()
		self.runLazy = true
		self.lazyOptions = options
		self:onNewData()
	end

	function self.obsRefetch(_self, variables)
		if Boolean.toJSBoolean(self.currentObservable) then
			return self.currentObservable:refetch(variables)
		end
		return nil
	end

	function self.obsFetchMore(_self, fetchMoreOptions)
		return if self.currentObservable then self.currentObservable:fetchMore(fetchMoreOptions) else nil
	end

	function self.obsUpdateQuery(_self, mapFn)
		return if self.currentObservable then self.currentObservable:updateQuery(mapFn) else nil
	end

	function self.obsStartPolling(_self, pollInterval: number)
		return if self.currentObservable then self.currentObservable:startPolling(pollInterval) else nil
	end

	function self.obsStopPolling(_)
		return if self.currentObservable then self.currentObservable:stopPolling() else nil
	end

	function self.obsSubscribeToMore(options)
		return if self.currentObservable then self.currentObservable:subscribeToMore(options) else nil
	end

	return setmetatable(self, QueryData)
end

function QueryData:execute()
	self:refreshClient()
	local ref = self:getOptions()
	local skip, query = ref.skip, ref.query
	if skip or query ~= self.previous.query then
		self:removeQuerySubscription()
		self:removeObservable(not Boolean.toJSBoolean(skip))
		self.previous.query = query
	end
	self:updateObservableQuery()
	return self:getExecuteSsrResult() or self:getExecuteResult()
end

function QueryData:executeLazy()
	if not Boolean.toJSBoolean(self.runLazy) then
		return table.pack(self.runLazyQuery, {
			loading = false,
			networkStatus = NetworkStatus.ready,
			called = false,
			data = nil,
		})
	end
	return table.pack(self.runLazyQuery, self:execute())
end

function QueryData:fetchData()
	local options = self:getOptions()
	if Boolean.toJSBoolean(Boolean.toJSBoolean(options.skip) and options.skip or options.ssr == false) then
		return false
	end
	return Promise.new(function(resolve)
		return self:startQuerySubscription(resolve)
	end)
end

function QueryData:afterExecute(ref_)
	local ref = ref_ or {}
	local lazy = if ref.lazy then ref.lazy else false
	self.isMounted = true
	local options = self:getOptions()
	local ssrDisabled = options.ssr == false

	if
		Boolean.toJSBoolean(self.currentObservable)
		and not Boolean.toJSBoolean(ssrDisabled)
		and not Boolean.toJSBoolean(self:ssrInitiated())
	then
		self:startQuerySubscription()
	end
	if not Boolean.toJSBoolean(lazy) or Boolean.toJSBoolean(self.runLazy) then
		self:handleErrorOrCompleted()
	end
	self.previousOptions = options
	return function(...)
		return self:unmount(...)
	end
end

function QueryData:cleanup()
	self:removeQuerySubscription()
	self:removeObservable(true)
	self.previous.result = nil
end

function QueryData:getOptions()
	local super = getmetatable(getmetatable(self)).__index
	local options = super.getOptions(self)

	if Boolean.toJSBoolean(self.lazyOptions) then
		options.variables = Object.assign({}, options.variables, self.lazyOptions.variables)
		options.context = Object.assign({}, options.context, self.lazyOptions.context)
	end

	if Boolean.toJSBoolean(self.runLazy) then
		self.options.skip = nil
	end
	return options
end

function QueryData:ssrInitiated()
	if Boolean.toJSBoolean(self.context) then
		return self.context.renderPromises
	end
	return self.context
end

function QueryData:getExecuteSsrResult()
	local options = self:getOptions()
	local ssr, skip = options.ssr, options.skip

	local disableNetworkFetches = self:refreshClient().client.disableNetworkFetches
	local result = Object.assign({}, {
		loading = true,
		networkStatus = NetworkStatus.loading,
		called = true,
		data = nil,
		stale = false,
		client = self.client,
	}, self:observableQueryFields())

	if
		Boolean.toJSBoolean(ssr == false)
		and (Boolean.toJSBoolean(self:ssrInitiated()) or Boolean.toJSBoolean(disableNetworkFetches))
	then
		self.previous.result = result
		return result
	end
	if Boolean.toJSBoolean(self:ssrInitiated()) then
		local result2 = Boolean.toJSBoolean(self:getExecuteResult()) and self:getExecuteResult() or result
		if Boolean.toJSBoolean(result2.loading) and not Boolean.toJSBoolean(skip) then
			self.context.renderPromises:addQueryPromise(self, function()
				return nil
			end)
		end
		return result2
	end

	return nil
end

function QueryData:prepareObservableQueryOptions()
	local options = self:getOptions()
	self:verifyDocumentType(options.query, DocumentType.Query)
	local displayName = Boolean.toJSBoolean(options.displayName) and options.displayName or "Query"

	if
		Boolean.toJSBoolean(self:ssrInitiated())
		and (options.fetchPolicy == "network-only" or options.fetchPolicy == "cache-and-network")
	then
		options.fetchPolicy = "cache-first"
	end
	return Object.assign({}, options, { displayName = displayName, context = options.context })
end

function QueryData:initializeObservableQuery()
	if Boolean.toJSBoolean(self:ssrInitiated()) then
		self.currentObservable = self.context.renderPromises:getSSRObservable(self:getOptions())
	end
	if not Boolean.toJSBoolean(self.currentObservable) then
		local observableQueryOptions = self:prepareObservableQueryOptions()
		self.previous.observableQueryOptions = Object.assign({}, observableQueryOptions, { children = Object.None })
		self.currentObservable = self:refreshClient().client:watchQuery(Object.assign({}, observableQueryOptions))
		if Boolean.toJSBoolean(self:ssrInitiated()) then
			self.context.renderPromises:registerSSRObservable(self.currentObservable, observableQueryOptions)
		end
	end
end

function QueryData:updateObservableQuery()
	if not Boolean.toJSBoolean(self.currentObservable) then
		self:initializeObservableQuery()
		return
	end
	local newObservableQueryOptions = Object.assign(
		{},
		self:prepareObservableQueryOptions(),
		{ children = Object.None }
	)
	if Boolean.toJSBoolean(self:getOptions().skip) then
		self.previous.observableQueryOptions = newObservableQueryOptions
		return
	end
	if not equal(newObservableQueryOptions, self.previous.observableQueryOptions) then
		self.previous.observableQueryOptions = newObservableQueryOptions

		self.currentObservable:setOptions(newObservableQueryOptions)
			:catch(function() end)
	end
end

function QueryData:startQuerySubscription(onNewData)
	if onNewData == nil then
		onNewData = self.onNewData
	end
	if Boolean.toJSBoolean(self.currentSubscription) or Boolean.toJSBoolean(self:getOptions().skip) then
		return
	end
	local currentObservable = self.currentObservable
	local functions = {}
	function functions.next(_self, ref)
		local loading, networkStatus, data = ref.loading, ref.networkStatus, ref.data
		local previousResult = self.previous.result

		if
			Boolean.toJSBoolean(previousResult)
			and previousResult.loading == loading
			and previousResult.networkStatus == networkStatus
			and equal(previousResult.data, data)
		then
			return
		end

		onNewData(self)
	end
	function functions.error(_self, error_)
		self:resubscribeToQuery()
		if not hasOwnProperty(error_, "graphQLErrors") then
			error(error_)
		end
		local previousResult = self.previous.result

		if
			Boolean.toJSBoolean(previousResult) and Boolean.toJSBoolean(previousResult.loading)
			or not equal(error_, self.previous.error)
		then
			self.previous.error = error_
			onNewData(self)
		end
	end

	self.currentSubscription = currentObservable:subscribe(functions)
end

function QueryData:resubscribeToQuery()
	self:removeQuerySubscription()

	local currentObservable = self.currentObservable
	if Boolean.toJSBoolean(currentObservable) then
		local lastError = currentObservable:getLastError()
		local lastResult = currentObservable:getLastResult()
		currentObservable:resetLastResults()
		self:startQuerySubscription()
		Object.assign(currentObservable, { lastError = lastError, lastResult = lastResult })
	end
end

function QueryData:getExecuteResult()
	local executeResult = self:observableQueryFields()
	local options = self:getOptions()

	if Boolean.toJSBoolean(options.skip) then
		local assign = Object.assign
		local v = {}
		v.data = Object.None
		v.error = Object.None
		v.loading = false
		v.networkStatus = NetworkStatus.ready
		v.called = true
		executeResult = assign({}, executeResult, v)
	elseif Boolean.toJSBoolean(self.currentObservable) then
		local currentResult = self.currentObservable:getCurrentResult()

		local data = currentResult.data
		local loading = currentResult.loading
		local partial = currentResult.partial
		local networkStatus = currentResult.networkStatus
		local errors = currentResult.errors
		local err = currentResult.error

		if Boolean.toJSBoolean(errors) and #errors > 0 then
			err = ApolloError.new({ graphQLErrors = errors })
		end
		executeResult = Object.assign(
			{},
			executeResult,
			{ ["data"] = data, loading = loading, networkStatus = networkStatus, error = err, called = true }
		)
		if not Boolean.toJSBoolean(loading) then
			if Boolean.toJSBoolean(err) then
				Object.assign(executeResult, {
					data = (self.currentObservable:getLastResult() or {}).data,
				})
			else
				local options2 = self.currentObservable.options
				local fetchPolicy = options2.fetchPolicy
				local partialRefetch = options.partialRefetch

				if
					Boolean.toJSBoolean(partialRefetch)
					and Boolean.toJSBoolean(partial)
					and (not Boolean.toJSBoolean(data) or #Object.keys(data) == 0)
					and fetchPolicy ~= "cache-only"
				then
					Object.assign(executeResult, { loading = true, networkStatus = NetworkStatus.loading })
					executeResult:refetch()
					return executeResult
				end
			end
		end
	end
	executeResult.client = self.client

	self:setOptions(options, true)
	local previousData = self.previous.result
	if Boolean.toJSBoolean(previousData) and Boolean.toJSBoolean(previousData.loading) then
		self.previous.loading = previousData.loading
	else
		self.previous.loading = false
	end

	if Boolean.toJSBoolean(previousData) then
		executeResult.previousData = Boolean.toJSBoolean(previousData.data) and previousData.data
			or previousData.previousData
	else
		executeResult.previousData = previousData
	end
	self.previous.result = executeResult

	if Boolean.toJSBoolean(self.currentObservable) then
		self.currentObservable:resetQueryStoreErrors()
	end
	return executeResult
end

function QueryData:handleErrorOrCompleted()
	if not self.currentObservable or not self.previous.result then
		return
	end

	local ref = self.previous.result
	local data, loading, error_ = ref.data, ref.loading, ref.error
	if not Boolean.toJSBoolean(loading) then
		local refOptions = self:getOptions()

		local query = refOptions.query
		local variables = refOptions.variables
		local onCompleted = refOptions.onCompleted
		local onError = refOptions.onError
		local skip = refOptions.skip

		if
			Boolean.toJSBoolean(self.previousOptions)
			and not Boolean.toJSBoolean(self.previous.loading)
			and equal(self.previousOptions.query, query)
			and equal(self.previousOptions.variables, variables)
		then
			return
		end
		if Boolean.toJSBoolean(onCompleted) and not Boolean.toJSBoolean(error_) and not Boolean.toJSBoolean(skip) then
			onCompleted(data)
		elseif Boolean.toJSBoolean(onError) and Boolean.toJSBoolean(error_) then
			onError(error_)
		end
	end
end

function QueryData:removeQuerySubscription()
	if Boolean.toJSBoolean(self.currentSubscription) then
		self.currentSubscription:unsubscribe()
		self.currentSubscription = nil
	end
end

function QueryData:removeObservable(andDelete: boolean)
	if Boolean.toJSBoolean(self.currentObservable) then
		self.currentObservable.tearDownQuery(self.currentObservable)
		if Boolean.toJSBoolean(andDelete) then
			self.currentObservable = nil
		end
	end
end

function QueryData:observableQueryFields()
	local variables
	if Boolean.toJSBoolean(self.currentObservable) then
		variables = self.currentObservable.variables
	end

	return {
		variables = variables,
		refetch = self.obsRefetch,
		fetchMore = self.obsFetchMore,
		updateQuery = self.obsUpdateQuery,
		startPolling = self.obsStartPolling,
		stopPolling = self.obsStopPolling,
		subscribeToMore = self.obsSubscribeToMore,
	}
end

QueryData2.QueryData = QueryData
return QueryData2