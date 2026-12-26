-- 23 of 23 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local exports = {}
local srcWorkspace = script.Parent.Parent
local rootWorkspace = srcWorkspace.Parent
local LuauPolyfill = require(rootWorkspace.LuauPolyfill)

local Boolean = LuauPolyfill.Boolean
local clearTimeout = LuauPolyfill.clearTimeout
local Map = LuauPolyfill.Map
local Object = LuauPolyfill.Object
local Set = LuauPolyfill.Set
local setTimeout = LuauPolyfill.setTimeout
local WeakMap = LuauPolyfill.WeakMap

local GraphQL = require(rootWorkspace.GraphQL)

local equal = require(srcWorkspace.jsutils.equal)

local cache2 = require(srcWorkspace.cache)

local watchQueryOptions_types = require(script.Parent.watchQueryOptions_types)

local ObservableQuery_types = require(script.Parent.ObservableQuery_types)

local core = require(script.Parent.Parent.link.core)

local utilitiesModule = require(script.Parent.Parent.utilities)

local isNonEmptyArray = utilitiesModule.isNonEmptyArray
local graphQLResultHasError = utilitiesModule.graphQLResultHasError
local canUseWeakMap = utilitiesModule.canUseWeakMap
local networkStatusModule = require(script.Parent.networkStatus)
local NetworkStatus = networkStatusModule.NetworkStatus

local isNetworkRequestInFlight = networkStatusModule.isNetworkRequestInFlight

local errors = require(script.Parent.Parent.errors)

local CacheWriteBehavior = {
	FORBID = 0,
	OVERWRITE = 1,
	MERGE = 2,
}
exports.CacheWriteBehavior = CacheWriteBehavior

local destructiveMethodCounts = if canUseWeakMap then WeakMap.new() else Map.new(nil)

local function wrapDestructiveCacheMethod(cache, methodName: string) -- 3 equivalent calls inferred from this helper
	local original = cache[methodName]
	if typeof(original) == "function" then
		cache[methodName] = function(...)
			destructiveMethodCounts:set(
				cache,
				(destructiveMethodCounts:get(cache) + 1) % 1000000000000000
			)
			return original(...)
		end
	end
end

local function cancelNotifyTimeout(info) -- 2 equivalent calls inferred from this helper
	if Boolean.toJSBoolean(info.notifyTimeout) then
		clearTimeout(info.notifyTimeout)
		info.notifyTimeout = nil
	end
end

local QueryInfo = {}
QueryInfo.__index = QueryInfo

function QueryInfo.new(cache)
	local self = {}
	self.listeners = Set.new()
	self.document = nil
	self.lastRequestId = 1
	self.subscriptions = Set.new()
	self.stopped = false
	self.cache = cache
	self.dirty = false
	self.observableQuery = nil

	if not destructiveMethodCounts:has(cache) then
		destructiveMethodCounts:set(cache, 0)
		wrapDestructiveCacheMethod(cache, "evict") -- inferred equivalent call
		wrapDestructiveCacheMethod(cache, "modify") -- inferred equivalent call
		wrapDestructiveCacheMethod(cache, "reset") -- inferred equivalent call
	end

	return setmetatable(self, QueryInfo)
end

function QueryInfo:init(query)
	local networkStatus = Boolean.toJSBoolean(query.networkStatus) and query.networkStatus or NetworkStatus.loading

	if
		Boolean.toJSBoolean(self.variables)
		and self.networkStatus ~= NetworkStatus.loading
		and not equal(self.variables, query.variables)
	then
		networkStatus = NetworkStatus.setVariables
	end
	if not equal(query.variables, self.variables) then
		self.lastDiff = nil
	end
	Object.assign(self, {
		document = query.document,
		variables = query.variables,
		networkError = Object.None,
		graphQLErrors = Boolean.toJSBoolean(self.graphQLErrors) and self.graphQLErrors or {},
		networkStatus = networkStatus,
	})

	if Boolean.toJSBoolean(query.observableQuery) then
		self:setObservableQuery(query.observableQuery)
	end

	if Boolean.toJSBoolean(query.lastRequestId) then
		self.lastRequestId = query.lastRequestId
	end
	return self
