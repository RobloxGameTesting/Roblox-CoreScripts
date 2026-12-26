local parent = script.Parent.Parent
local LuauPolyfill = require(parent.LuauPolyfill)

local Symbol = LuauPolyfill.Symbol

local IsAsyncIterable = {}
function IsAsyncIterable.isAsyncIterable(dict)
	local asyncIterator = Symbol.asyncIterator

	return typeof(dict) == "table"
		and dict ~= nil
		and asyncIterator
		and dict[asyncIterator]
		and typeof(dict[asyncIterator]) == "function"
end

return IsAsyncIterable