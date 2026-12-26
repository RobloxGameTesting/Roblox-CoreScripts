-- 29 of 30 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local Map = LuauPolyfill.Map
local Object = LuauPolyfill.Object
local Set = LuauPolyfill.Set
local instanceof = LuauPolyfill.instanceof
local NULL = require(Package.utilities).NULL

local Promise = require(parent.Promise)

local InMemoryCache2 = {}

local GraphQL = require(parent.GraphQL)

local optimism = require(Package.optimism)

local wrap = optimism.wrap
local equal = require(Package.jsutils.equal)

local cache = require(script.Parent.Parent.core.cache)
local ApolloCache = cache.ApolloCache

local Cache = require(script.Parent.Parent.core.types.Cache)

local common = require(script.Parent.Parent.core.types.common)
local MissingFieldError = common.MissingFieldError

local utilities = require(script.Parent.Parent.Parent.utilities)
local addTypenameToDocument = utilities.addTypenameToDocument

local isReference = utilities.isReference
local types = require(script.Parent.types)

local readFromStore = require(script.Parent.readFromStore)
local StoreReader = readFromStore.StoreReader

local writeToStore = require(script.Parent.writeToStore)
local StoreWriter = writeToStore.StoreWriter

local entityStore = require(script.Parent.entityStore)

local EntityStore_Root = entityStore.EntityStore_Root
local supportsResultCaching = entityStore.supportsResultCaching
local reactiveVars = require(script.Parent.reactiveVars)
local makeVar = reactiveVars.makeVar
local forgetCache = reactiveVars.forgetCache
local recallCache = reactiveVars.recallCache
local policies = require(script.Parent.policies)
local defaultDataIdFromObject = policies.defaultDataIdFromObject

local Policies = policies.Policies

local hasOwn = require(script.Parent.helpers).hasOwn
local objectcanon = require(script.Parent["object-canon"])
local canonicalStringify = objectcanon.canonicalStringify

local defaultConfig = {
	dataIdFromObject = defaultDataIdFromObject,
	addTypename = true,
	resultCaching = true,
	typePolicies = {},
}

local InMemoryCache = setmetatable({}, { __index = ApolloCache })
InMemoryCache.__index = InMemoryCache
function InMemoryCache.new(config)
	local self = setmetatable(ApolloCache.new(), InMemoryCache)
	if config == nil then
		config = {}
	end

	self.watches = Set.new()

	self.typenameDocumentCache = Map.new(nil)
	self.makeVar = makeVar
	self.txCount = 0

	self.config = Object.assign({}, defaultConfig, config)

	self.addTypename = self.config.addTypename

	self.policies = Policies.new({
		cache = self,
		dataIdFromObject = self.config.dataIdFromObject,
		possibleTypes = self.config.possibleTypes,
		typePolicies = self.config.typePolicies,
	})

	self:init()

	return self
end

function InMemoryCache:init()
	self.data = EntityStore_Root.new({
		policies = self.policies,
		resultCaching = self.config.resultCaching,
	})
	local rootStore = self.data

	self.optimisticData = rootStore.stump

	self:resetResultCache()
end

function InMemoryCache:resetResultCache(resetResultIdentities: boolean?)
	local previousReader = self.storeReader

	self.storeReader = StoreReader.new({
		cache = self,
		addTypename = self.addTypename,
		resultCacheMaxSize = self.config.resultCacheMaxSize,

		canon = if resetResultIdentities then nil elseif previousReader then previousReader.canon else nil,
	})

	self.storeWriter = StoreWriter.new(self, self.storeReader)

	self.maybeBroadcastWatch = wrap(
		function(_, object, options)
			return self:broadcastWatch(object, options)
		end,
		{
			max = self.config.resultCacheMaxSize,
			makeCacheKey = function(_self, node)
				local store = if node.optimistic then self.optimisticData else self.data

				if supportsResultCaching(store) then
					local optimistic, rootId, variables = node.optimistic, node.rootId, node.variables
					return store:makeCacheKey(
						node.query,
						node.callback,
						canonicalStringify({
							optimistic = optimistic,
							rootId = rootId,
							variables = variables,
						})
					)
				end
			end,
		},
		self
	)

	Set.new({ self.data.group, self.optimisticData.group }):forEach(function(object)
		return object:resetCaching()
	end)
