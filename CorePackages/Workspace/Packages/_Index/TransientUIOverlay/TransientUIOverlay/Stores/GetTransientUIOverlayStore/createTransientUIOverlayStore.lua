local TransientUIOverlay = script:FindFirstAncestor("TransientUIOverlay")
local parent = TransientUIOverlay.Parent

local Signals = require(parent.Signals)

local Types = require(TransientUIOverlay.Types)

local function createTransientUIOverlayStore()
	local signal, fn = Signals.createSignal(nil)
	local signal2, fn2 = Signals.createSignal(nil)
	local signal3, fn3 = Signals.createSignal(nil)
	local signal4, fn4 = Signals.createSignal(0)

	local function setTimer(thread: thread?) -- 3 equivalent calls inferred from this helper
		fn3(thread)
	end

	local function cancelTimer() -- 2 equivalent calls inferred from this helper
		local thread = signal3(false)
		if thread then
			task.cancel(thread)
			setTimer(nil) -- inferred equivalent call
		end
	end

	local function displaySnackbar(p, duration: number)
		cancelTimer() -- inferred equivalent call
		fn(p)
		setTimer(task.delay(duration, function() -- inferred equivalent call
			setTimer(nil) -- inferred equivalent call
			fn(nil)
		end))
	end

	local function displayDialog(p)
		fn4(signal4(false) + 1)
		fn2(p)
	end

	local function clearSnackbar()
		cancelTimer() -- inferred equivalent call
		fn(nil)
	end

	local function clearDialog()
		fn2(nil)
	end

	return {
		currentSnackbar = signal,
		currentDialog = signal2,
		dialogPresentationId = signal4,
		displaySnackbar = displaySnackbar,
		displayDialog = displayDialog,
		clearSnackbar = clearSnackbar,
		clearDialog = clearDialog,
	}
end

return createTransientUIOverlayStore