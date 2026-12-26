local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local DataStatus = DataHydrationTypes.DataStatus

local Cryo = require(parent.Cryo)
local Signals = require(parent.Signals)
local SignalsExperimental = require(parent.SignalsExperimental)

local Requests = require(DataHydration.Presence.Requests)
local MultiGetPresenceByUserIds = require(script.Parent.Requests.MultiGetPresenceByUserIds)
local normalizePresenceRawData = require(script.Parent.normalizePresenceRawData)

local FFlagProfileCTAHydratePresenceFromMetadata = require(DataHydration.Flags.FFlagProfileCTAHydratePresenceFromMetadata)
local FFlagPresenceStoreRefetchOnClear = require(DataHydration.Flags.FFlagPresenceStoreRefetchOnClear)
local FFlagPresenceStoreKeepLastKnownPresence = require(DataHydration.Flags.FFlagPresenceStoreKeepLastKnownPresence)

local defineFastInt = game:DefineFastInt("PresenceStorePollingTtlSec", 60)
local defineFastInt2 = game:DefineFastInt("RTEPresenceStorePollingTtlSec", 0)

game:DefineFastInt("PresenceStoreProcessDelaySec", 1)
local function getFIntPresenceStoreProcessDelaySec() -- 1 equivalent call inferred from this helper
	return game:GetFastInt("PresenceStoreProcessDelaySec")
end

local function createPresenceStore()
	local dataCache = createDataCache(defineFastInt)

	local dataCache2 = createDataCache(if defineFastInt2 > 0 then defineFastInt2 else math.huge)
	local dict = {}
	local effects = {}

	local dataResolver = createDataResolver({
		cache = dataCache,
		supportsMutations = FFlagPresenceStoreKeepLastKnownPresence,
		queueProcessDelaySec = getFIntPresenceStoreProcessDelaySec(), -- inferred equivalent call
		fetchFn = function(p)
			local keys = Cryo.Dictionary.keys(p)
			return Requests.MultiGetPresenceByUserIds(keys):andThen(function(p)
				local presenceRawDataById = {}

				local userPresences = p and p.responseBody and p.responseBody.userPresences or {}

				for _, userPresence in userPresences do
					local presenceRawData = normalizePresenceRawData(userPresence)
					if presenceRawData then
						presenceRawDataById[presenceRawData.id] = presenceRawData
					end
				end

				return presenceRawDataById
			end)
		end,
	})

	local function GetPresenceByUserId(key: string, userId)
		if userId and userId.skipFetch == true then
			return dataResolver.getCachedItem(key)
		end

		if effects[key] == nil then
			effects[key] = Signals.createEffect(function(p)
				local item = dataCache2.getItem(key)
				local cachedItem = dataResolver.getCachedItem(key)

				if FFlagPresenceStoreRefetchOnClear then
					local data = cachedItem.data(p)
					if
						FFlagPresenceStoreKeepLastKnownPresence
						and (data ~= nil or cachedItem.status(p) == DataStatus.Failed)
					then
						dataResolver.clearMutation(key)
					end

					if item.data(p) == true and data ~= nil then
						return
					end
				elseif item.data(p) == true and cachedItem ~= nil then
					return
				end

				dataResolver.getAndFetchItem(key)
			end)
		end

		if FFlagPresenceStoreKeepLastKnownPresence then
			return dataResolver.getOptimisticCachedItem(key)
		end
		return dataResolver.getCachedItem(key)
	end

	local function updatePresenceCaches(key: string, p, p2) -- 2 equivalent calls inferred from this helper
		if FFlagProfileCTAHydratePresenceFromMetadata and p2 and p2.isRealtimeUnknown then
			dataCache.replaceItem(key, p)
			return
		end

		dataCache.replaceItem(key, p)

		local isUpdatedRealtime = p2 and p2.isUpdatedRealtime == true or false
		dataCache2.replaceItem(key, isUpdatedRealtime)
		dict[key] = isUpdatedRealtime
	end

	local function UpdateUserPresence(key: string, userId, p)
		if FFlagPresenceStoreRefetchOnClear then
			SignalsExperimental.batch(function()
				if FFlagPresenceStoreKeepLastKnownPresence then
					if userId == nil and effects[key] then
						local optimisticCachedItem = dataResolver.getOptimisticCachedItem(key)
						local data = optimisticCachedItem.data(false)
						if data ~= nil then
							dataResolver.clearMutation(key)
							dataResolver.setMutation(key, data)
						end
					elseif userId ~= nil then
						dataResolver.clearMutation(key)
					end
				end

				updatePresenceCaches(key, userId, p) -- inferred equivalent call
			end)
		else
			updatePresenceCaches(key, userId, p) -- inferred equivalent call
		end
	end

	local function RefreshPresenceByUserId(p: string)
		dataResolver.fetchItem(p)
	end

	local function disposeLockAwarePresenceEffects()
		for k, effect in effects do
			effect()
			if FFlagPresenceStoreKeepLastKnownPresence then
				dataResolver.clearMutation(k)
			end
		end
		table.clear(effects)
	end

	local function clear()
		disposeLockAwarePresenceEffects()
		dataCache2.clear()
		dataResolver.clear()
	end

	local function dispose()
		disposeLockAwarePresenceEffects()
		dataCache2.dispose()
		dataResolver.dispose()
	end

	return {
		GetPresenceByUserId = GetPresenceByUserId,
		UpdateUserPresence = UpdateUserPresence,
		RefreshPresenceByUserId = RefreshPresenceByUserId,
		clear = clear,
		dispose = dispose,
	}
end

return createPresenceStore