local parent = script.Parent.Parent
local LuauPolyfill = require(parent.LuauPolyfill)

local flowtypesroblox = require(script.Parent["flowtypes.roblox"])

return {
	DiscreteEvent = 0,
	UserBlockingEvent = 1,
	ContinuousEvent = 2,
}