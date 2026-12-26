local ScrollIntervalTracker = script:FindFirstAncestor("ScrollIntervalTracker")
local parent = ScrollIntervalTracker.Parent

local Logger = require(ScrollIntervalTracker.Logger)
local Cryo = require(parent.Cryo)

local FFlagAXIntervalPerformanceTrackerScrollLengthVelocityLabels = require(parent.SharedFlags).FFlagAXIntervalPerformanceTrackerScrollLengthVelocityLabels

local RunService = game:GetService("RunService")

local v = {
	minDistancePx = 50,
	stableFramesRequired = 5,
}

local function createScrollIntervalTracker(callback, callback2, scrollingFrame, p, options)
	local joined = Cryo.Dictionary.join(v, options or {})

	local flag = false

	local lastY
	local sum = 0

	local count = 0
	local v2

	local state

	local function startMotion(previousPositionY: number) -- 1 equivalent call inferred from this helper
		local now = tick()
		state = {
			startTime = now,
			previousTime = now,
			previousPositionY = previousPositionY,
			lastMovingTime = now,
			distanceScreens = 0,
		}
	end

	local function recordMotion(state, previousPositionY: number)
		local now = tick()
		local difference = math.abs(previousPositionY - state.previousPositionY)
		local elapsed = now - state.previousTime

		local lastFrameTime = state.lastFrameTime
		if lastFrameTime then
			local max = math.max(now - lastFrameTime, state.lastFrameGapSeconds or 0)
			elapsed = math.min(elapsed, max)
		end
		state.previousPositionY = previousPositionY
		state.previousTime = now
		if difference == 0 then
			return
		end
		local y = scrollingFrame.AbsoluteWindowSize.Y
		if y <= 0 then
			state.lastMovingTime = now
			state.distanceScreens = nil
			return
		end
		local ratio = difference / y

		if ratio > 2 and (elapsed <= 0 or ratio / elapsed > 20) then
			return
		end
		state.lastMovingTime = now
		local distanceScreens = state.distanceScreens
		if distanceScreens then
			state.distanceScreens = distanceScreens + ratio
		end
	end

	local function takeMotion() -- 1 equivalent call inferred from this helper
		local previousState = state
		state = nil
		if not previousState then
			return nil
		end
		return {
			movingSeconds = previousState.lastMovingTime - previousState.startTime,
			distanceScreens = previousState.distanceScreens,
		}
	end

	local function resetStopDetection() -- 1 equivalent call inferred from this helper
		count = 0
		v2 = nil
	end

	local function resetStartDetection() -- 2 equivalent calls inferred from this helper
		lastY = nil
		sum = 0
	end

	local function stopInterval(p2: string)
		Logger:debug("Scroll {} stopping (reason={})", joined.debugName, p2)
		if FFlagAXIntervalPerformanceTrackerScrollLengthVelocityLabels then
			local result = takeMotion() -- inferred equivalent call
			if result then
				callback2(p, result)
			else
				callback2(p)
			end
		else
			callback2(p)
		end
		flag = false
		resetStopDetection() -- inferred equivalent call
		resetStartDetection() -- inferred equivalent call
	end

	local function recordCanvasPositionChanged(y: number) -- 2 equivalent calls inferred from this helper
		count = 0
		v2 = y
	end

	local function isPastMinScrollDistance(y: number): boolean -- 1 equivalent call inferred from this helper
		if lastY ~= nil then
			sum += math.abs(y - lastY)
		end
		lastY = y
		return sum >= joined.minDistancePx
	end

	local function tryStartInterval(y: number) -- 1 equivalent call inferred from this helper
		Logger:debug("Scroll {} starting", joined.debugName)
		local result = callback(p)
		if not result then
			return
		end

		flag = true
		if FFlagAXIntervalPerformanceTrackerScrollLengthVelocityLabels and joined.trackMotion then
			startMotion(y) -- inferred equivalent call
		end
		resetStartDetection() -- inferred equivalent call
		recordCanvasPositionChanged(y) -- inferred equivalent call
	end

	local renderSteppedConnection = RunService.RenderStepped:Connect(function()
		if not flag then
			return
		end

		local y = scrollingFrame.CanvasPosition.Y
		if v2 == nil then
			v2 = y
			count = 0
			return
		end

		local currentState = state
		if FFlagAXIntervalPerformanceTrackerScrollLengthVelocityLabels and currentState then
			local now = tick()
			local lastFrameTime = currentState.lastFrameTime
			if lastFrameTime then
				currentState.lastFrameGapSeconds = now - lastFrameTime
			end
			currentState.lastFrameTime = now
		end

		local difference = math.abs(y - v2)
		if difference <= 0.5 then
			count += 1
		else
			count = 0
		end
		v2 = y

		if count >= joined.stableFramesRequired then
			stopInterval("stableFrames")
		end
	end)

	local function onScrollTick()
		local y = scrollingFrame.CanvasPosition.Y

		if flag then
			recordCanvasPositionChanged(y) -- inferred equivalent call

			if FFlagAXIntervalPerformanceTrackerScrollLengthVelocityLabels and state then
				recordMotion(state, y)
			end
		elseif isPastMinScrollDistance(y) then -- inferred equivalent call
			tryStartInterval(y) -- inferred equivalent call
		end
	end

	local function cleanup()
		if renderSteppedConnection then
			renderSteppedConnection:Disconnect()
		end

		if flag then
			Logger:debug("Scroll {} cleanup/unmount", joined.debugName)
			stopInterval("cleanup")
		end
	end

	return {
		onScrollTick = onScrollTick,
		cleanup = cleanup,
	}
end

return createScrollIntervalTracker