local function createPlaybackToggleIndicatorMachine(p, data)
	local phase = "hidden"

	local fn

	local function clearTimer() -- 2 equivalent calls inferred from this helper
		if fn ~= nil then
			fn()
			fn = nil
		end
	end

	local function onExitElapsed()
		fn = nil
		phase = "hidden"
		data.setMounted(false)
	end

	local function beginExit()
		fn = nil
		phase = "exiting"
		data.animate("exit")
		fn = data.schedule(p.exitDurationMs, onExitElapsed)
	end

	local function armDwell() -- 1 equivalent call inferred from this helper
		clearTimer() -- inferred equivalent call

		fn = data.schedule(p.dwellMs, beginExit)
	end

	local function notifyUserToggle()
		if phase == "hidden" then
			phase = "shown"
			data.setMounted(true)
			data.animate("enter")
		elseif phase == "exiting" then
			phase = "shown"
			data.animate("enter")
		end
		armDwell() -- inferred equivalent call
	end

	local function dispose()
		clearTimer() -- inferred equivalent call
	end

	return {
		notifyUserToggle = notifyUserToggle,
		getPhase = function()
			return phase
		end,
		dispose = dispose,
	}
end

return createPlaybackToggleIndicatorMachine