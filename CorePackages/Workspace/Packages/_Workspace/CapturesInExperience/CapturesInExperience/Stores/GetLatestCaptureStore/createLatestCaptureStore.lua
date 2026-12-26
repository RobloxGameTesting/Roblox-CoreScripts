local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local Signals = require(parent2.Signals)

local Types = require(parent.Types)

local function createLatestCaptureStore()
	local signal, fn = Signals.createSignal(nil)
	local signal2, fn2 = Signals.createSignal(nil)

	return {
		getLatestCapture = signal,
		getLatestCaptureFilePath = signal2,
		setLatestCapture = function(p, latestCapture: string?)
			fn2(latestCapture)
			fn(p)
		end,
		clearLatestCapture = function()
			fn2(nil)
			fn(nil)
		end,
	}
end

return createLatestCaptureStore