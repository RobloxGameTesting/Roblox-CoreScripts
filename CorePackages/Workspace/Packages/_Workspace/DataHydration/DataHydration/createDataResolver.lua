local Players = game:GetService("Players")
local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local DataHydrationUtils = require(DataHydration.DataHydrationUtils)
local getLocalPlayerUserId = DataHydrationUtils.getLocalPlayerUserId
local observeLocalPlayerUserId = DataHydrationUtils.observeLocalPlayerUserId
local createRequestQueue = require(DataHydration.createRequestQueue)
local createMutationLayer = require(DataHydration.createMutationLayer)
local Promise = require(parent.Promise)
local Signals = require(parent.Signals)
local FFlagDataHydrationAccountReset = require(parent.SharedFlags).FFlagDataHydrationAccountReset
local FFlagSduiReleaseSearchResultsPageState = require(parent.SharedFlags).FFlagSduiReleaseSearchResultsPageState
local FFlagBuildExperienceMonetizationMultiKind = require(DataHydration.Flags.FFlagBuildExperienceMonetizationMultiKind)
local FFlagDataHydrationAccountResetGeneration = require(DataHydration.Flags.FFlagDataHydrationAccountResetGeneration)
local v = FFlagBuildExperienceMonetizationMultiKind or FFlagDataHydrationAccountResetGeneration

local defineFastInt = game:DefineFastInt("LuaAppDataHydrationDefaultBatchSize", 50)
local defineFastInt2 = game:DefineFastInt("LuaAppDataHydrationQueueProcessDelaySec", 1)

local defineFastInt3 = game:DefineFastInt("LuaAppDataHydrationDefaultRequestTimeoutSec", 30)

