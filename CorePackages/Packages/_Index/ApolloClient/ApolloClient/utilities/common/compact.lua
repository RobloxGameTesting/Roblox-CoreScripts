local Compact = {}
local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local LuauPolyfill = require(parent2.LuauPolyfill)
local Object = LuauPolyfill.Object
function Compact.compact(...)
	local v = {}

	return Object.assign(v, ...)
end

return Compact