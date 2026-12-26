-- 2 of 2 functions are the same as in ReactOtter 1.3.7 (Roblox/otter, MIT) and take their names from there

local Packages = script.Parent.Parent
local React = require(Packages.React)

local Otter = require(Packages.Otter)

local useMotor = require(script.Parent.useMotor)

local function useAnimatedBinding(initialValue, onComplete)
	local value, setValue = React.useBinding(initialValue)
	local setGoal = useMotor(initialValue, setValue, onComplete)

	return value, setGoal
end

return useAnimatedBinding