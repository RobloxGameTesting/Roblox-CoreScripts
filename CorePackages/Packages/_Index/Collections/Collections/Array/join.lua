-- 2 of 2 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local Array = script.Parent
local Packages = Array.Parent.Parent
local types = require(Packages.ES7Types)

local map = require(Array.map)

return function(arr, separator: string?): string
	if #arr == 0 then
		return ""
	end

	local stringifiedArray = map(arr, function(p)
		return tostring(p)
	end)

	return table.concat(stringifiedArray, separator or ",")
end