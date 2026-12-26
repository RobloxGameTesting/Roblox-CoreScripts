local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local Promise = require(parent.Promise)

local createDataCache = require(script.Parent.Parent.createDataCache)
local createDataResolver = require(script.Parent.Parent.createDataResolver)
local config = require(script.Parent.config)
local responseDecoders = require(script.Parent.responseDecoders)
local types = require(script.Parent.types)
local DataHydrationUtils = require(DataHydration.DataHydrationUtils)
local createTierQuotaStore = require(script.Parent.createTierQuotaStore)
local FFlagDataHydrationAccountReset = require(parent.SharedFlags).FFlagDataHydrationAccountReset

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local function createCreatorCreditStore(options)
	local options2 = options or {}
	local quotaSummaryUrl = options2.quotaSummaryUrl or config.quotaSummaryUrl
	local dailyLimitUrl = options2.dailyLimitUrl or config.dailyLimitUrl
	local network = options2.network
	local ttlSeconds = options2.ttlSeconds or config.pollIntervalSeconds

	local dataCache = createDataCache(ttlSeconds, ttlSeconds)
	local dataCache2 = createDataCache(ttlSeconds, ttlSeconds)
	local count = 0
	local count2 = 0
	local promise = Promise.resolve()
	local promise2 = Promise.resolve()
	local promise3 = Promise.resolve()
	local flag = false
	local getLocalPlayerUserId = options2.getLocalPlayerUserId or DataHydrationUtils.getLocalPlayerUserId
	local tierQuotaStore
	if FFlagDataHydrationAccountReset then
		tierQuotaStore = createTierQuotaStore({
			quotaSummaryUrl = quotaSummaryUrl,
			network = network,
			ttlSeconds = ttlSeconds,
			getLocalPlayerUserId = getLocalPlayerUserId,
		})
	end

	local function getTierStore() -- 4 equivalent calls inferred from this helper
		assert(tierQuotaStore, "Tier quota requires FFlagDataHydrationAccountReset")
		return tierQuotaStore
	end

	local function fetchQuotaSummary(_: string)
		local thisCount = count
		local localPlayerUserId = if FFlagDataHydrationAccountReset then getLocalPlayerUserId() else nil
		local thisCount2 = count2
		local result = promise:catch(function()
			return nil
		end)
		local promise4 = result:andThen(function()
			if flag or thisCount ~= count then
				return Promise.reject("Creator Credit store changed before queued quota read")
			end
			if FFlagDataHydrationAccountReset and localPlayerUserId ~= getLocalPlayerUserId() then
				return Promise.reject("Creator Credit store changed before queued quota read")
			end
			return asPromise(fetch({
				method = "GET",
				url = quotaSummaryUrl,
				analyticsKey = "creator-credit.get-quota-summary",
				network = network,
				decode = responseDecoders.decodeQuotaSummary,
			})):andThen(function(p)
				if flag or thisCount ~= count then
					return Promise.reject("Creator Credit store changed during quota read")
				end
				if FFlagDataHydrationAccountReset and localPlayerUserId ~= getLocalPlayerUserId() then
					return Promise.reject("Creator Credit store changed during quota read")
				end
				if thisCount2 ~= count2 then
					local limitSettings = dataCache2.getItem("current-user").data(false)
					if limitSettings then
						p.limitSettings = limitSettings
					end
				end
				return p
			end)
		end)
		promise = promise4
		return promise4
	end

	local dataResolver = createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		fetchFn = fetchQuotaSummary,
	})

	local function fetchDailyLimit(_: string)
		local thisCount = count
		local localPlayerUserId = if FFlagDataHydrationAccountReset then getLocalPlayerUserId() else nil
		local thisCount2 = count2
		local result = promise2:catch(function()
			return nil
		end)
		local promise = result:andThen(function()
			if flag or thisCount ~= count then
				return Promise.reject("Creator Credit store changed before queued daily-limit read")
			end
			if FFlagDataHydrationAccountReset and localPlayerUserId ~= getLocalPlayerUserId() then
				return Promise.reject("Creator Credit store changed before queued daily-limit read")
			end
			return asPromise(fetch({
				method = "GET",
				url = dailyLimitUrl,
				analyticsKey = "creator-credit.get-daily-limit",
				network = network,
				decode = responseDecoders.decodeDailyLimitSettings,
			})):andThen(function(p)
				if flag or thisCount ~= count then
					return Promise.reject("Creator Credit store changed during daily-limit read")
				end
				if FFlagDataHydrationAccountReset and localPlayerUserId ~= getLocalPlayerUserId() then
					return Promise.reject("Creator Credit store changed during daily-limit read")
				end
				if thisCount2 ~= count2 then
					return dataCache2.getItem("current-user").data(false) or p
				end
				return p
			end)
		end)
		promise2 = promise
		return promise
	end

	local dataResolver2 = createDataResolver({
		cache = dataCache2,
		supportsMultiGet = false,
		fetchFn = fetchDailyLimit,
	})

	local function getQuotaSummary()
		return dataResolver.getAndFetchItem("current-user")
	end

	local function getQuotaSummarySignals()
		return dataResolver.getCachedItem("current-user")
	end

	local function refreshQuotaSummary()
		local thisCount = count
		local localPlayerUserId = if FFlagDataHydrationAccountReset then getLocalPlayerUserId() else nil
		return fetchQuotaSummary("current-user"):andThen(function(p)
			if flag or thisCount ~= count then
				return Promise.reject("Creator Credit store changed during quota refresh")
			end
			if FFlagDataHydrationAccountReset and localPlayerUserId ~= getLocalPlayerUserId() then
				return Promise.reject("Creator Credit store changed during quota refresh")
			end
			dataCache.replaceItem("current-user", p)
			return p
		end)
	end

	local function getDailyLimit()
		return dataResolver2.getAndFetchItem("current-user")
	end

	local function getDailyLimitSignals()
		return dataResolver2.getCachedItem("current-user")
	end

	local function refreshDailyLimit()
		local thisCount = count
		local localPlayerUserId = if FFlagDataHydrationAccountReset then getLocalPlayerUserId() else nil
		return fetchDailyLimit("current-user"):andThen(function(p)
			if flag or thisCount ~= count then
				return Promise.reject("Creator Credit store changed during daily-limit refresh")
			end
			if FFlagDataHydrationAccountReset and localPlayerUserId ~= getLocalPlayerUserId() then
				return Promise.reject("Creator Credit store changed during daily-limit refresh")
			end
			dataCache2.replaceItem("current-user", p)
			return p
		end)
	end

	local function setDailyLimit(body)
		local thisCount = count
		local localPlayerUserId = if FFlagDataHydrationAccountReset then getLocalPlayerUserId() else nil
		local result = promise3:catch(function() end)
		local promise = result:andThen(function()
			if FFlagDataHydrationAccountReset and localPlayerUserId ~= getLocalPlayerUserId() then
				return Promise.reject("Creator Credit account changed before daily-limit write")
			end
			if flag or thisCount ~= count then
				return Promise.reject("Creator Credit store changed before queued daily-limit write")
			end
			local fetched = fetch({
				method = "PUT",
				url = dailyLimitUrl,
				analyticsKey = "creator-credit.set-daily-limit",

				body = body,
				network = network,
				decode = responseDecoders.decodeDailyLimitSettings,
			})
			return asPromise(fetched)
		end)
		promise3 = promise
		return promise:andThen(function(limitSettings)
			if FFlagDataHydrationAccountReset and localPlayerUserId ~= getLocalPlayerUserId() then
				return Promise.reject("Creator Credit account changed during daily-limit write")
			end
			if not flag and thisCount == count then
				count2 += 1
				dataCache2.replaceItem("current-user", limitSettings)
				local data = dataCache.getItem("current-user").data(false)
				if data then
					local clone = table.clone(data)
					clone.limitSettings = limitSettings
					dataCache.replaceItem("current-user", clone)
				end
				if FFlagDataHydrationAccountReset then
					getTierStore().invalidate() -- inferred equivalent call
				end
			end
			return limitSettings
		end)
	end

	local function clear()
		count += 1
		count2 += 1
		dataResolver.clear()
		dataResolver2.clear()
		if FFlagDataHydrationAccountReset then
			promise = Promise.resolve()
			promise2 = Promise.resolve()
			getTierStore().clear() -- inferred equivalent call
		end
	end

	local fn
	if FFlagDataHydrationAccountReset then
		fn = (options2.observeLocalPlayerUserId or DataHydrationUtils.observeLocalPlayerUserId)(clear)
	end

	local function dispose()
		if flag then
			return
		end
		flag = true
		count += 1
		count2 += 1
		dataResolver.dispose()
		dataResolver2.dispose()
		if FFlagDataHydrationAccountReset then
			if fn then
				fn()
			end
			getTierStore().dispose() -- inferred equivalent call
		end
	end

	local creatorCreditStore = {
		getQuotaSummary = getQuotaSummary,
		getQuotaSummarySignals = getQuotaSummarySignals,
		refreshQuotaSummary = refreshQuotaSummary,
		getDailyLimit = getDailyLimit,
		getDailyLimitSignals = getDailyLimitSignals,
		refreshDailyLimit = refreshDailyLimit,
		setDailyLimit = setDailyLimit,
		clear = clear,
		dispose = dispose,
	}
	if FFlagDataHydrationAccountReset then
		local tierStore = getTierStore() -- inferred equivalent call
		creatorCreditStore.getTierQuotaSummary = tierStore.getTierQuotaSummary
		creatorCreditStore.getTierQuotaSummarySignals = tierStore.getTierQuotaSummarySignals
		creatorCreditStore.refreshTierQuotaSummary = tierStore.refreshTierQuotaSummary
	end
	return creatorCreditStore
end

return createCreatorCreditStore