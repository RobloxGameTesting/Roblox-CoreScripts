-- 2 of 2 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local Object = script.Parent
local Packages = Object.Parent.Parent

local ES7Types = require(Packages.ES7Types)

return function(value)
	if value == nil then
		error("cannot extract values from a nil value")
	end
	local valueType = typeof(value)

	local array
	if valueType == "table" then
		array = {}
		for _, keyValue in pairs(value) do
			table.insert(array, keyValue)
		end
	elseif valueType == "string" then
		local valueStringLength = value:len()
		array = table.create(valueStringLength)
		for i = 1, valueStringLength do
			array[i] = value:sub(i, i)
		end
	end

	return array
end