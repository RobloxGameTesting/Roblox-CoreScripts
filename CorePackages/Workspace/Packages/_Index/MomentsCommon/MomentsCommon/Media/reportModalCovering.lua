local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local Signals = require(parent.Signals)

local signal, setCovering = Signals.createSignal(false)

return {
	getCovering = signal,
	setCovering = setCovering,
}