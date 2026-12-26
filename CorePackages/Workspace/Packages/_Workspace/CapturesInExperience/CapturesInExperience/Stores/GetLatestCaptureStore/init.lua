local parent = script.Parent.Parent
local parent2 = parent.Parent

local Signals = require(parent2.Signals)

local createLatestCaptureStore = require(script.createLatestCaptureStore)

return Signals.createComputed(function(_)
	return createLatestCaptureStore()
end)