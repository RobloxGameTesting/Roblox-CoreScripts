local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Signals = require(parent.Signals)

local Constants = require(InExperienceShop.Constants)
local Types = require(InExperienceShop.Types)
local FFlagEnableShopPrefetch = require(InExperienceShop.Flags.FFlagEnableShopPrefetch)
local FFlagShopPrefetchProductInfo = require(InExperienceShop.Flags.FFlagShopPrefetchProductInfo)
local FIntShopPrefetchMaxRetries = require(InExperienceShop.Flags.FIntShopPrefetchMaxRetries)
local FIntShopPrefetchRetryBackoffMs = require(InExperienceShop.Flags.FIntShopPrefetchRetryBackoffMs)
local FIntShopPrefetchDelayMs = require(InExperienceShop.Flags.FIntShopPrefetchDelayMs)
local getInExperienceShopStore = require(InExperienceShop.Stores.getInExperienceShopStore)
local whenJoinSettles = require(InExperienceShop.Internal.whenJoinSettles)
local schedulePrefetchDelay = require(InExperienceShop.Internal.schedulePrefetchDelay)
local scheduleRetry = require(InExperienceShop.Internal.scheduleRetry)
local logCounter = require(InExperienceShop.Internal.logCounter)
local ShopDebugLogger = require(InExperienceShop.Internal.ShopDebugLogger)
local PrefetchOnJoinFiredFallbackPathCounter = require(InExperienceShop.Events.PrefetchOnJoinFiredFallbackPathCounter)
local PrefetchOnJoinFiredPrimaryPathCounter = require(InExperienceShop.Events.PrefetchOnJoinFiredPrimaryPathCounter)
local PrefetchOnJoinRetriedCounter = require(InExperienceShop.Events.PrefetchOnJoinRetriedCounter)

local function hasNonSyntheticCategory(items): boolean -- 1 equivalent call inferred from this helper
	for _, item in items do
		if item.id ~= Constants.HOME_CATEGORY_ID then
			return true
		end
	end
	return false
end

local function awaitPrefetchOutcome(callback) -- 1 equivalent call inferred from this helper
	local result = getInExperienceShopStore(false)
	local done = false
	local effect
	effect = Signals.createEffect(function(p)
		if done then
			return
		end
		local loading = result.getLoading(p)
		if loading then
			return
		end
		local categories = result.getCategories(p)
		local err = result.getError(p)
		done = true
		task.spawn(function()
			callback(err, categories)
		end)
		task.defer(function()
			if effect then
				effect()
			end
		end)
	end)
end

local function triggerPrefetch(kind, callback)
	ShopDebugLogger.logLazy(function()
		return "prefetchShopDataOnGameJoin: triggerPrefetch path=" .. kind
	end)
	if kind == "primary" then
		logCounter(PrefetchOnJoinFiredPrimaryPathCounter)
	else
		logCounter(PrefetchOnJoinFiredFallbackPathCounter)
	end

	local result = getInExperienceShopStore(false)
	local result2 = ShopDebugLogger.startTimer()

	local function fn() -- 2 equivalent calls inferred from this helper
		if FFlagShopPrefetchProductInfo then
			ShopDebugLogger.log("prefetchShopDataOnGameJoin: starting fetchAllShopData")
			result.fetchAllShopData()
		else
			ShopDebugLogger.log("prefetchShopDataOnGameJoin: starting prefetchWidgetsOnly")
			result.prefetchWidgetsOnly()
		end
	end

	if callback then
		local FIntShopPrefetchMaxRetries2 = FIntShopPrefetchMaxRetries
		local v = FIntShopPrefetchRetryBackoffMs / 1000
		local v2 = FIntShopPrefetchMaxRetries2

		local function tryFetch()
			ShopDebugLogger.logLazy(function()
				local v = FIntShopPrefetchMaxRetries2 - v2 + 1
				return "prefetchShopDataOnGameJoin: attempt=" .. v .. " of " .. FIntShopPrefetchMaxRetries2 + 1
			end)
			fn() -- inferred equivalent call

			awaitPrefetchOutcome(function(p, items) -- inferred equivalent call
				local nonSyntheticCategory = p == nil and hasNonSyntheticCategory(items) -- inferred equivalent call

				if p ~= nil and v2 > 0 then
					v2 -= 1
					ShopDebugLogger.logLazy(function()
						return "prefetchShopDataOnGameJoin: error, retrying attemptsRemaining=" .. v2
							.. " backoffSeconds=" .. v
					end)

					logCounter(PrefetchOnJoinRetriedCounter)
					scheduleRetry(v, tryFetch)
				else
					ShopDebugLogger.logElapsedLazy(function()
						return "prefetchShopDataOnGameJoin: settled hasItems=" .. tostring(nonSyntheticCategory)
					end, result2)
					callback(nonSyntheticCategory)
				end
			end)
		end

		tryFetch()
	else
		fn() -- inferred equivalent call
	end
end

local function prefetchShopDataOnGameJoin(callback)
	if not FFlagEnableShopPrefetch then
		return
	end
	ShopDebugLogger.log("prefetchShopDataOnGameJoin: waiting for join to settle")
	whenJoinSettles(function(p)
		ShopDebugLogger.logLazy(function()
			return "prefetchShopDataOnGameJoin: join settled path=" .. p
		end)

		if FIntShopPrefetchDelayMs <= 0 then
			triggerPrefetch(p, callback)
			return
		end
		schedulePrefetchDelay(FIntShopPrefetchDelayMs / 1000, function()
			triggerPrefetch(p, callback)
		end)
	end)
end

return prefetchShopDataOnGameJoin