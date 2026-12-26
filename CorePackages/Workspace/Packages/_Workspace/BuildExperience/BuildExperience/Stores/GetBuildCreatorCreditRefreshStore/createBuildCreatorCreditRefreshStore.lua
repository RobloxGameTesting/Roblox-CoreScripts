local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorCredit = require(parent.DataHydration.CreatorCredit)
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore
local Signals = require(parent.Signals)
local CreatorCreditConfig = require(BuildExperience.CreatorCreditConfig)

local function createBuildCreatorCreditRefreshStore(options)
	local options2 = options or {}
	local getCreditStore = options2.getCreditStore or function()
		return CreatorCredit.getCreatorCreditStore(false)
	end
	local getUserId = options2.getUserId or LocalUserIdStore.getCurrentUserId
	local onUnhide = options2.onUnhide or game:GetService("AppLifecycleObserverService").OnUnhide
	local now = options2.now or function()
		return DateTime.now().UnixTimestamp
	end
	local count = 0
	local fn
	local thread
	local thread2
	local thread3
	local foundKeySet = {}

	local function cancelTimers() -- 2 equivalent calls inferred from this helper
		if thread then
			task.cancel(thread)
			thread = nil
		end
		if thread2 then
			task.cancel(thread2)
			thread2 = nil
		end
		if thread3 then
			task.cancel(thread3)
			thread3 = nil
		end
	end

	local function refresh() -- 2 equivalent calls inferred from this helper
		if thread then
			return
		end
		local userId = getUserId(false)
		local creditStore = getCreditStore()
		thread = task.defer(function()
			thread = nil
			if userId ~= getUserId(false) or creditStore ~= getCreditStore() then
				return
			end
			creditStore.refreshQuotaSummary():catch(function() end)
			local refreshTierQuotaSummary = assert(
				creditStore.refreshTierQuotaSummary,
				"Model picker requires tier quotas"
			)
			refreshTierQuotaSummary("PRODUCT_BUILD", "default")
			refreshTierQuotaSummary("PRODUCT_BUILD", "advanced")
		end)
	end

	local function settled()
		if thread2 then
			task.cancel(thread2)
		end
		local userId = getUserId(false)
		thread2 = task.delay(CreatorCreditConfig.FIntPostTurnRefreshDelaySeconds, function()
			thread2 = nil
			if userId == getUserId(false) then
				refresh() -- inferred equivalent call
			end
		end)
	end

	local function acquire()
		count += 1
		if count == 1 then
			local creditStore = getCreditStore()
			local lastUserId
			local effect = Signals.createEffect(function(p)
				local userId = getUserId(p)
				if userId ~= lastUserId then
					cancelTimers() -- inferred equivalent call
					foundKeySet = {}
					lastUserId = userId
				end
				if thread3 then
					task.cancel(thread3)
					thread3 = nil
				end
				local unixTimestamps = {}
				for _, v in { "default", "advanced" } do
					local result = assert(creditStore.getTierQuotaSummarySignals, "Model picker requires tier quotas")(
						"PRODUCT_BUILD",
						v
					)
					local data = result.data(p)
					local nextResetEligibleTime = if data then data.nextResetEligibleTime else nil
					if typeof(nextResetEligibleTime) == "string" and nextResetEligibleTime ~= "" then
						local dateTime = DateTime.fromIsoDate(nextResetEligibleTime)
						if dateTime then
							unixTimestamps[nextResetEligibleTime] = dateTime.UnixTimestamp
						end
					end
				end
				local function scheduleReset()
					local minUnixTimestamp
					local foundKey
					for k, unixTimestamp in unixTimestamps do
						if not foundKeySet[k] and (minUnixTimestamp == nil or unixTimestamp < minUnixTimestamp) then
							minUnixTimestamp = unixTimestamp
							foundKey = k
						end
					end
					if minUnixTimestamp and foundKey then
						local foundKey2 = foundKey
						thread3 = task.delay(
							math.max(1, minUnixTimestamp - now() + CreatorCreditConfig.FIntResetRefreshBufferSeconds),
							function()
								thread3 = nil
								foundKeySet[foundKey2] = true
								scheduleReset()
								refresh() -- inferred equivalent call
							end
						)
					end
				end
				scheduleReset()
			end)
			local connection = onUnhide:Connect(refresh)
			fn = function()
				connection:Disconnect()
				effect()
				cancelTimers() -- inferred equivalent call
			end
		end
		local done = false
		return function()
			if done then
				return
			end
			done = true
			count -= 1
			if count == 0 and fn then
				fn()
				fn = nil
			end
		end
	end

	return { acquire = acquire, refresh = refresh, settled = settled }
end

return createBuildCreatorCreditRefreshStore