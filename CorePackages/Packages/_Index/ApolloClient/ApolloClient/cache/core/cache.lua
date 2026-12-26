-- 6 of 7 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local LuauPolyfill = require(parent2.LuauPolyfill)
local Object = LuauPolyfill.Object
local Boolean = LuauPolyfill.Boolean

local Cache = {}

local GraphQL = require(parent2.GraphQL)

local wrap = require(parent.optimism).wrap
local utilities = require(script.Parent.Parent.Parent.utilities)

local getFragmentQueryDocument = utilities.getFragmentQueryDocument
local DataProxy = require(script.Parent.types.DataProxy)

local Cache2 = require(script.Parent.types.Cache)

local ApolloCache = {}
ApolloCache.__index = ApolloCache
function ApolloCache.new()
	local self = setmetatable({}, ApolloCache)

	self.getFragmentDoc = wrap(getFragmentQueryDocument)

	return self
end

function ApolloCache:read(_)
	error("not implemented abstract method")
end
function ApolloCache:write(_)
	error("not implemented abstract method")
end
function ApolloCache:diff(_)
	error("not implemented abstract method")
end
function ApolloCache:watch(_)
	error("not implemented abstract method")
end
function ApolloCache:reset()
	error("not implemented abstract method")
end

function ApolloCache:evict(_)
	error("not implemented abstract method")
end

function ApolloCache:restore(_)
	error("not implemented abstract method")
end

function ApolloCache:extract(_: boolean?)
	error("not implemented abstract method")
end

function ApolloCache:removeOptimistic(_: string)
	error("not implemented abstract method")
end

function ApolloCache:batch(options)
	local optimisticId
	if typeof(options.optimistic) == "string" then
		optimisticId = options.optimistic
	elseif options.optimistic == false then
		optimisticId = nil
	end

	self:performTransaction(options.update, optimisticId)
end

function ApolloCache:performTransaction(_, _: string?)
	error("not implemented abstract method")
end

function ApolloCache:recordOptimisticTransaction(callback, p: string)
	self:performTransaction(callback, p)
end

function ApolloCache:transformDocument(p)
	return p
end

function ApolloCache:identify(_) end

function ApolloCache:gc()
	return {}
end

function ApolloCache:modify(_): boolean
	return false
end

function ApolloCache:transformForLink(p)
	return p
end

function ApolloCache:readQuery(options, optimistic: boolean?)
	if optimistic == nil then
		optimistic = not not options.optimistic
	end

	return self:read(Object.assign(table.clone(options), {
		rootId = Boolean.toJSBoolean(options.id) and options.id or "ROOT_QUERY",

		optimistic = optimistic,
	}))
end

function ApolloCache:readFragment(options, optimistic: boolean?)
	if optimistic == nil then
		optimistic = not not options.optimistic
	end

	return self:read(Object.assign({}, options, {
		query = self.getFragmentDoc(options.fragment, options.fragmentName),

		rootId = options.id,
		optimistic = optimistic,
	}))
end

function ApolloCache:writeQuery(ref)
	local id = ref.id
	local data = ref.data
	local options = Object.assign(table.clone(ref), { id = Object.None, data = Object.None })

	return self:write(Object.assign(options, { dataId = id or "ROOT_QUERY", result = data }))
end

function ApolloCache:writeFragment(ref)
	local id = ref.id
	local data = ref.data
	local fragment = ref.fragment
	local fragmentName = ref.fragmentName
	local options = Object.assign(
		table.clone(ref),
		{ id = Object.None, data = Object.None, fragment = Object.None, fragmentName = Object.None }
	)

	return self:write(
		Object.assign(options, { query = self.getFragmentDoc(fragment, fragmentName), dataId = id, result = data })
	)
end

Cache.ApolloCache = ApolloCache

return Cache