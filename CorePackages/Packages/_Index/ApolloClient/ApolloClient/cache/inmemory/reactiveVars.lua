-- 6 of 7 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local ReactiveVars = {}
local optimism = require(Package.optimism)
local dep = optimism.dep

local context = require(Package.wry.context)
local Slot = context.Slot

local cache2 = require(script.Parent.Parent.core.cache)

local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Set = LuauPolyfill.Set
local WeakMap = LuauPolyfill.WeakMap

local broadcast

local cacheSlot = Slot.new()
ReactiveVars.cacheSlot = cacheSlot

local cacheInfoMap = WeakMap.new()

local function getCacheInfo(cache)
	local info = cacheInfoMap:get(cache)
	if not info then
		info = { vars = Set.new(), dep = dep() }

		cacheInfoMap:set(cache, info)
	end
	return info
end

function ReactiveVars.forgetCache(self)
	getCacheInfo(self).vars:forEach(function(object)
		return object:forgetCache(self)
	end)
end

function ReactiveVars.recallCache(cache)
	getCacheInfo(cache).vars:forEach(function(object)
		return object:attachCache(cache)
	end)
end

function ReactiveVars.makeVar(value)
	local caches = Set.new()
	local listeners = Set.new()
	local rv

	local attach

	rv = setmetatable({}, {
		__call = function(_self, ...)
			if select("#", ...) >= 1 then
				local arguments = { ... }
				local newValue = arguments[1]
				if value ~= newValue then
					value = newValue
					caches:forEach(function(cache)
						getCacheInfo(cache).dep:dirty(rv)

						broadcast(cache)
					end)

					local oldListeners = Array.from(listeners)
					listeners:clear()
					Array.forEach(oldListeners, function(oldListener)
						oldListener(value)
					end)
				end
			else
				local cache = cacheSlot:getValue()
				if cache then
					attach(cache)
					getCacheInfo(cache).dep(rv)
				end
			end

			return value
		end,
	})

	function rv:onNextChange(p)
		listeners:add(p)
		return function()
			listeners:delete(p)
		end
	end

	attach = function(cache)
		caches:add(cache)
		getCacheInfo(cache).vars:add(rv)
		return rv
	end
	function rv:attachCache(cache)
		return attach(cache)
	end

	function rv:forgetCache(p)
		return caches:delete(p)
	end

	return rv
end

function broadcast(cache)
	if cache.broadcastWatches ~= nil then
		cache:broadcastWatches()
	end
end

return ReactiveVars