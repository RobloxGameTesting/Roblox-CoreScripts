local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local HttpClient = require(parent.HttpClient)
local MomentsCommon = require(parent.MomentsCommon)
local createMomentsUsageHeartbeat = require(parent.MomentsCommon.createMomentsUsageHeartbeat)
local Signals = require(parent.Signals)
local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)

local FIntMomentsUsageHeartbeatIntervalSec = require(Moments.Flags.FIntMomentsUsageHeartbeatIntervalSec)
local FIntMomentsUsageResumePollSec = require(Moments.Flags.FIntMomentsUsageResumePollSec)

local Analytics = MomentsCommon.Analytics

local function defaultPostHeartbeat()
	local MomentsPostMomentsUsageHeartbeat = require(parent.DataHydration.MomentsPostMomentsUsageHeartbeat)
	return HttpClient.asPromise(MomentsPostMomentsUsageHeartbeat())
end

local function defaultGetUsage()
	local MomentsGetMomentsUsage = require(parent.DataHydration.MomentsGetMomentsUsage)
	return HttpClient.asPromise(MomentsGetMomentsUsage())
end

local function defaultGetHasDailyLimit(p)
	return MomentsCommon.Stores.GetMomentsCapabilities(false).getHasDailyLimit(p)
end

local function defaultGetIsInExperience(p)
	return require(Moments.Stores.GetMomentsPreferencesStore)(false).getIsTeleporting(p)
end

local function defaultLifecycleObserver() -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return game:GetService("AppLifecycleObserverService")
	end)
	return if success then result else nil
end

local function createMomentsUsageStore(options)
	local options2 = options or {}
	local postHeartbeat = options2.postHeartbeat or defaultPostHeartbeat
	local getUsage = options2.getUsage or defaultGetUsage
	local getHasDailyLimit = options2.getHasDailyLimit or defaultGetHasDailyLimit
	local getIsInExperience = options2.getIsInExperience or defaultGetIsInExperience

	local signal, fn = Signals.createSignal(false)
	local signal2, fn2 = Signals.createSignal(0)

	local hasDailyLimit = false
	local v = true
	local isInExperience = false
	local lastIsWatching = false
	local flag = false

	local momentsUsageHeartbeat
	local momentsSessionHeartbeat

	local function reconcile()
		local result = signal(false)
		momentsUsageHeartbeat.setSuspended(result or not hasDailyLimit)
		local isWatching = result and momentsUsageHeartbeat.getIsWatching()
		if isWatching ~= lastIsWatching then
			lastIsWatching = isWatching
			if isWatching then
				momentsSessionHeartbeat.start("time_limit_poll")
			else
				momentsSessionHeartbeat.stop()
			end
		end
	end

	local function markLimitReached(limitSeconds: number) -- 1 equivalent call inferred from this helper
		fn2(limitSeconds)
		fn(true)
		reconcile()
	end

	local function applyUsage(p)
		if flag then
			return
		end

		if p.limitSeconds >= 0 and p.remainingSeconds <= 0 then
			markLimitReached(p.limitSeconds) -- inferred equivalent call
		elseif signal(false) then
			fn(false)
			reconcile()
		end
	end

	local function ignoreFailure() end

	local function sendHeartbeat()
		postHeartbeat():andThen(applyUsage):catch(ignoreFailure)
	end

	local function checkUsage() -- 3 equivalent calls inferred from this helper
		getUsage():andThen(applyUsage):catch(ignoreFailure)
	end

	momentsUsageHeartbeat = createMomentsUsageHeartbeat(
		FIntMomentsUsageHeartbeatIntervalSec,
		sendHeartbeat,
		function(flag: boolean)
			if flag and signal(false) then
				checkUsage() -- inferred equivalent call
			end
		end,
		options2.scheduler,
		options2.clock
	)
	momentsSessionHeartbeat = Analytics.createMomentsSessionHeartbeat(FIntMomentsUsageResumePollSec, function(_: string)
		checkUsage() -- inferred equivalent call
	end, options2.scheduler)

	local function applyForeground() -- 2 equivalent calls inferred from this helper
		momentsUsageHeartbeat.setForegrounded(v and not isInExperience)
		reconcile()
	end

	local effect = Signals.createEffect(function(p)
		hasDailyLimit = getHasDailyLimit(p)
		reconcile()
	end)
	local effect2 = Signals.createEffect(function(p)
		isInExperience = getIsInExperience(p)
		applyForeground() -- inferred equivalent call
	end)

	local function setTabFocused(tabFocused: boolean) -- 2 equivalent calls inferred from this helper
		momentsUsageHeartbeat.setTabFocused(tabFocused)
		reconcile()
	end

	local function setForegrounded(foregrounded: boolean) -- 2 equivalent calls inferred from this helper
		v = foregrounded
		applyForeground() -- inferred equivalent call
	end

	local count = 0
	local function retainWatching()
		count += 1
		setTabFocused(true) -- inferred equivalent call
		local done = false
		return function()
			if done then
				return
			end
			done = true
			count -= 1
			setTabFocused(count > 0) -- inferred equivalent call
		end
	end

	local lifecycleObserver = options2.lifecycleObserver or defaultLifecycleObserver() -- inferred equivalent call
	local connections = {}
	if lifecycleObserver ~= nil then
		table.insert(
			connections,
			lifecycleObserver.OnHide:Connect(function()
				setForegrounded(false) -- inferred equivalent call
			end)
		)

		table.insert(
			connections,
			lifecycleObserver.OnUnhide:Connect(function()
				setForegrounded(true) -- inferred equivalent call
			end)
		)
	end

	local function checkForMoreTime()
		if signal(false) then
			checkUsage() -- inferred equivalent call
		end
	end

	local function dispose()
		flag = true
		effect()
		effect2()
		momentsUsageHeartbeat.stop()
		momentsSessionHeartbeat.stop()
		for _, connection in connections do
			connection:Disconnect()
		end
	end

	return {
		getIsLimitReached = signal,
		getLimitSeconds = signal2,
		markLimitReached = markLimitReached,
		checkForMoreTime = checkForMoreTime,
		setTabFocused = setTabFocused,
		setForegrounded = setForegrounded,
		retainWatching = retainWatching,
		dispose = dispose,
	}
end

return createMomentsUsageStore