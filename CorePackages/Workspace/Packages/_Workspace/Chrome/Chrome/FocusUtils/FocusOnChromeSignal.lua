local parent = script.Parent.Parent
local parent2 = parent.Parent

local AppCommonLib = require(parent2.AppCommonLib)
local Signal = AppCommonLib.Signal

local signal = Signal.new()

return signal