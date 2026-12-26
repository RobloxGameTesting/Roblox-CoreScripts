-- 3 of 3 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local Object = script.Parent
local Packages = Object.Parent.Parent

local ES7Types = require(Packages.ES7Types)

local function preventExtensions(t)
	local name = tostring(t)

	return setmetatable(t, {
		__newindex = function(self, key, value)
			local message = ("%q (%s) is not a valid member of %s"):format(tostring(key), typeof(key), name)

			error(message, 2)
		end,
		__metatable = false,
	})
end

return preventExtensions