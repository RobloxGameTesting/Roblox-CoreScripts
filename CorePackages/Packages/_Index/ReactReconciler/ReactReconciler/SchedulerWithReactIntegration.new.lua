-- 13 of 13 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Packages = script.Parent.Parent
local ReactGlobals = require(Packages.ReactGlobals)
local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array

local ReactInternalTypes = require(script.Parent.ReactInternalTypes)

local Scheduler = require(Packages.Scheduler)

local ReactFeatureFlags = require(Packages.Shared).ReactFeatureFlags

local decoupleUpdatePriorityFromScheduler = ReactFeatureFlags.decoupleUpdatePriorityFromScheduler
local invariant = require(Packages.Shared).invariant
local describeError = require(Packages.Shared).describeError
local ReactFiberLane = require(script.Parent.ReactFiberLane)
local SyncLanePriority = ReactFiberLane.SyncLanePriority
local getCurrentUpdateLanePriority = ReactFiberLane.getCurrentUpdateLanePriority
local setCurrentUpdateLanePriority = ReactFiberLane.setCurrentUpdateLanePriority

local Scheduler_runWithPriority = Scheduler.unstable_runWithPriority
local Scheduler_scheduleCallback = Scheduler.unstable_scheduleCallback
local Scheduler_cancelCallback = Scheduler.unstable_cancelCallback
local Scheduler_shouldYield = Scheduler.unstable_shouldYield
local Scheduler_requestPaint = Scheduler.unstable_requestPaint
local Scheduler_now = Scheduler.unstable_now
local Scheduler_getCurrentPriorityLevel = Scheduler.unstable_getCurrentPriorityLevel
local Scheduler_ImmediatePriority = Scheduler.unstable_ImmediatePriority
local Scheduler_UserBlockingPriority = Scheduler.unstable_UserBlockingPriority
local Scheduler_NormalPriority = Scheduler.unstable_NormalPriority
local Scheduler_LowPriority = Scheduler.unstable_LowPriority
local Scheduler_IdlePriority = Scheduler.unstable_IdlePriority

local ReactFiberSchedulerPriorities = require(script.Parent["ReactFiberSchedulerPriorities.roblox"])
local ImmediatePriority = ReactFiberSchedulerPriorities.ImmediatePriority
local UserBlockingPriority = ReactFiberSchedulerPriorities.UserBlockingPriority
local NormalPriority = ReactFiberSchedulerPriorities.NormalPriority
local LowPriority = ReactFiberSchedulerPriorities.LowPriority
local IdlePriority = ReactFiberSchedulerPriorities.IdlePriority
local NoPriority = ReactFiberSchedulerPriorities.NoPriority

local flushSyncCallbackQueueImpl

local fakeCallbackNode = {}

local requestPaint = if Scheduler_requestPaint ~= nil then Scheduler_requestPaint else function() end

local syncQueue
local immediateQueueCallbackNode
local isFlushingSyncQueue = false
local initialTimeMs = Scheduler_now()

local function now()
	return Scheduler_now() - initialTimeMs
end

local function getCurrentPriorityLevel()
	local currentPriorityLevel = Scheduler_getCurrentPriorityLevel()
	if currentPriorityLevel == Scheduler_ImmediatePriority then
		return ImmediatePriority
	elseif currentPriorityLevel == Scheduler_UserBlockingPriority then
		return UserBlockingPriority
	elseif currentPriorityLevel == Scheduler_NormalPriority then
		return NormalPriority
	elseif currentPriorityLevel == Scheduler_LowPriority then
		return LowPriority
	elseif currentPriorityLevel == Scheduler_IdlePriority then
		return IdlePriority
	end
	invariant(false, "Unknown priority level.")

	return NoPriority
end

function reactPriorityToSchedulerPriority(reactPriorityLevel)
	if reactPriorityLevel == ImmediatePriority then
		return Scheduler_ImmediatePriority
	elseif reactPriorityLevel == UserBlockingPriority then
		return Scheduler_UserBlockingPriority
	elseif reactPriorityLevel == NormalPriority then
		return Scheduler_NormalPriority
	elseif reactPriorityLevel == LowPriority then
		return Scheduler_LowPriority
	elseif reactPriorityLevel == IdlePriority then
		return Scheduler_IdlePriority
	end
	invariant(false, "Unknown priority level.")

	return nil
end

local function runWithPriority(reactPriorityLevel, fn) -- 2 equivalent calls inferred from this helper
	local priorityLevel = reactPriorityToSchedulerPriority(reactPriorityLevel)
	return Scheduler_runWithPriority(priorityLevel, fn)