end

function QueryInfo:reset()
	cancelNotifyTimeout(self) -- inferred equivalent call
	self.lastDiff = nil
	self.dirty = false
end

function QueryInfo:getDiff(variables)
	if variables == nil then
		variables = self.variables
	end

	local options = self:getDiffOptions(variables)

	if Boolean.toJSBoolean(self.lastDiff) and equal(options, self.lastDiff.options) then
		return self.lastDiff.diff
	end

	self.variables = variables
	self:updateWatch(self.variables)

	local oq = self.observableQuery

	if Boolean.toJSBoolean(oq) and oq.options.fetchPolicy == "no-cache" then
		return { complete = false }
	end
	local diff = self.cache:diff(options)
	self:updateLastDiff(diff, options)
	return diff
end

function QueryInfo:updateLastDiff(diff, options)
	self.lastDiff = Boolean.toJSBoolean(diff) and {
		diff = diff,
		options = Boolean.toJSBoolean(options) and options or self:getDiffOptions(),
	} or nil
end

function QueryInfo:getDiffOptions(variables)
	if variables == nil then
		variables = self.variables
	end

	local oq = self.observableQuery

	return {
		query = self.document,
		variables = variables,
		returnPartialData = true,
		optimistic = true,
		canonizeResults = not Boolean.toJSBoolean(oq) or oq.options.canonizeResults ~= false,
	}
end

function QueryInfo:setDiff(diff)
	local oldDiff = if Boolean.toJSBoolean(self.lastDiff) then self.lastDiff.diff else self.lastDiff

	self:updateLastDiff(diff)

	local oldDiff_ = if Boolean.toJSBoolean(oldDiff) then oldDiff.result else oldDiff

	local diff_ = if Boolean.toJSBoolean(diff) then diff.result else diff

	if not self.dirty and not equal(oldDiff_, diff_) then
		self.dirty = true
		if not Boolean.toJSBoolean(self.notifyTimeout) then
			self.notifyTimeout = setTimeout(function()
				return self:notify()
			end, 0)
		end
	end
end

function QueryInfo:setObservableQuery(oq)
	if oq == self.observableQuery then
		return
	end

	if Boolean.toJSBoolean(self.oqListener) then
		self.listeners:delete(self.oqListener)
	end

	self.observableQuery = oq

	if Boolean.toJSBoolean(oq) and oq ~= nil then
		oq.queryInfo = self
		function self.oqListener()
			if Boolean.toJSBoolean(self:getDiff().fromOptimisticTransaction) then
				oq.observe(oq)
			else
				oq:reobserve()
			end
		end
		self.listeners:add(self.oqListener)
	else
		self.oqListener = nil
	end
end

function QueryInfo:notify()
	cancelNotifyTimeout(self) -- inferred equivalent call

	if self:shouldNotify() then
		self.listeners:forEach(function(callback)
			return callback(self)
		end)
	end
	self.dirty = false
end

function QueryInfo:shouldNotify(): boolean
	if not self.dirty or not Boolean.toJSBoolean(self.listeners.size) then
		return false
	end

	if isNetworkRequestInFlight(self.networkStatus) and Boolean.toJSBoolean(self.observableQuery) then
		local fetchPolicy = self.observableQuery.options.fetchPolicy
		if fetchPolicy ~= "cache-only" and fetchPolicy ~= "cache-and-network" then
			return false
		end
	end
	return true
end

function QueryInfo:stop()
	if not self.stopped then
		self.stopped = true

		self:reset()
		self:cancel()

		self.cancel = QueryInfo.cancel

		self.subscriptions:forEach(function(object)
			return object:unsubscribe()
		end)

		local oq = self.observableQuery

		if Boolean.toJSBoolean(oq) then
			oq:stopPolling()
		end
	end
