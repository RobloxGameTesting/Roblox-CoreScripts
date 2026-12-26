-- 2 of 2 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local __DEV__ = _G.__DEV__
local Array = script.Parent
local Packages = Array.Parent.Parent
local isArray = require(Array.isArray)
local ES7Types = require(Packages.ES7Types)

local function concat(source, ...)
	local array
	local elementCount = 0
	local elementCount2

	if isArray(source) then
		array = table.clone(source)
		elementCount2 = #source
	else
		elementCount2 = elementCount + 1
		array = {}
		array[elementCount2] = source
	end

	for i = 1, select("#", ...) do
		local value = select(i, ...)
		local valueType = typeof(value)
		if value ~= nil then
			if valueType == "table" then
				if __DEV__ and not isArray(value) then
					error("Array.concat(...) only works with array-like tables but it received an object-like table.\nYou can avoid this error by wrapping the object-like table into an array. Example: `concat({1, 2}, {a = true})` should be `concat({1, 2}, { {a = true} }`")
				end

				for k = 1, #value do
					elementCount2 += 1
					array[elementCount2] = value[k]
				end
			else
				elementCount2 += 1
				array[elementCount2] = value
			end
		end
	end
	return array
end

return concat