-- 2 of 2 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local Array = script.Parent
local Packages = Array.Parent.Parent
local ES7Types = require(Packages.ES7Types)

local indexOf = require(script.Parent.indexOf)

return function(array, searchElement, fromIndex: number?): boolean
	return indexOf(array, searchElement, fromIndex) ~= -1
end