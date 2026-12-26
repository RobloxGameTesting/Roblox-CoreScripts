-- 6 of 6 functions are the same as in InputHandlers 2.2.0 (Roblox/focus-navigation, MIT) and take their names from there

local Packages = script.Parent.Parent
local FocusNavigation = require(Packages.FocusNavigation)

local Heartbeat = require(script.Parent.Heartbeat)

local function cancellableDelay(duration, callback)
	local isCancelled = false
	task.delay(duration, function()
		if not isCancelled then
			callback()
		end
	end)
	return {
		cancel = function()
			isCancelled = true
		end,
	}
end

local function handleInput(config)
	local hold = config.hold
	local holdCompleteTask
	local holdStepConnection

	local receivedPress = false

	local function clearHeldState() -- 4 equivalent calls inferred from this helper
		if holdCompleteTask then
			holdCompleteTask.cancel()
			holdCompleteTask = nil
		end
		if holdStepConnection then
			holdStepConnection:Disconnect()
			holdStepConnection = nil
		end
		receivedPress = false
	end

	return function(event)
		local eventData = event.eventData
		local immediateDispatch = eventData and eventData.immediateDispatch or false
		receivedPress = immediateDispatch or receivedPress

		local inputState = if eventData then eventData.UserInputState else nil

		if inputState == Enum.UserInputState.Begin then
			if config.onPress then
				config.onPress(event)
			end
			clearHeldState() -- inferred equivalent call

			if hold then
				if immediateDispatch then
					hold.onComplete()
				else
					holdCompleteTask = cancellableDelay(hold.durationSeconds, function()
						if not hold.allowReleaseAfterHold then
							receivedPress = false
						end
						hold.onComplete()
						if holdStepConnection then
							holdStepConnection:Disconnect()
							holdStepConnection = nil
						end
					end)
					holdStepConnection = if hold.onStep then Heartbeat:Connect(hold.onStep) else nil
				end
			end

			if immediateDispatch then
				clearHeldState() -- inferred equivalent call
			else
				receivedPress = true
			end
		end

		if inputState == Enum.UserInputState.End then
			if config.onRelease and receivedPress then
				config.onRelease(event)
			end
			clearHeldState() -- inferred equivalent call
		end

		if inputState == Enum.UserInputState.Cancel then
			clearHeldState() -- inferred equivalent call
		end
	end
end

return handleInput