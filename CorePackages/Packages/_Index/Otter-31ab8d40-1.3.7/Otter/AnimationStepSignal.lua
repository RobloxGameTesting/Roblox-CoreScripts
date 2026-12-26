-- 5 of 5 functions are the same as in Otter 1.3.7 (Roblox/otter, MIT) and take their names from there

local RunService = game:GetService("RunService")

local boundCallbacks = {}
local MockAnimationStepSignal = {
	Connect = function(_, callback)
		boundCallbacks[callback] = true
		return {
			Disconnect = function()
				boundCallbacks[callback] = nil
			end,
		}
	end,
	Fire = function(_, dt: number)
		for callback, _ in boundCallbacks do
			callback(dt)
		end
	end,
}

local AnimationStepSignal = {}

function AnimationStepSignal.Connect(_, callback)
	if _G.__OTTER_MOCK_ANIMATION_STEP_SIGNAL__ then
		return MockAnimationStepSignal:Connect(callback)
	end

	return RunService.RenderStepped:Connect(callback)
end
function AnimationStepSignal.Fire(_, delta: number?)
	if _G.__OTTER_MOCK_ANIMATION_STEP_SIGNAL__ then
		MockAnimationStepSignal:Fire(delta or 1 / 60)
	else
		error("Cannot manually fire real animation step signal")
	end
end

return AnimationStepSignal