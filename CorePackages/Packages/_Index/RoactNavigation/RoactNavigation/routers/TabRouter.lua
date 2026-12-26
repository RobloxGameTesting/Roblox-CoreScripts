-- 1 of 2 functions is the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and takes its names from there; others: the main chunk

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local LuauPolyfill = require(parent3.LuauPolyfill)
local Object = LuauPolyfill.Object

local SwitchRouter = require(parent.SwitchRouter)
local BackBehavior = require(parent2.BackBehavior)

return function(routeArray, config)
	local switchConfig = {
		resetOnBlur = false,
		backBehavior = BackBehavior.InitialRoute,
	}

	if config then
		switchConfig = Object.assign(switchConfig, config)
	end

	return SwitchRouter(routeArray, switchConfig)
end