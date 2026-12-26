-- 13 of 13 functions are the same as in Scheduler 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Packages = script.Parent.Parent.Parent
local ReactGlobals = require(Packages.ReactGlobals)
local LuauPolyfill = require(Packages.LuauPolyfill)

local Object = LuauPolyfill.Object
local Shared = require(Packages.Shared)
local console = Shared.console
local errorToString = Shared.errorToString
local describeError = Shared.describeError
local SafeFlags = require(Packages.SafeFlags)

local function getCurrentTime(): number -- 5 equivalent calls inferred from this helper
	return os.clock() * 1000
end

local setTimeout = LuauPolyfill.setTimeout
local clearTimeout = LuauPolyfill.clearTimeout

local isMessageLoopRunning = false
local scheduledHostCallback
local taskTimeoutID = Object.None

local GetFIntReactSchedulerYieldInterval = SafeFlags.createGetFInt("ReactSchedulerYieldInterval2", 15)

local FIntReactSchedulerDesiredFrameRate = SafeFlags.createGetFInt("ReactSchedulerDesiredFrameRate", 60)()

local FIntReactSchedulerMinimumFrameRate = SafeFlags.createGetFInt("ReactSchedulerMinFrameRate", 30)()

local FFlagReactSchedulerEnableDeferredWork = SafeFlags.createGetFFlag("ReactSchedulerEnableDeferredWork")()

local FFlagReactSchedulerSetFrameMarkerOnHeartbeatEnd = SafeFlags.createGetFFlag("ReactSchedulerSetFrameMarkerOnHeartbeatEnd")()

local FFlagReactSchedulerSetTargetMsByHeartbeatDelta = SafeFlags.createGetFFlag("ReactSchedulerSetTargetMsByHeartbeatDelta")()

local FIntReactSchedulerNumberOfLookbackFrames = SafeFlags.createGetFInt("ReactSchedulerNumberOfLookbackFrames", 1)()

local FFlagReactSchedulerLookbackUseRingBuffer = SafeFlags.createGetFFlag("ReactSchedulerLookbackUseRingBuffer")()

local isDeferred = false
local frameStartTime = 0
local desiredMillisecondsPerFrame = 1000 / FIntReactSchedulerDesiredFrameRate
local maxMillisecondsPerFrame = 1000 / FIntReactSchedulerMinimumFrameRate
local targetMillisecondsPerFrame = desiredMillisecondsPerFrame
local averageMillisecondsPerFrame = targetMillisecondsPerFrame

local heartbeatConection

local lookbackBuffer =
	if FFlagReactSchedulerLookbackUseRingBuffer then table.create(FIntReactSchedulerNumberOfLookbackFrames) else nil

local lookbackIndex = 1

local function resetFrameBudgets() -- 2 equivalent calls inferred from this helper
	desiredMillisecondsPerFrame = 1000 / FIntReactSchedulerDesiredFrameRate
	maxMillisecondsPerFrame = 1000 / FIntReactSchedulerMinimumFrameRate
	targetMillisecondsPerFrame = desiredMillisecondsPerFrame
	averageMillisecondsPerFrame = targetMillisecondsPerFrame
end

local function createHeartbeatConnection() -- 2 equivalent calls inferred from this helper
	if heartbeatConection then
		heartbeatConection:Disconnect()
	end
	heartbeatConection = game:GetService("RunService").Heartbeat:Connect(function(step: number)
		if FIntReactSchedulerNumberOfLookbackFrames > 1 then
			if FFlagReactSchedulerLookbackUseRingBuffer then
				lookbackBuffer[lookbackIndex] = step * 1000
				lookbackIndex = lookbackIndex % FIntReactSchedulerNumberOfLookbackFrames + 1

				local totalFrameTime = 0
				local totalFrames = FIntReactSchedulerNumberOfLookbackFrames
				for i = 1, totalFrames do
					if lookbackBuffer[i] == nil then
						totalFrames = i - 1
						break
					end
					totalFrameTime += lookbackBuffer[i]
				end
				averageMillisecondsPerFrame = totalFrameTime / totalFrames
			else
				local nFrames = FIntReactSchedulerNumberOfLookbackFrames
				averageMillisecondsPerFrame = (averageMillisecondsPerFrame * (nFrames - 1) + step * 1000) / nFrames
			end

			targetMillisecondsPerFrame = math.clamp(
				averageMillisecondsPerFrame,
				desiredMillisecondsPerFrame,
				maxMillisecondsPerFrame
			)
		else
			targetMillisecondsPerFrame = math.clamp(
				step * 1000,
				desiredMillisecondsPerFrame,
				maxMillisecondsPerFrame
			)
		end
	end)
