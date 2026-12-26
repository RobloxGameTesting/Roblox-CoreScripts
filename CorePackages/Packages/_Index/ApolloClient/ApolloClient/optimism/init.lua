-- 9 of 10 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local parent = script.Parent
local parent2 = parent.Parent

local LuauPolyfill = require(parent2.LuauPolyfill)
local Array = LuauPolyfill.Array
local Set = LuauPolyfill.Set
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object

local Optimism = {}

local Trie = require(parent.wry.trie).Trie

local Cache = require(script.cache).Cache
local entry2 = require(script.entry)
local Entry = entry2.Entry

local parentEntrySlot = require(script.context).parentEntrySlot

local context = require(script.context)
Optimism.bindContext = context.bindContext
Optimism.noContext = context.noContext
Optimism.setTimeout = context.setTimeout

local dep = require(script.dep)
Optimism.dep = dep.dep

local function makeDefaultMakeCacheKeyFunction() -- 2 equivalent calls inferred from this helper
	local keyTrie = Trie.new(true)
	return function(_self, ...)
		local arguments = { ... }
		return keyTrie:lookupArray(arguments)
	end
end

local defaultMakeCacheKeyFunction = makeDefaultMakeCacheKeyFunction() -- inferred equivalent call

Optimism.defaultMakeCacheKey = defaultMakeCacheKeyFunction

Optimism.KeyTrie = Trie

local initTypes = require(script.initTypes)

local caches = Set.new()

function Optimism.wrap(originalFunction, options_, thisArg)
	local options = options_
	if options == nil then
		options = {}
	end

	local cache = Cache.new(Boolean.toJSBoolean(options.max) and options.max or 65536, function(object)
		return object:dispose()
	end)

	local keyArgs = options.keyArgs
	local makeCacheKey = Boolean.toJSBoolean(options.makeCacheKey) and options.makeCacheKey
		or makeDefaultMakeCacheKeyFunction() -- inferred equivalent call

	if thisArg ~= nil then
		local oldOriginalFunction = originalFunction
		originalFunction = function(...)
			return oldOriginalFunction(thisArg, ...)
		end
	end

	local optimistic = (setmetatable({}, {
		__call = function(_self, selfOrFirstArg, ...)
			local arguments = if thisArg ~= nil then { ... } else { selfOrFirstArg, ... }

			local key = makeCacheKey(
				nil,
				table.unpack((function()
					if keyArgs then
						return keyArgs(nil, table.unpack(arguments))
					end
					return arguments
				end)())
			)

			if key == nil then
				return originalFunction(table.unpack(arguments))
			end

			local entry = cache:get(key)
			if entry == nil then
				entry = Entry.new(originalFunction)
				cache:set(key, entry)
				entry.subscribe = options.subscribe

				function entry.forget()
					return cache:delete(key)
				end
			end

			local value = entry:recompute((Array.slice(arguments)))

			cache:set(key, entry)

			caches:add(cache)

			if not parentEntrySlot:hasValue() then
				caches:forEach(function(object)
					return object:clean()
				end)
				caches:clear()
			end

			return value
		end,

		__index = function(t, key)
			if key == "size" then
				return cache.map.size
			end
			return rawget(t, key)
		end,
		__newindex = function(t, key, value)
			if key == "size" then
				error("attempt to update a read-only table", 2)
			end
			rawset(t, key, value)
		end,
	}))

	local function asMethod(callback) -- 7 equivalent calls inferred from this helper
		return function(_, ...)
			return callback(...)
		end
	end

	local function dirtyKey(key) -- 1 equivalent call inferred from this helper
		local entry = cache:get(key)
		if Boolean.toJSBoolean(entry) then
			entry:setDirty()
		end
	end

	optimistic.dirtyKey = asMethod(dirtyKey) -- inferred equivalent call

	optimistic.dirty = asMethod(function(...) -- inferred equivalent call
		dirtyKey(makeCacheKey(nil, ...)) -- inferred equivalent call
	end)

	local function peekKey(key)
		local entry = cache:get(key)
		if Boolean.toJSBoolean(entry) then
			return entry:peek()
		end
	end

	optimistic.peekKey = asMethod(peekKey) -- inferred equivalent call

	optimistic.peek = asMethod(function(...) -- inferred equivalent call
		return peekKey(makeCacheKey(nil, ...))
	end)

	local function forgetKey(cacheKey)
		return cache:delete(cacheKey)
	end

	optimistic.forgetKey = asMethod(forgetKey) -- inferred equivalent call

	optimistic.forget = asMethod(function(...) -- inferred equivalent call
		return forgetKey(makeCacheKey(nil, ...))
	end)

	optimistic.makeCacheKey = makeCacheKey
	if Boolean.toJSBoolean(keyArgs) then
		optimistic.getKey = asMethod(function(...) -- inferred equivalent call
			return makeCacheKey(nil, table.unpack(keyArgs(...)))
		end)
	else
		optimistic.getKey = makeCacheKey
	end

	return Object.freeze(optimistic)
end

return Optimism