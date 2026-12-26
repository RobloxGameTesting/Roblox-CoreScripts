-- 1 of 1 functions is the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and takes its names from there

return function(name)
	assert(type(name) == "string", "Symbols must be created using a string name!")

	local self = newproxy(true)

	getmetatable(self).__tostring = function()
		return name
	end

	return self
end