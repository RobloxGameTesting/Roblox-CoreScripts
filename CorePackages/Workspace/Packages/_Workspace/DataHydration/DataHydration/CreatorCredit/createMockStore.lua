local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local Promise = require(parent.Promise)

local createDataCache = require(script.Parent.Parent.createDataCache)
local types = require(script.Parent.types)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local FFlagDataHydrationAccountReset = require(parent.SharedFlags).FFlagDataHydrationAccountReset

local function defaultDailyLimit() -- 3 equivalent calls inferred from this helper
	return { additionalUsageEnabled = false, dailyLimitSet = true, dailyLimit = 100 }
end

local function defaultQuota() -- 2 equivalent calls inferred from this helper
	return {
		freeTrialDailyAllowance = 100,
		freeTrialRemaining = 72,
		freeTrialPctUsed = 28,
		nextResetEligibleTime = "2026-07-17T00:00:00Z",
		robuxBalance = 500,
		limitSettings = defaultDailyLimit(), -- inferred equivalent call
		robuxSpentToday = 0,
		limitRemaining = 100,
		freeTrialResetPeriod = "Daily",
	}
end

local function createMockStore(options)
	local options2 = options or {}
	local dataCache = createDataCache(300, 300)
	local dataCache2 = createDataCache(300, 300)
	local valuesByKey = {}
	local flag = false

	local function getTierEntry(product, tier)
		assert(FFlagDataHydrationAccountReset, "Tier quota requires FFlagDataHydrationAccountReset")
		assert(not flag, "Creator Credit tier store is disposed")
		assert(product == "PRODUCT_BUILD" or product == "PRODUCT_BUILD_IN_STUDIO", "Invalid quota product")
		assert(tier == "default" or tier == "advanced", "Invalid model tier")
		local text = `{product}:{tier}`
		if valuesByKey[text] == nil then
			valuesByKey[text] = {
				cache = createDataCache(300, 300),
				product = product,
				tier = tier,
				requested = false,
			}
		end
		return valuesByKey[text]
	end

	local function setTierQuota(product, tier, quota) -- 2 equivalent calls inferred from this helper
		local tierEntry = getTierEntry(product, tier)
		tierEntry.quota = quota
		tierEntry.error = nil
		local clone = table.clone(quota)
		tierEntry.cache.replaceItem("current-user", clone)
	end

	local function refreshTierQuotaSummary(product, tier)
		local tierEntry = getTierEntry(product, tier)
		tierEntry.requested = true
		if tierEntry.error ~= nil or tierEntry.quota == nil then
			tierEntry.cache.getItem("current-user")
			tierEntry.cache.markItemsAsFailed({ "current-user" })
			return tierEntry.cache.getItem("current-user")
		end
		setTierQuota(product, tier, tierEntry.quota) -- inferred equivalent call
		return tierEntry.cache.getItem("current-user")
	end

	if FFlagDataHydrationAccountReset and options2.initialTierQuotas then
		for k, initialTierQuota in options2.initialTierQuotas do
			for k2, quota in initialTierQuota do
				setTierQuota(k, k2, quota) -- inferred equivalent call
			end
		end
	end

	if options2.initialQuota then
		dataCache.replaceItem("current-user", options2.initialQuota)
	end
	if options2.initialDailyLimit then
		dataCache2.replaceItem("current-user", options2.initialDailyLimit)
	end

	local v
	local v2 = 0

	local function scheduleAutoPopulate() -- 1 equivalent call inferred from this helper
		if v == nil then
			return
		end
		local v3 = v
		if v2 <= 0 then
			dataCache.replaceItem("current-user", v3)
			return
		end
		LuauPolyfill.setTimeout(function()
			dataCache.replaceItem("current-user", v3)
		end, v2 * 1000)
	end

	local function getQuotaSummary()
		local item, v = dataCache.getItem("current-user")
		if v then
			scheduleAutoPopulate() -- inferred equivalent call
		end
		return item
	end

	local function getQuotaSummarySignals()
		local item = dataCache.getItem("current-user")
		return item
	end

	local function refreshQuotaSummary()
		local data = dataCache.getItem("current-user").data(false)
		local v3 = v or data or defaultQuota() -- inferred equivalent call
		dataCache.replaceItem("current-user", v3)
		return Promise.resolve(v3)
	end

	local function getDailyLimit()
		local item = dataCache2.getItem("current-user")
		if item.data(false) == nil then
			dataCache2.replaceItem("current-user", defaultDailyLimit()) -- inferred equivalent call
		end
		return (dataCache2.getItem("current-user"))
	end

	local function getDailyLimitSignals()
		local item = dataCache2.getItem("current-user")
		return item
	end

	local function refreshDailyLimit()
		local data = dataCache2.getItem("current-user").data(false) or defaultDailyLimit() -- inferred equivalent call
		dataCache2.replaceItem("current-user", data)
		return Promise.resolve(data)
	end

	local function setDailyLimit(dailyLimit)
		dataCache2.replaceItem("current-user", dailyLimit)
		if FFlagDataHydrationAccountReset then
			for _, value in valuesByKey do
				value.cache.clear()
				if value.requested then
					refreshTierQuotaSummary(value.product, value.tier)
				end
			end
		end
		return Promise.resolve(dailyLimit)
	end

	local function clear()
		dataCache.clear()
		dataCache2.clear()
		if FFlagDataHydrationAccountReset then
			for _, value in valuesByKey do
				value.cache.clear()
				value.quota = nil
				value.error = nil
			end
		end
	end

	local function dispose()
		if FFlagDataHydrationAccountReset then
			if flag then
				return
			end
			flag = true
		end
		dataCache.dispose()
		dataCache2.dispose()
		if FFlagDataHydrationAccountReset then
			for _, value in valuesByKey do
				value.cache.dispose()
			end
		end
	end

	local mockStore = {
		getQuotaSummary = getQuotaSummary,
		getQuotaSummarySignals = getQuotaSummarySignals,
		refreshQuotaSummary = refreshQuotaSummary,
		getDailyLimit = getDailyLimit,
		getDailyLimitSignals = getDailyLimitSignals,
		refreshDailyLimit = refreshDailyLimit,
		setDailyLimit = setDailyLimit,
		clear = clear,
		dispose = dispose,
		_setQuota = function(p)
			dataCache.replaceItem("current-user", p)
		end,
		_setDailyLimit = function(p)
			dataCache2.replaceItem("current-user", p)
		end,
		_setError = function()
			dataCache.markItemsAsFailed({ "current-user" })
		end,
		_setLoading = function()
			dataCache.clear()
		end,
		_setAutoPopulate = function(p, value: number?)
			v = p or defaultQuota() -- inferred equivalent call
			v2 = value or 0
		end,
	}
	if FFlagDataHydrationAccountReset then
		function mockStore.getTierQuotaSummary(product, tier)
			local tierEntry = getTierEntry(product, tier)
			tierEntry.requested = true
			local item, v = tierEntry.cache.getItem("current-user")
			if v and tierEntry.quota then
				refreshTierQuotaSummary(product, tier)
			end
			return item
		end
		function mockStore.getTierQuotaSummarySignals(product, tier)
			return getTierEntry(product, tier).cache.getItem("current-user")
		end
		mockStore.refreshTierQuotaSummary = refreshTierQuotaSummary
		mockStore._setTierQuota = setTierQuota
		function mockStore._setTierError(product, tier, err)
			local tierEntry = getTierEntry(product, tier)
			tierEntry.error = err or { errorMessage = "Mock tier quota failed" }
			tierEntry.cache.getItem("current-user")
			tierEntry.cache.markItemsAsFailed({ "current-user" })
		end
		function mockStore._setTierLoading(product, tier)
			local tierEntry = getTierEntry(product, tier)
			tierEntry.cache.clear()
			tierEntry.quota = nil
			tierEntry.error = nil
		end
		function mockStore._setTierRefreshQuota(product, tier, quota)
			local tierEntry = getTierEntry(product, tier)
			tierEntry.quota = quota
			tierEntry.error = nil
		end
	end
	return mockStore
end

return createMockStore