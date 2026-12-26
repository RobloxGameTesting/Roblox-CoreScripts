local AppChat = script:FindFirstAncestor("AppChat")

local parent = AppChat.Parent
local AppChatPerfTracker = require(AppChat.Telemetry.AppChatPerfTracker)
local AppChatPerfEvent = require(AppChat.Telemetry.AppChatPerfEvent)

local result = require(AppChat.Logger):new("ScrollIntervalTracker")
local Cryo = require(parent.Cryo)
local ScrollIntervalTracker = require(parent.ScrollIntervalTracker)
local RunService = game:GetService("RunService")

local minDistancePx = game:DefineFastInt("AppChatScrollPerfMinDistancePx", 50)
local stableFramesRequired = game:DefineFastInt("AppChatScrollPerfMinStableFrames", 5)
local defineFastFlag = game:DefineFastFlag("AppChatMigrateScrollIntervalTracker2", false)

local v = {
	minDistancePx = minDistancePx,
	stableFramesRequired = stableFramesRequired,
}

if defineFastFlag then
	local function createScrollIntervalTracker(debugName, p, p2, options)
		local function tryStart(p3)
			return AppChatPerfTracker.start(debugName, p3, p)
		end
		local function finish(p)
			AppChatPerfTracker.finish(debugName, p)
		end
		local joined = Cryo.Dictionary.join(v, { debugName = debugName }, options or {})
		return ScrollIntervalTracker.createScrollIntervalTracker(tryStart, finish, p, p2, joined)
	end

	return createScrollIntervalTracker
end

local function createScrollIntervalTracker(p, scrollingFrame, p2, options)
	local joined = Cryo.Dictionary.join(v, options or {})

	local flag = false

	local lastY
	local sum = 0

	local count = 0
	local v2

	local function resetStopDetection() -- 1 equivalent call inferred from this helper
		count = 0
		v2 = nil
	end

	local function resetStartDetection() -- 2 equivalent calls inferred from this helper
		lastY = nil
		sum = 0
	end

	local function stopInterval(p3: string) -- 2 equivalent calls inferred from this helper
		result:debug("Scroll: {} stopping (reason={})", p, p3)
		AppChatPerfTracker.finish(p, p2)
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
		result:debug("Scroll: {} starting", p)
		local result2 = AppChatPerfTracker.start(p, p2, scrollingFrame)
		if not result2 then
			return
		end

		flag = true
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

		local difference = math.abs(y - v2)
		if difference <= 0.5 then
			count += 1
		else
			count = 0
		end
		v2 = y

		if count >= joined.stableFramesRequired then
			stopInterval("stableFrames") -- inferred equivalent call
		end
	end)

	local function onScrollTick()
		local y = scrollingFrame.CanvasPosition.Y

		if flag then
			recordCanvasPositionChanged(y) -- inferred equivalent call
		elseif isPastMinScrollDistance(y) then -- inferred equivalent call
			tryStartInterval(y) -- inferred equivalent call
		end
	end

	local function cleanup()
		if renderSteppedConnection then
			renderSteppedConnection:Disconnect()
		end

		if flag then
			result:debug("Scroll: {} cleanup/unmount", p)
			stopInterval("cleanup") -- inferred equivalent call
		end
	end

	return {
		onScrollTick = onScrollTick,
		cleanup = cleanup,
	}
end

return createScrollIntervalTracker