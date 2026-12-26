-- 5 of 5 functions are the same as in ReactOtter 1.3.7 (Roblox/otter, MIT) and take their names from there

local Packages = script.Parent.Parent
local React = require(Packages.React)
local Otter = require(Packages.Otter)

local function useMotor(initialValue, onStep, onComplete)
	local motor = React.useRef(nil)
	local boundSetGoal = React.useRef(nil)

	if not motor.current then
		local newMotor = if typeof(initialValue) == "number"
			then Otter.createSingleMotor(initialValue)
			else Otter.createGroupMotor(initialValue)

		function boundSetGoal.current(goal)
			newMotor:setGoal(goal)
		end
		motor.current = newMotor
	end

	React.useEffect(function()
		local disconnectOnComplete
		local disconnectOnStep
		if motor.current then
			if onComplete then
				disconnectOnComplete = motor.current:onComplete(onComplete)
			end
			disconnectOnStep = motor.current:onStep(onStep)
		end
		return function()
			if disconnectOnComplete then
				disconnectOnComplete()
			end
			if disconnectOnStep then
				disconnectOnStep()
			end
		end
	end, { onStep, onComplete })

	React.useEffect(function()
		return function()
			if motor.current then
				motor.current:destroy()
				motor.current = nil
			end
		end
	end, { motor.current })

	return boundSetGoal.current
end

return useMotor