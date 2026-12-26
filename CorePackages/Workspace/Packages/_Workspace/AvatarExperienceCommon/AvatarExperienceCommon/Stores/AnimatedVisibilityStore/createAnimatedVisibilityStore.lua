local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local Signals = require(parent.Signals)
local Otter = require(parent.Otter)

local v = {
	dampingRatio = 1,
	frequency = 3,
	restingVelocityLimit = 0.1,
	restingPositionLimit = 0.1,
}

local function createAnimatedVisibilityStore(value: number?)
	local v2 = value or 1

	local signal, fn = Signals.createSignal(v2)

	local signal2, fn2 = Signals.createSignal(false)

	local signal3, fn3 = Signals.createSignal(v2 > 0.5)

	local singleMotor = Otter.createSingleMotor(v2)
	local v3 = v

	singleMotor:onStep(function(p)
		fn(p)
	end)

	singleMotor:onComplete(function()
		fn2(false)
	end)

	local function show()
		fn3(true)
		fn2(true)
		singleMotor:setGoal(Otter.spring(1, v3))
	end

	local function hide()
		fn3(false)
		fn2(true)
		singleMotor:setGoal(Otter.spring(0, v3))
	end

	local function destroy()
		singleMotor:destroy()
	end

	return {
		getVisibilityRatio = signal,
		getIsVisible = signal3,
		getIsAnimating = signal2,
		show = show,
		hide = hide,
		destroy = destroy,
	}
end

return createAnimatedVisibilityStore