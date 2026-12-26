-- 3 of 3 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local Collections = script.Parent
local Packages = Collections.Parent

local ES7Types = require(Packages.ES7Types)

local WeakMap = {}
WeakMap.__index = WeakMap

function WeakMap.new()
	local weakMap = setmetatable({}, { __mode = "k" })
	return setmetatable({ _weakMap = weakMap }, WeakMap)
end

function WeakMap:get(key)
	return self._weakMap[key]
end

function WeakMap:set(key, value)
	self._weakMap[key] = value
	return self
end

function WeakMap:has(key): boolean
	return self._weakMap[key] ~= nil
end

return WeakMap