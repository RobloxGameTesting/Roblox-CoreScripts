local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Promise = require(parent.Promise)
local MomentsTypes = require(parent.MomentsTypes)
local Signals = require(parent.Signals)
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore
local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local DataHydrationUtils = require(DataHydration.DataHydrationUtils)
local MomentsStoreTypes = require(script.Parent.MomentsStoreTypes)

local function createMomentsCommentsStore(_)
	local dataCache = createDataCache()
	local dataResolver = createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		replaceItems = true,
		fetchFn = function(_: string, _)
			return Promise.reject("Moments comments V1 has no get-comment-by-id API")
		end,
	})
	local dataCache2 = createDataCache()
	local signal, fn = Signals.createSignal(0)

	local function normalizeOwnerId(id): string -- 4 equivalent calls inferred from this helper
		if id == nil or id == "" then
			return ""
		end
		local text = tostring(id)
		local number = tonumber(text)
		return number ~= nil and number <= 0 and "" or text
	end

	local function getGenerationAwareResult(item, p: number)
		return {
			data = function(p2)
				if signal(p2) ~= p then
					return nil
				end
				return item.data(p2)
			end,
			status = function(p2)
				if signal(p2) ~= p then
					return DataHydrationTypes.DataStatus.NotReady
				end
				return item.status(p2)
			end,
		}
	end

	local function clearCaches() -- 1 equivalent call inferred from this helper
		dataResolver.clear()
		dataCache2.clear()
	end

	local function invalidate() -- 2 equivalent calls inferred from this helper
		clearCaches() -- inferred equivalent call
		fn(signal(false) + 1)
	end

	local ownerId = normalizeOwnerId(LocalUserIdStore.getCurrentUserId(false)) -- inferred equivalent call
	local ownerId2 = normalizeOwnerId(DataHydrationUtils.getLocalPlayerUserId()) -- inferred equivalent call
	local lastOwnerId = if ownerId ~= "" then ownerId else ownerId2
	local function handleOwnerChange(ownerId) -- 1 equivalent call inferred from this helper
		local ownerId3 = normalizeOwnerId(ownerId) -- inferred equivalent call
		if ownerId3 == lastOwnerId then
			return
		end
		lastOwnerId = ownerId3
		invalidate() -- inferred equivalent call
	end

	local fn2 = DataHydrationUtils.observeLocalPlayerUserId(handleOwnerChange)
	local currentOwnerId = ownerId
	local effect = Signals.createEffect(function(p)
		local ownerId = normalizeOwnerId(LocalUserIdStore.getCurrentUserId(p)) -- inferred equivalent call
		if ownerId == currentOwnerId then
			return
		end
		currentOwnerId = ownerId
		handleOwnerChange(ownerId) -- inferred equivalent call
	end)
	local done = false

	local function getCachedComment(p: string)
		local result = signal(false)
		local cachedItem = dataResolver.getCachedItem(p)
		return getGenerationAwareResult(cachedItem, result)
	end

	local function getCachedMomentComments(p: string)
		local result = signal(false)
		local item = dataCache2.getItem(p)
		return getGenerationAwareResult(item, result)
	end

	local function upsertComments(items, p: number?)
		if p ~= nil and p ~= signal(false) then
			return
		end
		local byCommentId = {}
		for _, item in items do
			byCommentId[item.commentId] = item
		end
		dataCache.replaceItems(byCommentId)
	end

	local function upsertMomentComments(p, p2: number?)
		if p2 ~= nil and p2 ~= signal(false) then
			return
		end
		dataCache2.replaceItems(p)
	end

	local function clear()
		invalidate() -- inferred equivalent call
	end

	local function dispose()
		if done then
			return
		end
		done = true
		fn2()
		effect()
		fn(signal(false) + 1)
		dataResolver.dispose()
		dataCache2.dispose()
	end

	return {
		getCachedComment = getCachedComment,
		getCachedMomentComments = getCachedMomentComments,
		upsertComments = upsertComments,
		upsertMomentComments = upsertMomentComments,
		getOwnerGeneration = signal,
		clear = clear,
		dispose = dispose,
	}
end

return createMomentsCommentsStore