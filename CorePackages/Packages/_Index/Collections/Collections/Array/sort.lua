-- 4 of 4 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local Array = script.Parent
local Collections = Array.Parent
local Packages = Collections.Parent
local None = require(Collections.Object.None)
local ES7Types = require(Packages.ES7Types)

local function defaultSort(a, b): boolean
	return type(a) .. tostring(a) < type(b) .. tostring(b)
end

return function(array, compare)
	local wrappedCompare = defaultSort
	if compare ~= nil and compare ~= None then
		if typeof(compare) ~= "function" then
			error("invalid argument to Array.sort: compareFunction must be a function")
		end
		wrappedCompare = function(a, b): boolean
			local result = compare(a, b)
			if typeof(result) ~= "number" then
				error(("invalid result from compare function, expected number but got %s"):format(typeof(result)))
			end

			return result < 0
		end
	end
	table.sort(array, wrappedCompare)
	return array
end