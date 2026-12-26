local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local LuauPolyfill = require(parent2.LuauPolyfill)

local Context = {}

local slot = require(script.Parent.slot)
local Slot = slot.Slot
Context.Slot = Slot

local bind, noContext = Slot.bind, Slot.noContext
Context.bind = bind
Context.noContext = noContext

local setTimeout = LuauPolyfill.setTimeout
local function setTimeoutWithContext(callback, timeoutWithContext: number)
	return setTimeout(bind(callback), timeoutWithContext)
end

Context.setTimeout = setTimeoutWithContext

return Context