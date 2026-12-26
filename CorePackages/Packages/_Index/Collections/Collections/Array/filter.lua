-- 2 of 2 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local __DEV__ = _G.__DEV__
local Array = script.Parent
local Packages = Array.Parent.Parent
local ES7Types = require(Packages.ES7Types)

return function(kValues, callback, thisArg)
	if __DEV__ then
		if typeof(kValues) ~= "table" then
			error(string.format("Array.filter called on %s", typeof(kValues)))
		end
		if typeof(callback) ~= "function" then
			error("callback is not a function")
		end
	end

	local len = #kValues
	local res = {}
	local index = 1

	if thisArg == nil then
		for i = 1, len do
			local kValue = kValues[i]
			if kValue ~= nil and callback(kValue, i, kValues) then
				res[index] = kValue
				index += 1
			end
		end
	else
		for i = 1, len do
			local kValue = kValues[i]
			if kValue ~= nil and callback(thisArg, kValue, i, kValues) then
				res[index] = kValue
				index += 1
			end
		end
	end

	return res
end