end

if FFlagReactSchedulerSetTargetMsByHeartbeatDelta then
	createHeartbeatConnection() -- inferred equivalent call
end

local function setFrameMarker()
	frameStartTime = getCurrentTime() -- inferred equivalent call
end

local yieldInterval = GetFIntReactSchedulerYieldInterval()
local deadline = 0

local function setSchedulerFlags(flags)
	if flags.yieldInterval ~= nil then
		yieldInterval = flags.yieldInterval
	end
	if flags.desiredFrameRate ~= nil then
		FIntReactSchedulerDesiredFrameRate = flags.desiredFrameRate
		resetFrameBudgets() -- inferred equivalent call
	end
	if flags.minimumFrameRate ~= nil then
		FIntReactSchedulerMinimumFrameRate = flags.minimumFrameRate
		resetFrameBudgets() -- inferred equivalent call
	end
	if flags.deferredWork ~= nil then
		FFlagReactSchedulerEnableDeferredWork = flags.deferredWork
	end
	if flags.heartbeatFrameMarker ~= nil then
		FFlagReactSchedulerSetFrameMarkerOnHeartbeatEnd = flags.heartbeatFrameMarker
	end
	if flags.targetMsByHeartbeatDelta ~= nil then
		FFlagReactSchedulerSetTargetMsByHeartbeatDelta = flags.targetMsByHeartbeatDelta
		if flags.targetMsByHeartbeatDelta then
			createHeartbeatConnection() -- inferred equivalent call
		elseif heartbeatConection then
			heartbeatConection:Disconnect()
			heartbeatConection = nil
			targetMillisecondsPerFrame = desiredMillisecondsPerFrame
		end
	end

	if flags.numberOfLookbackFrames ~= nil then
		FIntReactSchedulerNumberOfLookbackFrames = flags.numberOfLookbackFrames
	end
	if flags.lookbackUseRingBuffer ~= nil then
		FFlagReactSchedulerLookbackUseRingBuffer = flags.lookbackUseRingBuffer
	end
end

local function getSchedulerFlags()
	return {
		yieldInterval = yieldInterval,
		desiredFrameRate = FIntReactSchedulerDesiredFrameRate,
		minimumFrameRate = FIntReactSchedulerMinimumFrameRate,
		deferredWork = FFlagReactSchedulerEnableDeferredWork,
		heartbeatFrameMarker = FFlagReactSchedulerSetFrameMarkerOnHeartbeatEnd,
		targetMsByHeartbeatDelta = FFlagReactSchedulerSetTargetMsByHeartbeatDelta,
		numberOfLookbackFrames = FIntReactSchedulerNumberOfLookbackFrames,
		lookbackUseRingBuffer = FFlagReactSchedulerLookbackUseRingBuffer,
	}
end

local function doesBudgetRemain(): boolean -- 2 equivalent calls inferred from this helper
	local timeElapsed = getCurrentTime() - frameStartTime -- inferred equivalent call
	return targetMillisecondsPerFrame - timeElapsed > yieldInterval
end

local function shouldYieldToHost(): boolean
	return getCurrentTime() >= deadline -- inferred equivalent call
end

local function requestPaint() end

