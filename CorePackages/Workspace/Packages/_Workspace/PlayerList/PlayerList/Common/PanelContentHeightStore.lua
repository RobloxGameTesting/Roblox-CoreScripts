local parent = script.Parent.Parent
local parent2 = parent.Parent

local Signals = require(parent2.Signals)

local signal, setBodyContentHeight = Signals.createSignal(0)

local function reset()
	setBodyContentHeight(0)
end

return {
	getBodyContentHeight = signal,
	setBodyContentHeight = setBodyContentHeight,
	reset = reset,
}