end

function QueryInfo:cancel() end

function QueryInfo:updateWatch(variables)
	if variables == nil then
		variables = self.variables
	end

	local oq = self.observableQuery

	if Boolean.toJSBoolean(oq) and oq.options.fetchPolicy == "no-cache" then
		return
	end

	local watchOptions = Object.assign(
		{},
		self:getDiffOptions(variables),
		{
			watcher = self,
			callback = function(_, diff)
				return self:setDiff(diff)
			end,
		}
	)

	local watchOptions_ = Object.assign({}, watchOptions, { callback = Object.None })
	local lastWatch_ = Object.assign({}, self.lastWatch, { callback = Object.None })
	if not Boolean.toJSBoolean(self.lastWatch) or not equal(watchOptions_, lastWatch_) then
		self:cancel()
		self.lastWatch = watchOptions
		self.cancel = self.cache:watch(self.lastWatch)
	end
end

function QueryInfo:resetLastWrite()
	self.lastWrite = nil
end

function QueryInfo:shouldWrite(result, variables): boolean
	local lastWrite = self.lastWrite

	return not (Boolean.toJSBoolean(lastWrite) and lastWrite.dmCount == destructiveMethodCounts:get(self.cache) and equal(variables, lastWrite.variables) and equal(result.data, lastWrite.result.data))
end

local shouldWriteResult

function QueryInfo:markResult(result, options, cacheWriteBehavior: number)
	if isNonEmptyArray(result.errors) then
		self.graphQLErrors = result.errors
	else
		self.graphQLErrors = {}
	end

	self:reset()

	if options.fetchPolicy == "no-cache" then
		self:updateLastDiff({ result = result.data, complete = true }, self:getDiffOptions(options.variables))
	elseif cacheWriteBehavior ~= CacheWriteBehavior.FORBID then
		if shouldWriteResult(result, options.errorPolicy) then
			self.cache:performTransaction(function(cache)
				if self:shouldWrite(result, options.variables) then
					cache:writeQuery({
						query = self.document,
						data = result.data,
						variables = options.variables,
						overwrite = cacheWriteBehavior == CacheWriteBehavior.OVERWRITE,
					})
					self.lastWrite = {
						result = result,
						variables = options.variables,

						dmCount = destructiveMethodCounts:get(self.cache),
					}
				elseif Boolean.toJSBoolean(self.lastDiff) and Boolean.toJSBoolean(self.lastDiff.diff.complete) then
					result.data = self.lastDiff.diff.result
					return
				end

				local diffOptions = self:getDiffOptions(options.variables)
				local diff = cache:diff(diffOptions)

				if not self.stopped then
					self:updateWatch(options.variables)
				end

				self:updateLastDiff(diff, diffOptions)
				if Boolean.toJSBoolean(diff.complete) then
					result.data = diff.result
				end
			end)
		else
			self.lastWrite = nil
		end
	end
end

function QueryInfo:markReady()
	self.networkError = nil
	self.networkStatus = NetworkStatus.ready
	return self.networkStatus
end

function QueryInfo:markError(error_)
	self.networkStatus = NetworkStatus.error
	self.lastWrite = nil

	self:reset()

	if Boolean.toJSBoolean(error_.graphQLErrors) then
		self.graphQLErrors = error_.graphQLErrors
	end

	if Boolean.toJSBoolean(error_.networkError) then
		self.networkError = error_.networkError
	end

	return error_
end
exports.QueryInfo = QueryInfo

function shouldWriteResult(result, errorPolicy)
	if errorPolicy == nil then
		errorPolicy = "none"
	end
	local ignoreErrors = errorPolicy == "ignore" or errorPolicy == "all"
	local writeWithErrors = not graphQLResultHasError(result)

	if not writeWithErrors and ignoreErrors and Boolean.toJSBoolean(result.data) then
		writeWithErrors = true
	end
	return writeWithErrors
end
exports.shouldWriteResult = shouldWriteResult

return exports