local function createDataResolver(data)
	local v2 = data.supportsMultiGet == nil or data.supportsMultiGet
	local requestBatchSize = data.requestBatchSize or defineFastInt
	if not v2 and not data.requestBatchSize then
		requestBatchSize = 1
	end
	local queueProcessDelaySec = data.queueProcessDelaySec or defineFastInt2
	if not v2 and not data.queueProcessDelaySec then
		queueProcessDelaySec = 0
	end
	local requestTimeoutSec = data.requestTimeoutSec or defineFastInt3
	local cache = data.cache
	local requestQueue = createRequestQueue()

	local set = {}

	local counts = {}
	local thread
	local localPlayerUserId = getLocalPlayerUserId()
	local signal
	local fn
	local signal2
	local fn2
	if FFlagDataHydrationAccountReset then
		signal, fn = Signals.createSignal(0)
	end
	if v then
		signal2, fn2 = Signals.createSignal(0)
	end

	local mutationLayer
	if data.supportsMutations then
		mutationLayer = createMutationLayer()
	end

	local function FORCE_FETCH(): boolean
		return true
	end

	local function logError(message) -- 1 equivalent call inferred from this helper
		if data.logError then
			data.logError(message)
		end
	end

	local function isCurrentRequest(a: number?, b: number?): boolean -- 2 equivalent calls inferred from this helper
		return b == signal(false) and a == getLocalPlayerUserId()
	end

	local function snapshotEpochs(items) -- 1 equivalent call inferred from this helper
		local result = {}
		for _, item in items do
			result[item] = counts[item] or 0
		end
		return result
	end

	local function filterCurrentIds(items, dict)
		local result = {}
		for _, item in items do
			if dict[item] == (counts[item] or 0) then
				table.insert(result, item)
			end
		end
		return result
	end

	local function handleFailure(p: string, items, currentLocalPlayerUserId: number?, p2: number?, p3)
		if FFlagDataHydrationAccountReset then
			if not isCurrentRequest(currentLocalPlayerUserId, p2) then -- inferred equivalent call
				return
			end
		elseif currentLocalPlayerUserId ~= localPlayerUserId then
			return
		end

		local filteredCurrentIds = filterCurrentIds(items, p3)
		if #filteredCurrentIds == 0 then
			return
		end
		logError(p) -- inferred equivalent call

		for _, filteredCurrentId in filteredCurrentIds do
			set[filteredCurrentId] = nil
		end
		cache.markItemsAsFailed(filteredCurrentIds)

		if mutationLayer then
			mutationLayer.drainCommitted(filteredCurrentIds, cache.updateItem)
		end
	end

	local function handleSuccess(items, items2, currentLocalPlayerUserId: number?, p: number?, result)
		if FFlagDataHydrationAccountReset then
			if not isCurrentRequest(currentLocalPlayerUserId, p) then -- inferred equivalent call
				return
			end
		elseif currentLocalPlayerUserId ~= localPlayerUserId then
			return
		end

		local filteredCurrentIds = filterCurrentIds(items2, result)
		local valuesByKey = {}
		for k, item in items do
			if result[k] == nil or result[k] == (counts[k] or 0) then
				valuesByKey[k] = item
			end
		end

		for k, _ in valuesByKey do
			set[k] = nil
		end
		if data.replaceItems then
			cache.replaceItems(valuesByKey)
		else
			cache.updateItems(valuesByKey)
		end

		local filteredCurrentIds2 = {}

		for _, filteredCurrentId in filteredCurrentIds do
			if valuesByKey[filteredCurrentId] == nil then
				if mutationLayer and mutationLayer.isCommitted(filteredCurrentId) then
					set[filteredCurrentId] = nil
				else
					table.insert(filteredCurrentIds2, filteredCurrentId)
				end
			end
		end
		if mutationLayer then
			mutationLayer.drainCommitted(filteredCurrentIds, cache.updateItem)
		end

		if #filteredCurrentIds2 > 0 then
			handleFailure("Items missing in response", filteredCurrentIds2, currentLocalPlayerUserId, p, result)
		end
	end

	local function scheduleFetch() -- 3 equivalent calls inferred from this helper
		if thread ~= nil or requestQueue.isEmpty() then
			return
		end

		thread = task.delay(queueProcessDelaySec, function()
			local currentLocalPlayerUserId = localPlayerUserId

			local v = if FFlagDataHydrationAccountReset then signal(false) else nil

			thread = nil

			if requestQueue.isEmpty() then
				return
			end

			local items = requestQueue.pop(requestBatchSize)
			for _, item in items do
				set[item] = true
			end
			local result = snapshotEpochs(items) -- inferred equivalent call
			local items2 = cache.getItems(items)

			local flag = false

			local thread2 = task.delay(requestTimeoutSec, function()
				if data.ignoreResponsesAfterTimeout then
					flag = true
				end
				handleFailure(
					`No fetch response after {requestTimeoutSec} sec`,
					items,
					currentLocalPlayerUserId,
					v,
					result
				)
			end)

			local success, result2 = pcall(function()
				if v2 then
					data.fetchFn(items2)
						:andThen(function(items3)
							if flag then
								return
							end
							handleSuccess(items3, items, currentLocalPlayerUserId, v, result)
							task.cancel(thread2)
						end)
						:catch(function(err)
							if flag then
								return
							end
							handleFailure(err, items, currentLocalPlayerUserId, v, result)
							task.cancel(thread2)
						end)
				else
					local list = {}
					for _, item in items do
						local item2 = items2[item]
						table.insert(list, data.fetchFn(item, item2))
					end

					Promise.all(list)
						:andThen(function(dict)
							if flag then
								return
							end
							local items3 = {}
							for k, item in items do
								items3[item] = dict[k]
							end
							handleSuccess(items3, items, currentLocalPlayerUserId, v, result)
							task.cancel(thread2)
						end)
						:catch(function(err)
							if flag then
								return
							end
							handleFailure(err, items, currentLocalPlayerUserId, v, result)
							task.cancel(thread2)
						end)
				end
			end)
			if not success then
				handleFailure(result2, items, currentLocalPlayerUserId, v, result)
				task.cancel(thread2)
			end

			scheduleFetch()
		end)
	end

	local function isRequestInQueueOrInFlight(key: string): boolean -- 3 equivalent calls inferred from this helper
		if requestQueue.hasItem(key) then
			return true
		end
		if set[key] ~= nil then
			return true
		end
		return false
	end

	local function getAndFetchItems(p, callback, p2: number?)
		local items, v = cache.getItems(p, callback, p2)
		local fetchItems = {}
		local keys = {}
		for key, item in items do
			fetchItems[key] = item

			if v[key] and not isRequestInQueueOrInFlight(key) then -- inferred equivalent call
				requestQueue.push(key)
				table.insert(keys, key)
			end
		end

		if #keys > 0 then
			cache.resetFailedItems(keys)
		end
		if not requestQueue.isEmpty() then
			scheduleFetch() -- inferred equivalent call
		end
		return fetchItems
	end

	local function getAndFetchItem(p: string, callback, p2: number?)
		local item, v = cache.getItem(p, callback, p2)
		if v and not isRequestInQueueOrInFlight(p) then -- inferred equivalent call
			cache.resetFailedItem(p)
			requestQueue.push(p)
		end
		if not requestQueue.isEmpty() then
			scheduleFetch() -- inferred equivalent call
		end
		return item, v
	end

	local function getCachedItem(p: string) -- 1 equivalent call inferred from this helper
		return cache.getItem(p)
	end

	local function getCachedItems(p) -- 1 equivalent call inferred from this helper
		return cache.getItems(p)
	end

	local function fetchItem(p: string, callback)
		return getAndFetchItem(p, callback or FORCE_FETCH)
	end

	local function fetchItems(p, callback)
		return getAndFetchItems(p, callback or FORCE_FETCH)
	end

	local function refetchItem(key: string)
		counts[key] = (counts[key] or 0) + 1
		set[key] = nil
		cache.resetFailedItem(key)
		if not requestQueue.hasItem(key) then
			requestQueue.push(key)
		end
		scheduleFetch() -- inferred equivalent call
		return cache.getItem(key)
	end

	local function releaseItem(key: string)
		requestQueue.remove(key)
		if set[key] then
			set[key] = nil

			counts[key] = (counts[key] or 0) + 1
		end
		if cache.removeItem then
			cache.removeItem(key)
		end
	end

	local function clearResolverState(flag: boolean)
		if FFlagDataHydrationAccountReset then
			fn(signal(false) + 1)
		end
		if thread then
			task.cancel(thread)
			thread = nil
		end
		set = {}
		if FFlagDataHydrationAccountReset then
			requestQueue.clear()
			if mutationLayer then
				mutationLayer.clearAll()
			end
			if data.onBeforeClear then
				data.onBeforeClear()
			end

			if not flag then
				cache.clear()
			end
		else
			cache.clear()
			requestQueue.clear()
			if mutationLayer then
				mutationLayer.clearAll()
			end
		end
		if data.onClear then
			data.onClear()
		end
	end

	local function clear() -- 2 equivalent calls inferred from this helper
		clearResolverState(false)
	end

	local localPlayerChangedConnection
	local fn3
	if FFlagDataHydrationAccountReset then
		fn3 = observeLocalPlayerUserId(function(p)
			localPlayerUserId = p
			clearResolverState(data.keepCacheOnAccountReset == true)
			if v then
				fn2(signal2(false) + 1)
			end
		end)
	else
		localPlayerChangedConnection = Players:GetPropertyChangedSignal("LocalPlayer"):Connect(function()
			local localPlayerUserId2 = getLocalPlayerUserId()
			if localPlayerUserId2 ~= localPlayerUserId then
				localPlayerUserId = localPlayerUserId2
				clear() -- inferred equivalent call
				if v then
					fn2(signal2(false) + 1)
				end
			end
		end)
	end

	local function dispose()
		if fn3 then
			fn3()
			fn3 = nil
		end
		if localPlayerChangedConnection then
			localPlayerChangedConnection:Disconnect()
			localPlayerChangedConnection = nil
		end
		if FFlagDataHydrationAccountReset then
			clear() -- inferred equivalent call
		end
		cache.dispose()
	end

	local dataResolver = {
		getAndFetchItems = getAndFetchItems,
		getAndFetchItem = getAndFetchItem,
		getCachedItem = getCachedItem,
		getCachedItems = getCachedItems,
		fetchItem = fetchItem,
		fetchItems = fetchItems,
		refetchItem = refetchItem,
		isRequestInQueueOrInFlight = isRequestInQueueOrInFlight,
		releaseItem = if FFlagSduiReleaseSearchResultsPageState then releaseItem else nil,
		dispose = dispose,
		clear = clear,
		getAccountGeneration = if FFlagDataHydrationAccountReset then signal else nil,
		getAccountResetGeneration = if v then signal2 else nil,
		isCurrentRequest = if FFlagDataHydrationAccountReset then isCurrentRequest else nil,
	}

	if mutationLayer then
		function dataResolver.getOptimisticCachedItem(p: string)
			local cachedItem, v = getCachedItem(p) -- inferred equivalent call
			return mutationLayer.getMergedResult(p, cachedItem), v
		end

		function dataResolver.getOptimisticCachedItems(p)
			local cachedItems, v = getCachedItems(p) -- inferred equivalent call
			local mergedResults = {}
			for k, cachedItem in cachedItems do
				mergedResults[k] = mutationLayer.getMergedResult(k, cachedItem)
			end
			return mergedResults, v
		end

		function dataResolver.getOptimisticAndFetchItem(p: string, callback, p2: number?)
			local fetchItem2, v = getAndFetchItem(p, callback, p2)
			return mutationLayer.getMergedResult(p, fetchItem2), v
		end

		function dataResolver.getOptimisticAndFetchItems(p, callback, p2: number?)
			local fetchItems2 = getAndFetchItems(p, callback, p2)
			local mergedResults = {}
			for k, fetchItem2 in fetchItems2 do
				mergedResults[k] = mutationLayer.getMergedResult(k, fetchItem2)
			end
			return mergedResults
		end

		function dataResolver.setMutation(p: string, mutation)
			mutationLayer.set(p, mutation)
		end

		function dataResolver.clearMutation(p: string)
			mutationLayer.clear(p)
		end

		function dataResolver.commitMutation(p: string)
			if isRequestInQueueOrInFlight(p) then -- inferred equivalent call
				mutationLayer.markCommitted(p)
				return
			end
			local result = mutationLayer.get(p)
			if result ~= nil then
				cache.updateItem(p, result)
			end
			mutationLayer.clear(p)
		end
	end

	return dataResolver
end
return createDataResolver