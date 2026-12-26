-- 2 of 2 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local Array = script.Parent.Parent
local Packages = Array.Parent.Parent
local ES7Types = require(Packages.ES7Types)

return function(value: string, mapFn, thisArg)
	local valueStringLength = #value
	local array = table.create(valueStringLength)
	if mapFn then
		for i = 1, valueStringLength do
			if thisArg ~= nil then
				array[i] = mapFn(thisArg, string.sub(value, i, i), i)
			else
				array[i] = mapFn(string.sub(value, i, i), i)
			end
		end
	else
		for i = 1, valueStringLength do
			array[i] = string.sub(value, i, i)
		end
	end

	return array
end