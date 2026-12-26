-- 16 of 16 functions are the same as in Scheduler 17.3.14 (Roblox/react-luau, MIT) and take their names from there

return function(hostConfig)
	local Packages = script.Parent.Parent
	local ReactGlobals = require(Packages.ReactGlobals)
	local ReactShared = require(Packages.Shared)

	local describeError = ReactShared.describeError
	local ReactFeatureFlags = ReactShared.ReactFeatureFlags

	local SchedulerFeatureFlags = require(script.Parent.SchedulerFeatureFlags)
	local enableSchedulerDebugging = SchedulerFeatureFlags.enableSchedulerDebugging
	local enableProfiling = SchedulerFeatureFlags.enableProfiling

	local SchedulerHostConfig = hostConfig or require(script.Parent.SchedulerHostConfig)
	local requestHostCallback = SchedulerHostConfig.requestHostCallback
	local requestHostTimeout = SchedulerHostConfig.requestHostTimeout
	local cancelHostTimeout = SchedulerHostConfig.cancelHostTimeout
	local shouldYieldToHost = SchedulerHostConfig.shouldYieldToHost
	local getCurrentTime = SchedulerHostConfig.getCurrentTime
	local forceFrameRate = SchedulerHostConfig.forceFrameRate
	local requestPaint = SchedulerHostConfig.requestPaint
	local setSchedulerFlags = SchedulerHostConfig.setSchedulerFlags
	local getSchedulerFlags = SchedulerHostConfig.getSchedulerFlags

	local NoYield = require(script.Parent.NoYield)

	local compare, siftUp, siftDown

	local function push(heap, node) -- 3 equivalent calls inferred from this helper
		local index = #heap + 1
		heap[index] = node

		siftUp(heap, node, index)
	end

	local function peek(queue) -- 10 equivalent calls inferred from this helper
		return queue[1]
	end

	local function pop(heap) -- 4 equivalent calls inferred from this helper
		local first = heap[1]
		if first ~= nil then
			local last = heap[#heap]
			heap[#heap] = nil

			if last ~= first then
				heap[1] = last
				siftDown(heap, last, 1)
			end
			return first
		end
		return nil
	end

	siftUp = function(heap, node, index: number)
		while true do
			local parentIndex = math.floor(index / 2)
			local parent = heap[parentIndex]
			if parent == nil or not (compare(parent, node) > 0) then
				break
			end

			heap[parentIndex] = node
			heap[index] = parent
			index = parentIndex
		end
	end

	siftDown = function(heap, node, index: number)
		local length = #heap
		while index < length do
			local leftIndex = index * 2
			local left = heap[leftIndex]
			local rightIndex = leftIndex + 1
			local right = heap[rightIndex]

			if left ~= nil and compare(left, node) < 0 then
				if right ~= nil and compare(right, left) < 0 then
					heap[index] = right
					heap[rightIndex] = node
					index = rightIndex
				else
					heap[index] = left
					heap[leftIndex] = node
					index = leftIndex
				end
			elseif right ~= nil and compare(right, node) < 0 then
				heap[index] = right
				heap[rightIndex] = node
				index = rightIndex
			else
				break
			end
		end
	end

	compare = function(a, b)
		local diff = a.sortIndex - b.sortIndex

		if diff == 0 then
			return a.id - b.id
		end

		return diff
	end

	local SchedulerPriorities = require(script.Parent.SchedulerPriorities)
	local ImmediatePriority = SchedulerPriorities.ImmediatePriority
	local UserBlockingPriority = SchedulerPriorities.UserBlockingPriority
	local NormalPriority = SchedulerPriorities.NormalPriority
	local LowPriority = SchedulerPriorities.LowPriority
	local IdlePriority = SchedulerPriorities.IdlePriority

	local SchedulerProfiling = require(script.Parent.SchedulerProfiling)
	local markTaskRun = SchedulerProfiling.markTaskRun
	local markTaskYield = SchedulerProfiling.markTaskYield
	local markTaskCompleted = SchedulerProfiling.markTaskCompleted
	local markTaskCanceled = SchedulerProfiling.markTaskCanceled
	local markTaskErrored = SchedulerProfiling.markTaskErrored
	local markSchedulerSuspended = SchedulerProfiling.markSchedulerSuspended
	local markSchedulerUnsuspended = SchedulerProfiling.markSchedulerUnsuspended
	local markTaskStart = SchedulerProfiling.markTaskStart
	local stopLoggingProfilingEvents = SchedulerProfiling.stopLoggingProfilingEvents
	local startLoggingProfilingEvents = SchedulerProfiling.startLoggingProfilingEvents

	local taskQueue = {}
	local timerQueue = {}

	local taskIdCounter = 1

	local isSchedulerPaused = false

	local currentTask
	local currentPriorityLevel = NormalPriority

	local isPerformingWork = false

	local isHostCallbackScheduled = false
	local isHostTimeoutScheduled = false

	local flushWork, workLoop

	local function advanceTimers(currentTime)
		local timer = peek(timerQueue) -- inferred equivalent call

		while timer ~= nil do
			if timer.callback == nil then
				pop(timerQueue) -- inferred equivalent call
			elseif timer.startTime <= currentTime then
				pop(timerQueue) -- inferred equivalent call
				timer.sortIndex = timer.expirationTime
				push(taskQueue, timer) -- inferred equivalent call
				if enableProfiling then
					markTaskStart(timer, currentTime)
					timer.isQueued = true
				end
			else
				break
			end

			timer = peek(timerQueue) -- inferred equivalent call
		end
	end

	local function handleTimeout(currentTime)
		isHostTimeoutScheduled = false
		advanceTimers(currentTime)

		if not isHostCallbackScheduled then
			if peek(taskQueue) ~= nil then -- inferred equivalent call
				isHostCallbackScheduled = true
				requestHostCallback(flushWork)
			else
				local firstTimer = peek(timerQueue) -- inferred equivalent call
				if firstTimer ~= nil then
					requestHostTimeout(handleTimeout, firstTimer.startTime - currentTime)
				end
			end
		end
	end

	flushWork = function(hasTimeRemaining, initialTime)
		if enableProfiling then
			markSchedulerUnsuspended(initialTime)
		end

		isHostCallbackScheduled = false
		if isHostTimeoutScheduled then
			isHostTimeoutScheduled = false
			cancelHostTimeout()
		end

		isPerformingWork = true
		local previousPriorityLevel = currentPriorityLevel
		local ok, result

		if ReactGlobals.__YOLO__ then
			ok = true
			result = workLoop(hasTimeRemaining, initialTime)
		elseif enableProfiling then
			ok, result = xpcall(workLoop, describeError, hasTimeRemaining, initialTime)

			if not ok and currentTask ~= nil then
				local currentTime = getCurrentTime()
				markTaskErrored(currentTask, currentTime)
				currentTask.isQueued = false
			end
		else
			ok = true
			result = workLoop(hasTimeRemaining, initialTime)
		end

		currentTask = nil
		currentPriorityLevel = previousPriorityLevel
		isPerformingWork = false
		if enableProfiling then
			local currentTime = getCurrentTime()
			markSchedulerSuspended(currentTime)
		end

		if not ok then
			error(result)
		end

		return result
	end

	workLoop = function(hasTimeRemaining, initialTime): boolean
		local catchYieldingInDEV = ReactGlobals.__DEV__ and ReactFeatureFlags.catchYieldingInDEV
		local currentTime = initialTime
		advanceTimers(currentTime)
		currentTask = peek(taskQueue) -- inferred equivalent call

		while
			currentTask ~= nil
			and (not enableSchedulerDebugging or not isSchedulerPaused)
			and (not (currentTime < currentTask.expirationTime) or hasTimeRemaining and not shouldYieldToHost())
		do
			local callback = currentTask.callback
			if typeof(callback) == "function" then
				currentTask.callback = nil
				currentPriorityLevel = currentTask.priorityLevel
				local didUserCallbackTimeout = currentTime >= currentTask.expirationTime
				markTaskRun(currentTask, currentTime)

				local continuationCallback
				if catchYieldingInDEV then
					continuationCallback = NoYield(callback, didUserCallbackTimeout)
				else
					continuationCallback = callback(didUserCallbackTimeout)
				end

				currentTime = getCurrentTime()
				if typeof(continuationCallback) == "function" then
					currentTask.callback = continuationCallback
					markTaskYield(currentTask, currentTime)
				else
					if enableProfiling then
						markTaskCompleted(currentTask, currentTime)
						currentTask.isQueued = false
					end

					if currentTask == peek(taskQueue) then -- inferred equivalent call
						pop(taskQueue) -- inferred equivalent call
					end
				end
				advanceTimers(currentTime)
			else
				pop(taskQueue) -- inferred equivalent call
			end

			currentTask = peek(taskQueue) -- inferred equivalent call
		end

		if currentTask ~= nil then
			return true
		end
		local firstTimer = peek(timerQueue) -- inferred equivalent call
		if firstTimer ~= nil then
			requestHostTimeout(handleTimeout, firstTimer.startTime - currentTime)
		end

		return false
	end

	local function unstable_runWithPriority(priorityLevel, eventHandler)
		if
			priorityLevel ~= ImmediatePriority
			and priorityLevel ~= UserBlockingPriority
			and priorityLevel ~= NormalPriority
			and priorityLevel ~= LowPriority
			and priorityLevel ~= IdlePriority
		then
			priorityLevel = NormalPriority
		end

		local previousPriorityLevel = currentPriorityLevel
		currentPriorityLevel = priorityLevel
		local ok, result

		if ReactGlobals.__YOLO__ then
			ok = true
			result = eventHandler()
		else
			ok, result = xpcall(eventHandler, describeError)
		end

		currentPriorityLevel = previousPriorityLevel

		if not ok then
			error(result)
		end

		return result
	end

	local function unstable_next(eventHandler)
		local priorityLevel
		if
			currentPriorityLevel == ImmediatePriority
			or currentPriorityLevel == UserBlockingPriority
			or currentPriorityLevel == NormalPriority
		then
			priorityLevel = NormalPriority
		else
			priorityLevel = currentPriorityLevel
		end

		local previousPriorityLevel = currentPriorityLevel
		currentPriorityLevel = priorityLevel
		local ok, result

		if ReactGlobals.__YOLO__ then
			ok = true
			result = eventHandler()
		else
			ok, result = xpcall(eventHandler, describeError)
		end

		currentPriorityLevel = previousPriorityLevel

		if not ok then
			error(result)
		end

		return result
	end

	local function unstable_wrapCallback(callback)
		local parentPriorityLevel = currentPriorityLevel

		return function(...)
			local previousPriorityLevel = currentPriorityLevel
			currentPriorityLevel = parentPriorityLevel
			local ok, result

			if ReactGlobals.__YOLO__ then
				ok = true
				result = callback(...)
			else
				ok, result = xpcall(callback, describeError, ...)
			end

			currentPriorityLevel = previousPriorityLevel

			if not ok then
				error(result)
			end

			return result
		end
	end

	local function unstable_scheduleCallback(priorityLevel, callback, options)
		local currentTime = getCurrentTime()

		local startTime

		if typeof(options) == "table" then
			local delay_ = options.delay
			if typeof(delay_) == "number" and delay_ > 0 then
				startTime = currentTime + delay_
			else
				startTime = currentTime
			end
		else
			startTime = currentTime
		end

		local timeout
		if priorityLevel == ImmediatePriority then
			timeout = -1
		elseif priorityLevel == UserBlockingPriority then
			timeout = 250
		elseif priorityLevel == IdlePriority then
			timeout = 1073741823
		elseif priorityLevel == LowPriority then
			timeout = 10000
		else
			timeout = 5000
		end

		local expirationTime = startTime + timeout

		local newTask = {
			id = taskIdCounter,
			callback = callback,
			priorityLevel = priorityLevel,
			startTime = startTime,
			expirationTime = expirationTime,
			sortIndex = -1,
		}
		taskIdCounter += 1

		if enableProfiling then
			newTask.isQueued = false
		end

		if startTime > currentTime then
			newTask.sortIndex = startTime
			push(timerQueue, newTask) -- inferred equivalent call

			if #taskQueue == 0 and newTask == peek(timerQueue) then -- inferred equivalent call
				if isHostTimeoutScheduled then
					cancelHostTimeout()
				else
					isHostTimeoutScheduled = true
				end

				requestHostTimeout(handleTimeout, startTime - currentTime)
			end
		else
			newTask.sortIndex = expirationTime
			push(taskQueue, newTask) -- inferred equivalent call
			if enableProfiling then
				markTaskStart(newTask, currentTime)
				newTask.isQueued = true
			end

			if not isHostCallbackScheduled and not isPerformingWork then
				isHostCallbackScheduled = true
				requestHostCallback(flushWork)
			end
		end

		return newTask
	end

	local function unstable_pauseExecution()
		isSchedulerPaused = true
	end

	local function unstable_continueExecution()
		isSchedulerPaused = false
		if not isHostCallbackScheduled and not isPerformingWork then
			isHostCallbackScheduled = true
			requestHostCallback(flushWork)
		end
	end

	local function unstable_getFirstCallbackNode()
		return peek(taskQueue) -- inferred equivalent call
	end

	local function unstable_cancelCallback(task)
		if enableProfiling and task.isQueued then
			local currentTime = getCurrentTime()
			markTaskCanceled(task, currentTime)
			task.isQueued = false
		end

		task.callback = nil
	end

	local function unstable_getCurrentPriorityLevel()
		return currentPriorityLevel
	end

	return {
		unstable_ImmediatePriority = ImmediatePriority,
		unstable_UserBlockingPriority = UserBlockingPriority,
		unstable_NormalPriority = NormalPriority,
		unstable_IdlePriority = IdlePriority,
		unstable_LowPriority = LowPriority,
		unstable_runWithPriority = unstable_runWithPriority,
		unstable_next = unstable_next,
		unstable_scheduleCallback = unstable_scheduleCallback,
		unstable_cancelCallback = unstable_cancelCallback,
		unstable_wrapCallback = unstable_wrapCallback,
		unstable_getCurrentPriorityLevel = unstable_getCurrentPriorityLevel,
		unstable_shouldYield = shouldYieldToHost,
		unstable_requestPaint = requestPaint,
		unstable_continueExecution = unstable_continueExecution,
		unstable_pauseExecution = unstable_pauseExecution,
		unstable_getFirstCallbackNode = unstable_getFirstCallbackNode,
		unstable_now = getCurrentTime,
		unstable_forceFrameRate = forceFrameRate,
		unstable_setSchedulerFlags = setSchedulerFlags,
		unstable_getSchedulerFlags = getSchedulerFlags,
		unstable_Profiling = if enableProfiling
			then {
				startLoggingProfilingEvents = startLoggingProfilingEvents,
				stopLoggingProfilingEvents = stopLoggingProfilingEvents,
			}
			else nil,
	}
end