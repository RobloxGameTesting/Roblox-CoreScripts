local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)

local signal, setCovering = Signals.createSignal(false)

return {
	getCovering = signal,
	setCovering = setCovering,
}