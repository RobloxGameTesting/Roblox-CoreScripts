-- 2 of 2 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local Array = script.Parent.Parent
local Packages = Array.Parent.Parent
local ES7Types = require(Packages.ES7Types)

return function(value, mapFn, thisArg)
	local array

	if mapFn then
		array = {}
		for i, v in value do
			if thisArg ~= nil then
				array[i] = mapFn(thisArg, v, i)
			else
				array[i] = mapFn(v, i)
			end
		end
	else
		array = {}
		for i, v in value do
			array[i] = v
		end
	end

	return array
end