local function forceFrameRate(fps)
	if fps < 0 or fps > 125 then
		console.warn(
			"forceFrameRate takes a positive int between 0 and 125, forcing frame rates higher than 125 fps is not supported"
		)

		return
	end
	if fps > 0 then
		yieldInterval = math.floor(1000 / fps)
	else
		yieldInterval = 5
	end
end

local function performWorkUntilDeadline()
	if scheduledHostCallback ~= nil then
		local currentTime = getCurrentTime() -- inferred equivalent call
		deadline = currentTime + yieldInterval
		local hasTimeRemaining = true

		if
			FFlagReactSchedulerEnableDeferredWork
			and not FFlagReactSchedulerSetFrameMarkerOnHeartbeatEnd
			and not isDeferred
		then
			frameStartTime = currentTime
		end

		if FFlagReactSchedulerSetFrameMarkerOnHeartbeatEnd and isDeferred and not doesBudgetRemain() then -- inferred equivalent call
			hasTimeRemaining = false
		end

		local function doWork()
			local hasMoreWork = scheduledHostCallback(
				hasTimeRemaining,
				currentTime
			)
			if not hasMoreWork then
				isMessageLoopRunning = false
				scheduledHostCallback = nil
			elseif FFlagReactSchedulerEnableDeferredWork then
				if doesBudgetRemain() then -- inferred equivalent call
					isDeferred = true
					task.defer(performWorkUntilDeadline)
				else
					isDeferred = false
					task.delay(0, performWorkUntilDeadline)
					if FFlagReactSchedulerSetFrameMarkerOnHeartbeatEnd then
						task.defer(setFrameMarker)
					end
				end
			else
				task.delay(0, performWorkUntilDeadline)
			end

			return nil
		end

		local ok, result

		if ReactGlobals.__YOLO__ then
			result = doWork()
			ok = true
		else
			ok, result = xpcall(doWork, describeError)
		end

		if not ok then
			task.delay(0, performWorkUntilDeadline)
			if FFlagReactSchedulerSetFrameMarkerOnHeartbeatEnd then
				task.defer(setFrameMarker)
			end

			error(errorToString(result))
		end

		return
	end

	isMessageLoopRunning = false
end

local function wrapPerformWorkWithCoroutine(performWork) -- 1 equivalent call inferred from this helper
	local co = coroutine.create(function()
		while true do
			local wrapped = coroutine.wrap(performWork)
			local ok, result = pcall(wrapped)
			coroutine.yield(ok, result)
		end
	end)

	return function()
		local _, ok, result = coroutine.resume(co)

		if not ok then
			error(result)
		end
	end
end
performWorkUntilDeadline = wrapPerformWorkWithCoroutine(performWorkUntilDeadline) -- inferred equivalent call

local function requestHostCallback(callback)
	scheduledHostCallback = callback
	if not isMessageLoopRunning then
		isMessageLoopRunning = true

		task.delay(0, performWorkUntilDeadline)
		if FFlagReactSchedulerSetFrameMarkerOnHeartbeatEnd then
			task.defer(setFrameMarker)
		end
	end
end

local function cancelHostCallback()
	scheduledHostCallback = nil
end

local function requestHostTimeout(callback, seconds)
	taskTimeoutID = setTimeout(function()
		callback(getCurrentTime()) -- inferred equivalent call
	end, seconds)
end

local function cancelHostTimeout()
	clearTimeout(taskTimeoutID)
	taskTimeoutID = Object.None
end

return {
	requestHostCallback = requestHostCallback,
	cancelHostCallback = cancelHostCallback,
	requestHostTimeout = requestHostTimeout,
	cancelHostTimeout = cancelHostTimeout,
	shouldYieldToHost = shouldYieldToHost,
	requestPaint = requestPaint,
	getCurrentTime = getCurrentTime,
	forceFrameRate = forceFrameRate,
	setSchedulerFlags = setSchedulerFlags,
	getSchedulerFlags = getSchedulerFlags,
}