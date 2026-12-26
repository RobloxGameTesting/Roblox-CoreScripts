-- 2 of 2 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local Array = script.Parent
local Packages = Array.Parent.Parent
local ES7Types = require(Packages.ES7Types)

return function(items, callback, thisArg): boolean
	if typeof(items) ~= "table" then
		error(string.format("Array.some called on %s", typeof(items)))
	end
	if typeof(callback) ~= "function" then
		error("callback is not a function")
	end

	for i, value in items do
		if thisArg ~= nil then
			if value ~= nil and callback(thisArg, value, i, items) then
				return true
			end
		elseif value ~= nil and callback(value, i, items) then
			return true
		end
	end

	return false
end