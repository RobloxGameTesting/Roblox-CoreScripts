local Package = script.Parent.Parent

local Types = require(Package.util.Types)
local getFIntUGCValidationMaxMsPerFrame = require(Package.flags.getFIntUGCValidationMaxMsPerFrame)

local v = getFIntUGCValidationMaxMsPerFrame() / 1000

return function(state)
	if state.shouldYield and tick() - state.lastTickSeconds >= v then
		task.wait()
		state.lastTickSeconds = tick()
	end
end