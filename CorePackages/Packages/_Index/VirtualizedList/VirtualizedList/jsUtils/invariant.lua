-- 1 of 2 functions is the same as in Shared 17.3.14 (Roblox/react-luau, MIT) and takes its names from there; others: the main chunk

local parent = script.Parent.Parent.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Error = LuauPolyfill.Error

local function invariant(condition, format, ...)
	if not condition then
		error(Error(string.format(format, ...)))
	end
end

return invariant