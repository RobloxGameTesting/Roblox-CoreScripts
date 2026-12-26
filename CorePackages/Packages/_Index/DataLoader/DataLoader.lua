local parent = script.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Map = LuauPolyfill.Map
local instanceof = LuauPolyfill.instanceof
local setTimeout = LuauPolyfill.setTimeout

local Error = LuauPolyfill.Error
local LuauPolyfillError = LuauPolyfill.Error
local Promise = require(parent.Promise)

local DataLoader = {}

local getCurrentBatch
local getValidMaxBatchSize
local dispatchBatch
local failedDispatch
local resolveCacheHits
local getValidBatchScheduleFn
local getValidCacheKeyFn
local getValidCacheMap
local getValidName
local isArrayLike

local DataLoader2 = {}

DataLoader2.__index = DataLoader2

function DataLoader2.new(batchLoadFn, p)
	local self = setmetatable({}, DataLoader2)
	if typeof(batchLoadFn) ~= "function" then
		error(
			Error.new(
				"DataLoader must be constructed with a function which accepts "
					.. ("Array<key> and returns Promise<Array<value>>, but got: %s."):format(tostring(batchLoadFn))
			)
		)
	end
	self._batchLoadFn = batchLoadFn
	self._maxBatchSize = getValidMaxBatchSize(p)
	self._batchScheduleFn = getValidBatchScheduleFn(p)
	self._cacheKeyFn = getValidCacheKeyFn(p)
	self._cacheMap = getValidCacheMap(p)
	self._batch = nil
	self.name = getValidName(p)
	return self
end

function DataLoader2:load(key)
	if key == nil then
		error(
			Error.new(
				"The loader.load() function must be called with a value, " .. ("but got: %s."):format(tostring(key))
			)
		)
	end
	local currentBatch = getCurrentBatch(self)
	local cacheMap = self._cacheMap
	local cacheKeyFn = self._cacheKeyFn(key)

	if Boolean.toJSBoolean(cacheMap) then
		local result = cacheMap:get(cacheKeyFn)
		if Boolean.toJSBoolean(result) then
			local cacheHits = Boolean.toJSBoolean(currentBatch.cacheHits) and currentBatch.cacheHits
			if not cacheHits then
				currentBatch.cacheHits = {}
				cacheHits = currentBatch.cacheHits
			end
			return Promise.new(function(resolve)
				table.insert(cacheHits, function()
					resolve(result)
				end)
			end)
		end
	end

	table.insert(currentBatch.keys, key)
	local promise = Promise.new(function(resolve, reject)
		table.insert(currentBatch.callbacks, { resolve = resolve, reject = reject })
	end)

	if Boolean.toJSBoolean(cacheMap) then
		cacheMap:set(cacheKeyFn, promise)
	end
	return promise
end

function DataLoader2:loadMany(list)
	if not Boolean.toJSBoolean(isArrayLike(list)) then
		error(
			Error.new(
				"The loader.loadMany() function must be called with Array<key> "
					.. ("but got: %s."):format(tostring(list))
			)
		)
	end

	local list2 = {}

	local count = 0
	while count < #list do
		table.insert(
			list2,
			self:load(list[count + 1]):catch(function(err)
				return err
			end)
		)

		count += 1
	end

	return Promise.all(list2)
end

function DataLoader2:clear(p)
	local cacheMap = self._cacheMap
	if Boolean.toJSBoolean(cacheMap) then
		local cacheKeyFn = self._cacheKeyFn(p)
		cacheMap:delete(cacheKeyFn)
	end
	return self
end

function DataLoader2:clearAll()
	local cacheMap = self._cacheMap
	if Boolean.toJSBoolean(cacheMap) then
		cacheMap:clear()
	end
	return self
end

function DataLoader2:prime(p, err)
	local cacheMap = self._cacheMap
	if Boolean.toJSBoolean(cacheMap) then
		local cacheKeyFn = self._cacheKeyFn(p)

		if cacheMap:get(cacheKeyFn) == nil then
			local promise

			if instanceof(err, LuauPolyfillError) then
				promise = Promise.reject(err)

				promise:catch(function() end)
			else
				promise = Promise.resolve(err)
			end
			cacheMap:set(cacheKeyFn, promise)
		end
	end
	return self
end

local function fn(timeout)
	setTimeout(timeout)
end

function getCurrentBatch(state)
	local batch = state._batch
	if batch ~= nil and not Boolean.toJSBoolean(batch.hasDispatched) and #batch.keys < state._maxBatchSize then
		return batch
	end

	local batch2 = { hasDispatched = false, keys = {}, callbacks = {} }

	state._batch = batch2

	state._batchScheduleFn(function()
		dispatchBatch(state, batch2)
	end)
	return batch2
end

