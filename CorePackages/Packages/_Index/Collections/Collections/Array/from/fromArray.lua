-- 2 of 2 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local Array = script.Parent.Parent
local Packages = Array.Parent.Parent
local ES7Types = require(Packages.ES7Types)

return function(value, mapFn, thisArg)
	local array

	if mapFn then
		local arrayLength = #value
		array = table.create(arrayLength)
		for i = 1, arrayLength do
			if thisArg ~= nil then
				array[i] = mapFn(thisArg, value[i], i)
			else
				array[i] = mapFn(value[i], i)
			end
		end
	else
		array = table.clone(value)
	end

	return array
end