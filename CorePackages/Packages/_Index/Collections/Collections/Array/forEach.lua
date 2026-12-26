-- 2 of 2 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local __DEV__ = _G.__DEV__
local Array = script.Parent
local Packages = Array.Parent.Parent
local ES7Types = require(Packages.ES7Types)

return function(kValues, callback, thisArg)
	if __DEV__ then
		if typeof(kValues) ~= "table" then
			error(string.format("Array.forEach called on %s", typeof(kValues)))
		end
		if typeof(callback) ~= "function" then
			error("callback is not a function")
		end
	end

	local len = #kValues
	local k = 1

	while len >= k do
		local kValue = kValues[k]

		if thisArg ~= nil then
			callback(thisArg, kValue, k, kValues)
		else
			callback(kValue, k, kValues)
		end

		if len > #kValues then
			len = #kValues
		end
		k += 1
	end
end