local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Cryo = require(parent.Cryo)
local Promise = require(parent.Promise)

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local DataHydrationUtils = require(DataHydration.DataHydrationUtils)
local fetchPinnedOutfit = require(script.Parent.fetchPinnedOutfit)
local pinOutfit = require(script.Parent.pinOutfit)
local PinnedOutfitStoreTypes = require(script.Parent.PinnedOutfitStoreTypes)
local unpinOutfit = require(script.Parent.unpinOutfit)

local getLocalPlayerUserId = DataHydrationUtils.getLocalPlayerUserId

local function createPinnedOutfitStore(options)
	local options2 = options or {}

	local dict = {}

	local dataCache = createDataCache()
	local dataResolver = createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		replaceItems = true,
		supportsMutations = true,
		ignoreResponsesAfterTimeout = true,

		onClear = function()
			local v = dict
			dict = {}
			for _, v2 in v do
				if v2.promise ~= nil then
					v2.promise:cancel()
				end
			end
		end,
		fetchFn = function(p: string)
			return fetchPinnedOutfit(p, options2)
		end,
	})

	local function writePinnedOutfit(key: string, outfitId: string?, fn)
		local localPlayerUserId = getLocalPlayerUserId()

		local entry = dict[key]
		if entry ~= nil and entry.userId == localPlayerUserId then
			return Promise.reject("A pinned outfit write is already in flight for this universe")
		end

		if entry ~= nil and entry.promise ~= nil then
			entry.promise:cancel()
		end

		local v = { userId = localPlayerUserId }
		dict[key] = v

		local function isCurrent(): boolean -- 2 equivalent calls inferred from this helper
			return dict[key] == v and getLocalPlayerUserId() == localPlayerUserId
		end

		local function release() -- 2 equivalent calls inferred from this helper
			if dict[key] == v then
				dict[key] = nil
				dataResolver.clearMutation(key)
			end
		end

		local function rollBack() -- 2 equivalent calls inferred from this helper
			local current = isCurrent() -- inferred equivalent call
			release() -- inferred equivalent call

			if current then
				dataResolver.refetchItem(key)
			end
		end

		dataResolver.setMutation(key, { outfitId = if outfitId ~= nil then outfitId else Cryo.None })

		local promise = Promise.try(fn):andThen(function()
			if isCurrent() then -- inferred equivalent call
				dataCache.replaceItem(key, { outfitId = outfitId })

				if dataResolver.isRequestInQueueOrInFlight(key) then
					dataResolver.refetchItem(key)
				end
			end
			release() -- inferred equivalent call
			return nil
		end, function(err)
			rollBack() -- inferred equivalent call
			return Promise.reject(err)
		end)
		v.promise = promise

		promise:finally(function(p)
			if p == Promise.Status.Cancelled then
				rollBack() -- inferred equivalent call
			end
		end)
		return promise
	end

	return {
		getAndFetchPinnedOutfit = function(p: string)
			local optimisticAndFetchItem = dataResolver.getOptimisticAndFetchItem(p)
			return optimisticAndFetchItem
		end,
		pinOutfit = function(p: string, outfitId: string)
			return writePinnedOutfit(p, outfitId, function()
				return pinOutfit(p, outfitId, options2)
			end)
		end,
		unpinOutfit = function(p: string, p2: string)
			return writePinnedOutfit(p, nil, function()
				return unpinOutfit(p, p2, options2)
			end)
		end,
		clear = dataResolver.clear,
		dispose = dataResolver.dispose,
	}
end

return createPinnedOutfitStore