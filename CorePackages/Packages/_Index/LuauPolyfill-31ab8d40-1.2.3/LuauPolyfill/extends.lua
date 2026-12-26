-- 3 of 3 functions are the same as in LuauPolyfill 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

return function(parent, childName, constructor)
	local Child = {}
	Child.__index = Child
	function Child:__tostring()
		return getmetatable(parent).__tostring(self)
	end

	local mt = {}

	function Child.new(...)
		local self = {}
		constructor(self, ...)
		return setmetatable(self, Child)
	end

	if typeof(getmetatable(parent)) == "table" and getmetatable(parent).__call then
		function mt:__call(...)
			return Child.new(...)
		end
	end

	mt.__index = parent
	function mt:__tostring()
		if self == Child then
			return tostring(childName)
		end
		return getmetatable(parent).__tostring(self)
	end

	setmetatable(Child, mt)

	return Child
end