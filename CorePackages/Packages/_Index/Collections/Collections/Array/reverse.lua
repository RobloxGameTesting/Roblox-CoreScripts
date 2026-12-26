-- 2 of 2 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local Array = script.Parent
local Packages = Array.Parent.Parent
local ES7Types = require(Packages.ES7Types)

return function(list)
	local count = #list
	local i = 1
	while count > i do
		list[i], list[count] = list[count], list[i]
		i += 1
		count -= 1
	end
	return list
end