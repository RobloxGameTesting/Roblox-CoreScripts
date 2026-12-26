-- 2 of 2 functions are the same as in Boolean 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local Packages = script.Parent.Parent
local Number = require(Packages.Number)

return function(val): boolean
	return not not val and val ~= 0 and val ~= "" and not Number.isNaN(val)
end