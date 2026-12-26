local parent = script.Parent.Parent
local parent2 = parent.Parent
local LuauPolyfill = require(parent2.LuauPolyfill)

return { objectEntries = LuauPolyfill.Object.entries }