end

function InMemoryCache:restore(data)
	self:init()

	if data then
		self.data:replace(data)
	end
	return self
end

function InMemoryCache:extract(optimistic: boolean?)
	if optimistic == nil then
		optimistic = false
	end

	if optimistic then
		return self.optimisticData:extract()
	end
	return self.data:extract()
end

function InMemoryCache:read(options)
	local returnPartialData = options.returnPartialData ~= nil and options.returnPartialData

	local ok, result = pcall(function()
		local ref = self.storeReader:diffQueryAgainstStore(Object.assign({}, options, {
			store = options.optimistic and self.optimisticData or self.data,
			config = self.config,
			returnPartialData = returnPartialData,
		})).result

		return ref or NULL
	end)

	if not ok then
		if instanceof(result, MissingFieldError) then
			return NULL
		end

		error(result)
	end
	return result
end

function InMemoryCache:write(options)
	local ok, result = pcall(function()
		self.txCount += 1
		return self.storeWriter:writeToStore(self.data, options)
	end)

	self.txCount -= 1

	if self.txCount == 0 and options.broadcast ~= false then
		self:broadcastWatches()
	end

	if not ok then
		error(result)
	end
	return result
end

function InMemoryCache:modify(options)
	if hasOwn(options, "id") and not options.id then
		return false
	end

	local store = if options.optimistic then self.optimisticData else self.data

	local ok, result = pcall(function()
		self.txCount += 1

		return store:modify(options.id or "ROOT_QUERY", options.fields)
	end)

	self.txCount -= 1

	if self.txCount == 0 and options.broadcast ~= false then
		self:broadcastWatches()
	end

	if not ok then
		error(result)
	end
	return result
end

function InMemoryCache:diff(options)
	return self.storeReader:diffQueryAgainstStore(Object.assign({}, options, {
		store = options.optimistic and self.optimisticData or self.data,

		rootId = options.id or "ROOT_QUERY",

		config = self.config,
	}))
end

function InMemoryCache:watch(watch)
	if self.watches.size == 0 then
		recallCache(self)
	end

	self.watches:add(watch)
	if watch.immediate then
		self:maybeBroadcastWatch(watch)
	end
	return function()
		if self.watches:delete(watch) and self.watches.size == 0 then
			forgetCache(self)
		end

		self.maybeBroadcastWatch:forget(watch)
	end
end

function InMemoryCache:gc(options)
	canonicalStringify:reset()
	local ids = self.optimisticData:gc()

	if options and self.txCount == 0 then
		if options.resetResultCache then
			self:resetResultCache(options.resetResultIdentities)
		elseif options.resetResultIdentities then
			self.storeReader:resetCanon()
		end
	end
	return ids
end

function InMemoryCache:retain(rootId: string, optimistic: boolean?)
	if optimistic then
		return self.optimisticData:retain(rootId)
	end
	return self.data:retain(rootId)
end

function InMemoryCache:release(rootId: string, optimistic: boolean?)
	if optimistic then
		return self.optimisticData:release(rootId)
	end
	return self.data:release(rootId)
end

function InMemoryCache:identify(object)
	if isReference(object) then
		return object.__ref
	end
	return self.policies:identify(object)[1]
end

function InMemoryCache:evict(options)
	if not options.id then
		if hasOwn(options, "id") then
			return false
		end

		options = Object.assign(table.clone(options), { id = "ROOT_QUERY" })
	end

	local ok, result = pcall(function()
		self.txCount += 1
		return self.optimisticData:evict(options)
	end)

	self.txCount -= 1

	if self.txCount == 0 and options.broadcast ~= false then
		self:broadcastWatches()
	end

	if not ok then
		error(result)
	end
	return result
