-- 1 of 1 functions is the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and takes its names from there

return function(value1, value2): boolean
	if value1 == value2 then
		return value1 ~= 0 or 1 / value1 == 1 / value2
	end
	return value1 ~= value1 and value2 ~= value2
end