end

local function scheduleCallback(reactPriorityLevel, callback, options)
	local priorityLevel = reactPriorityToSchedulerPriority(reactPriorityLevel)
	return Scheduler_scheduleCallback(priorityLevel, callback, options)
end

local function scheduleSyncCallback(callback)
	if syncQueue == nil then
		syncQueue = { callback }

		immediateQueueCallbackNode = Scheduler_scheduleCallback(
			Scheduler_ImmediatePriority,
			flushSyncCallbackQueueImpl
		)
	else
		table.insert(syncQueue, callback)
	end
	return fakeCallbackNode
end

local function cancelCallback(callbackNode)
	if callbackNode ~= fakeCallbackNode then
		Scheduler_cancelCallback(callbackNode)
	end
end

local function flushSyncCallbackQueue()
	if immediateQueueCallbackNode ~= nil then
		local node = immediateQueueCallbackNode
		immediateQueueCallbackNode = nil
		Scheduler_cancelCallback(node)
	end
	return flushSyncCallbackQueueImpl()
end

flushSyncCallbackQueueImpl = function(): boolean
	if not isFlushingSyncQueue and syncQueue ~= nil then
		isFlushingSyncQueue = true
		local i = 1
		if decoupleUpdatePriorityFromScheduler then
			local previousLanePriority = getCurrentUpdateLanePriority()

			local ok
			local result
			if ReactGlobals.__YOLO__ then
				ok = true

				local queue = syncQueue

				setCurrentUpdateLanePriority(SyncLanePriority)

				runWithPriority(ImmediatePriority, function() -- inferred equivalent call
					for index, callback in queue do
						i = index

						repeat
							callback = callback(true)
						until callback == nil
						i += 1
					end
				end)
				syncQueue = nil
			else
				local queue = syncQueue

				setCurrentUpdateLanePriority(SyncLanePriority)
				ok, result = xpcall(runWithPriority, describeError, ImmediatePriority, function()
					for index, callback in queue do
						i = index

						repeat
							callback = callback(true)
						until callback == nil
					end
				end)

				if ReactFeatureFlags.keepSyncQueueOnError then
					if ok then
						syncQueue = nil
					end
				else
					syncQueue = nil
				end
			end

			setCurrentUpdateLanePriority(previousLanePriority)
			isFlushingSyncQueue = false

			if not ok then
				if syncQueue ~= nil then
					syncQueue = Array.slice(syncQueue, i + 1)
				end

				Scheduler_scheduleCallback(
					Scheduler_ImmediatePriority,
					flushSyncCallbackQueue
				)
				error(result)
			end
		else
			local ok
			local result
			if ReactGlobals.__YOLO__ then
				ok = true

				local queue = syncQueue

				runWithPriority(ImmediatePriority, function() -- inferred equivalent call
					for index, callback in queue do
						i = index

						repeat
							callback = callback(true)
						until callback == nil
					end
				end)
				syncQueue = nil
			else
				local queue = syncQueue

				ok, result = xpcall(runWithPriority, describeError, ImmediatePriority, function()
					for index, callback in queue do
						i = index

						repeat
							callback = callback(true)
						until callback == nil
					end
				end)

				if ReactFeatureFlags.keepSyncQueueOnError then
					if ok then
						syncQueue = nil
					end
				else
					syncQueue = nil
				end
			end

			isFlushingSyncQueue = false

			if not ok then
				if syncQueue ~= nil then
					syncQueue = Array.slice(syncQueue, i + 1)
				end

				Scheduler_scheduleCallback(
					Scheduler_ImmediatePriority,
					flushSyncCallbackQueue
				)
				error(result)
			end
		end
		return true
	end
	return false
end

return {
	ImmediatePriority = ImmediatePriority,
	UserBlockingPriority = UserBlockingPriority,
	NormalPriority = NormalPriority,
	LowPriority = LowPriority,
	IdlePriority = IdlePriority,
	NoPriority = NoPriority,
	getCurrentPriorityLevel = getCurrentPriorityLevel,
	flushSyncCallbackQueue = flushSyncCallbackQueue,
	runWithPriority = runWithPriority,
	scheduleCallback = scheduleCallback,
	scheduleSyncCallback = scheduleSyncCallback,
	cancelCallback = cancelCallback,
	now = now,
	requestPaint = requestPaint,
	shouldYield = Scheduler_shouldYield,
}