end

function InMemoryCache:reset()
	self:init()
	self:broadcastWatches()
	canonicalStringify:reset()
	return Promise.delay(0)
end

function InMemoryCache:removeOptimistic(idToRemove: string)
	local newOptimisticData = self.optimisticData:removeLayer(idToRemove)
	if newOptimisticData ~= self.optimisticData then
		self.optimisticData = newOptimisticData
		self:broadcastWatches()
	end
end

function InMemoryCache:batch(options)
	local optimistic = options.optimistic == nil or options.optimistic
	local removeOptimistic, onWatchUpdated = options.removeOptimistic, options.onWatchUpdated

	local function perform(layer)
		local data = self.data
		local optimisticData = self.optimisticData
		self.txCount += 1
		if layer then
			self.optimisticData = layer
			self.data = self.optimisticData
		end

		local ok, result = pcall(options.update, options, self)

		self.txCount -= 1
		self.data = data
		self.optimisticData = optimisticData

		if not ok then
			error(result)
		end
	end

	local alreadyDirty = Set.new()

	if onWatchUpdated and self.txCount == 0 then
		self:broadcastWatches(Object.assign(table.clone(options), {
			onWatchUpdated = function(_, p): boolean
				alreadyDirty:add(p)
				return false
			end,
		}))
	end

	if typeof(optimistic) == "string" then
		self.optimisticData = self.optimisticData:addLayer(optimistic, perform)
	elseif optimistic == false then
		perform(self.data)
	else
		perform()
	end

	if typeof(removeOptimistic) == "string" then
		self.optimisticData = self.optimisticData:removeLayer(removeOptimistic)
	end

	if onWatchUpdated and alreadyDirty.size > 0 then
		self:broadcastWatches(Object.assign(table.clone(options), {
			onWatchUpdated = function(self, watch, diff)
				local result = onWatchUpdated(self, watch, diff)
				if result ~= false then
					alreadyDirty:delete(watch)
				end

				return result
			end,
		}))

		if alreadyDirty.size > 0 then
			alreadyDirty:forEach(function(p)
				return self.maybeBroadcastWatch:dirty(p)
			end)
		end
	else
		self:broadcastWatches(options)
	end
end

function InMemoryCache:performTransaction(update, optimisticId)
	return self:batch({
		update = function(_, ...)
			return update(...)
		end,

		optimistic = optimisticId or optimisticId ~= NULL,
	})
end

function InMemoryCache:transformDocument(document)
	if self.addTypename then
		local result = self.typenameDocumentCache:get(document)
		if not result then
			result = addTypenameToDocument(document)
			self.typenameDocumentCache:set(document, result)

			self.typenameDocumentCache:set(result, result)
		end
		return result
	end
	return document
end

function InMemoryCache:broadcastWatches(options)
	if self.txCount == 0 then
		self.watches:forEach(function(p)
			return self:maybeBroadcastWatch(p, options)
		end)
	end
end

function InMemoryCache:broadcastWatch(node, options)
	local lastDiff = node.lastDiff
	local diff = self:diff({ query = node.query, variables = node.variables, optimistic = node.optimistic })
	if options then
		if node.optimistic and typeof(options.optimistic) == "string" then
			diff.fromOptimisticTransaction = true
		end

		local onWatchUpdated = options.onWatchUpdated
		if onWatchUpdated and onWatchUpdated(self, node, diff, lastDiff) == false then
			return
		end
	end

	if not lastDiff or not equal(lastDiff.result, diff.result) then
		node.lastDiff = diff
		node:callback(node.lastDiff, lastDiff)
	end
end

InMemoryCache2.InMemoryCache = InMemoryCache

return InMemoryCache2