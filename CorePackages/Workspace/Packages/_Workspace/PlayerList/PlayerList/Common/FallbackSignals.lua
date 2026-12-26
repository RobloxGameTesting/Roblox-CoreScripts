local parent = script.Parent.Parent
local parent2 = parent.Parent

local Signals = require(parent2.Signals)

local signal = Signals.createSignal(false)

return { getHasActiveLeaderboard = signal }