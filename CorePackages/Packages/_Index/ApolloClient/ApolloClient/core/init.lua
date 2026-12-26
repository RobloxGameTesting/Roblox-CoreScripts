local Core = {}
local parent = script.Parent
local parent2 = parent.Parent

local LuauPolyfill = require(parent2.LuauPolyfill)
local Object = LuauPolyfill.Object

local DEV = require(parent.utilities).DEV

local ApolloClient = require(script.ApolloClient)

Core.ApolloClient = ApolloClient.ApolloClient

Core.mergeOptions = ApolloClient.mergeOptions

local ObservableQuery = require(script.ObservableQuery)
Core.applyNextFetchPolicy = ObservableQuery.applyNextFetchPolicy
Core.ObservableQuery = ObservableQuery.ObservableQuery

local watchQueryOptions = require(script.watchQueryOptions)

local networkStatus = require(script.networkStatus)
Core.NetworkStatus = networkStatus.NetworkStatus

local types = require(script.types)
Object.assign(Core, types)

local LocalState = require(script.LocalState)

local errors = require(script.Parent.errors)
Core.isApolloError = errors.isApolloError
Core.ApolloError = errors.ApolloError

local cache = require(script.Parent.cache)
Core.ApolloCache = cache.ApolloCache
Core.defaultDataIdFromObject = cache.defaultDataIdFromObject
Core.InMemoryCache = cache.InMemoryCache
Core.MissingFieldError = cache.MissingFieldError
Core.makeVar = cache.makeVar

Core.None = cache.None

local inmemoryTypes = require(script.Parent.cache.inmemory.types)
Object.assign(Core, inmemoryTypes)

local core = require(script.Parent.link.core)
Object.assign(Core, core)

local http = require(script.Parent.link.http)
Object.assign(Core, http)

local utils = require(script.Parent.link.utils)
Core.fromError = utils.fromError
Core.toPromise = utils.toPromise
Core.fromPromise = utils.fromPromise
Core.throwServerError = utils.throwServerError

local utilities = require(script.Parent.utilities)
Core.Observable = utilities.Observable

Core.isReference = utilities.isReference
Core.makeReference = utilities.makeReference
Core.NULL = utilities.NULL

local setVerbosity = require(parent.jsutils.invariant).setVerbosity
Core.setLogVerbosity = setVerbosity

setVerbosity(DEV and "log" or "silent")

local GraphQLTag = require(parent2.GraphQLTag)
Core.gql = GraphQLTag.default
Core.resetCaches = GraphQLTag.resetCaches
Core.disableFragmentWarnings = GraphQLTag.disableFragmentWarnings
Core.enableExperimentalFragmentVariables = GraphQLTag.enableExperimentalFragmentVariables
Core.disableExperimentalFragmentVariables = GraphQLTag.disableExperimentalFragmentVariables

return Core