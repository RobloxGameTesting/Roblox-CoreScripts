local InExperienceCloudPlay = script:FindFirstAncestor("InExperienceCloudPlay")

local CloudPlayTelemetry = require(InExperienceCloudPlay.CloudPlayTelemetry)
local getCloudClientService = require(InExperienceCloudPlay.getCloudClientService)

local function getSecondsLeft() -- 2 equivalent calls inferred from this helper
	local cloudClientService = getCloudClientService()
	if not cloudClientService or cloudClientService.SessionTimeLimit <= 0 then
		return nil
	end
	return cloudClientService.SessionTimeLimit - cloudClientService:GetSessionElapsedTime()
end

local function hasTimeRunOut(): boolean -- 2 equivalent calls inferred from this helper
	local secondsLeft = getSecondsLeft() -- inferred equivalent call
	return secondsLeft ~= nil and secondsLeft <= 0
end

local function createRestyleSessionTelemetry()
	local count = 0
	local flag = false
	local done = false
	local toggleCount = 0
	local popoverOpenCount = 0
	local now
	local lastValue
	local startTime
	local sum = 0
	local thread

	local function sendSummary(endReason)
		if done or not flag then
			return
		end
		done = true
		CloudPlayTelemetry.logRestyleSessionSummary({
			endReason = endReason,
			filterEnabledAtEnd = lastValue == true,
			secondsWithFilterOff = sum + (if startTime then os.clock() - startTime else 0),
			toggleCount = toggleCount,
			popoverOpenCount = popoverOpenCount,
		})
	end

	local restyleSessionTelemetry = {}

	local function scheduleExpiry()
		if thread then
			task.cancel(thread)
			thread = nil
		end
		local secondsLeft = getSecondsLeft() -- inferred equivalent call
		if not secondsLeft or done then
			return
		end
		thread = task.delay(math.max(0, secondsLeft), function()
			thread = nil
			if hasTimeRunOut() then -- inferred equivalent call
				restyleSessionTelemetry.timerExpired()
			else
				scheduleExpiry()
			end
		end)
	end

	function restyleSessionTelemetry.mount()
		count += 1
		return function()
			count -= 1

			restyleSessionTelemetry.popoverClosed("hidden")

			task.defer(function()
				if count == 0 then
					sendSummary(hasTimeRunOut() and "timer_expired" or "left_early") -- inferred equivalent call
				end
			end)
		end
	end

	function restyleSessionTelemetry.chipShown()
		if flag then
			return
		end
		flag = true
		CloudPlayTelemetry.logRestyleChipShown()

		local cloudClientService = getCloudClientService()
		if cloudClientService then
			cloudClientService:GetPropertyChangedSignal("SessionTimeLimit"):Connect(scheduleExpiry)
		end
		scheduleExpiry()
	end

	function restyleSessionTelemetry.popoverOpened()
		if now then
			return
		end
		now = os.clock()
		popoverOpenCount += 1
		CloudPlayTelemetry.logRestylePopoverOpened()
	end

	function restyleSessionTelemetry.popoverClosed(p)
		local startTime = now
		if not startTime then
			return
		end
		now = nil
		CloudPlayTelemetry.logRestylePopoverClosed(p, (os.clock() - startTime) * 1000)
	end

	function restyleSessionTelemetry.toggled(flag: boolean)
		toggleCount += 1
		CloudPlayTelemetry.logRestyleToggled(flag, toggleCount)
	end

	function restyleSessionTelemetry.filterChanged(flag: boolean)
		if lastValue == flag then
			return
		end
		lastValue = flag
		if flag then
			if startTime then
				sum += os.clock() - startTime
				startTime = nil
			end
		else
			startTime = os.clock()
		end
	end

	function restyleSessionTelemetry.timerExpired()
		sendSummary("timer_expired")
	end

	return restyleSessionTelemetry
end

return createRestyleSessionTelemetry