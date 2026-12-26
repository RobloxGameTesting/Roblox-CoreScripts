-- 2 of 2 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local __DEV__ = _G.__DEV__
local Array = script.Parent
local Packages = Array.Parent.Parent
local isArray = require(Array.isArray)
local ES7Types = require(Packages.ES7Types)

return function(value)
	if __DEV__ and not isArray(value) then
		error(string.format("Array.shift called on non-array %s", typeof(value)))
	end

	if #value > 0 then
		return table.remove(value, 1)
	end
	return nil
end