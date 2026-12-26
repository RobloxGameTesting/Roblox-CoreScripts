-- 2 of 2 functions are the same as in InputHandlers 2.2.0 (Roblox/focus-navigation, MIT) and take their names from there

local Packages = script.Parent.Parent
local FocusNavigation = require(Packages.FocusNavigation)

local handleInput = require(script.Parent.handleInput)

local function onLongPress(durationSeconds: number, onHoldForDuration, onHoldStep)
	return handleInput({
		hold = {
			durationSeconds = durationSeconds,
			onComplete = onHoldForDuration,
			onStep = onHoldStep,
		},
	})
end

return onLongPress