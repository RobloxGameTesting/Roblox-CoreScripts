local Cache = {}

local parent = script.Parent
local parent2 = parent.Parent
local LuauPolyfill = require(parent2.LuauPolyfill)
local Object = LuauPolyfill.Object

local invariant = require(parent.jsutils.invariant)
local invariant2 = invariant.invariant
local DEV = require(script.Parent.utilities).DEV
invariant2(typeof(DEV) == "boolean", DEV)
local cache = require(script.core.cache)

Cache.ApolloCache = cache.ApolloCache

local Cache2 = require(script.core.types.Cache)

local DataProxy = require(script.core.types.DataProxy)

local common = require(script.core.types.common)
Cache.MissingFieldError = common.MissingFieldError

local storeUtils = require(script.Parent.utilities.graphql.storeUtils)

Cache.isReference = storeUtils.isReference
Cache.makeReference = storeUtils.makeReference

local entityStore = require(script.inmemory.entityStore)

Cache.EntityStore = entityStore.EntityStore
Cache.fieldNameFromStoreName = require(script.inmemory.helpers).fieldNameFromStoreName

local inMemoryCache = require(script.inmemory.inMemoryCache)

Cache.InMemoryCache = inMemoryCache.InMemoryCache

local reactiveVars = require(script.inmemory.reactiveVars)

Cache.makeVar = reactiveVars.makeVar
Cache.cacheSlot = reactiveVars.cacheSlot

local policies = require(script.inmemory.policies)
Cache.defaultDataIdFromObject = policies.defaultDataIdFromObject

Cache.Policies = policies.Policies

Cache.None = policies.None

Cache.canonicalStringify = require(script.inmemory["object-canon"]).canonicalStringify

local types = require(script.inmemory.types)
Object.assign(Cache, types)

return Cache