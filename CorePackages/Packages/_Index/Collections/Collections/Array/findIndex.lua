-- 2 of 2 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local Array = script.Parent
local Packages = Array.Parent.Parent
local ES7Types = require(Packages.ES7Types)

return function(array, predicate): number
	for i = 1, #array do
		local element = array[i]
		if predicate(element, i, array) then
			return i
		end
	end
	return -1
end