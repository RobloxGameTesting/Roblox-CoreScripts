local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local Signals = require(parent2.Signals)

local InputMode = require(parent.InputMode)

return function()
	local signal, fn = Signals.createSignal((InputMode.last()))
	local signal2, fn2 = Signals.createSignal((InputMode.preferred()))

	InputMode.connect(function()
		fn((InputMode.last()))
		fn2((InputMode.preferred()))
	end)

	return {
		getLastInputType = signal,
		getPreferredInputType = signal2,
	}
end