function dispatchBatch(state, batch)
	batch.hasDispatched = true

	if #batch.keys == 0 then
		resolveCacheHits(batch)
		return
	end

	local batchLoadFn

	local _, result, v = xpcall(function()
		batchLoadFn = state._batchLoadFn(batch.keys)
	end, function(err)
		return failedDispatch(
			state,
			batch,
			Error.new(
				"DataLoader must be constructed with a function which accepts "
					.. "Array<key> and returns Promise<Array<value>>, but the function "
					.. ("errored synchronously: %s."):format(tostring(err))
			)
		), true
	end)

	if v then
		return result
	end

	if not Boolean.toJSBoolean(batchLoadFn) or typeof(batchLoadFn.andThen) ~= "function" then
		return failedDispatch(
			state,
			batch,
			Error.new(
				"DataLoader must be constructed with a function which accepts "
					.. "Array<key> and returns Promise<Array<value>>, but the function did "
					.. ("not return a Promise: %s."):format(tostring(batchLoadFn))
			)
		)
	end

	batchLoadFn:andThen(function(list)
		if not Boolean.toJSBoolean(isArrayLike(list)) then
			error(
				Error.new(
					"DataLoader must be constructed with a function which accepts "
						.. "Array<key> and returns Promise<Array<value>>, but the function did "
						.. ("not return a Promise of an Array: %s."):format(table.concat(list, ","))
				)
			)
		end
		if #list ~= #batch.keys then
			error(
				Error.new(
					"DataLoader must be constructed with a function which accepts "
						.. "Array<key> and returns Promise<Array<value>>, but the function did "
						.. "not return a Promise of an Array of the same length as the Array "
						.. "of keys." .. ("\n\nKeys:\n%s"):format(table.concat(batch.keys, ","))
						.. ("\n\nValues:\n%s"):format(table.concat(list, ","))
				)
			)
		end

		resolveCacheHits(batch)

		local count = 0
		while count < #batch.callbacks do
			local item = list[count + 1]
			if instanceof(item, LuauPolyfillError) then
				batch.callbacks[count + 1].reject(item)
			else
				batch.callbacks[count + 1].resolve(item)
			end

			count += 1
		end
	end)
		:catch(function(err)
			failedDispatch(state, batch, err)
		end)
	return nil
end

function failedDispatch(object, batch, err)
	resolveCacheHits(batch)

	local count = 0
	while count < #batch.keys do
		object:clear(batch.keys[count + 1])
		batch.callbacks[count + 1].reject(err)

		count += 1
	end
end

function resolveCacheHits(p)
	if Boolean.toJSBoolean(p.cacheHits) then
		local count = 0
		while count < #p.cacheHits do
			p.cacheHits[count + 1]()

			count += 1
		end
	end
end

function getValidMaxBatchSize(p)
	local flag = not Boolean.toJSBoolean(p) or p.batch ~= false
	if not Boolean.toJSBoolean(flag) then
		return 1
	end
	local v = if Boolean.toJSBoolean(p) then p.maxBatchSize else p

	if v == nil then
		return math.huge
	end
	if typeof(v) ~= "number" or v < 1 then
		error(Error.new(("maxBatchSize must be a positive number: %s"):format(tostring(v))))
	end
	return v
end

function getValidBatchScheduleFn(p)
	local v = if Boolean.toJSBoolean(p) then p.batchScheduleFn else p

	if v == nil then
		return fn
	end
	if typeof(v) ~= "function" then
		error(Error.new(("batchScheduleFn must be a function: %s"):format(tostring(v))))
	end
	return v
end

function getValidCacheKeyFn(p)
	local v = if Boolean.toJSBoolean(p) then p.cacheKeyFn else p
	if v == nil then
		return function(p)
			return p
		end
	end
	if typeof(v) ~= "function" then
		error(Error.new(("cacheKeyFn must be a function: %s"):format(tostring(v))))
	end
	return v
end

function getValidCacheMap(p)
	local flag = not Boolean.toJSBoolean(p) or p.cache ~= false
	if not Boolean.toJSBoolean(flag) then
		return nil
	end
	local v = if Boolean.toJSBoolean(p) then p.cacheMap else p
	if v == nil then
		return Map.new()
	end
	if v ~= nil then
		local list = { "get", "set", "delete", "clear" }
		local filtered = Array.filter(list, function(item)
			return if Boolean.toJSBoolean(v) then typeof(v[tostring(item)]) ~= "function" else v
		end)
		if #filtered ~= 0 then
			error(Error.new("Custom cacheMap missing methods: " .. tostring(Array.join(filtered, ", "))))
		end
	end
	return v
end

function getValidName(p)
	if Boolean.toJSBoolean(if Boolean.toJSBoolean(p) then p.name else p) then
		return p.name
	end
	return nil
end

function isArrayLike(list): boolean
	return typeof(list) == "table" and (#list == 0 or #list > 0 and list[#list] ~= nil)
end

DataLoader.DataLoader = DataLoader2
return DataLoader