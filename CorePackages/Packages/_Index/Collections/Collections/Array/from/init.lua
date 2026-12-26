-- 2 of 2 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local Array = script.Parent
local Collections = Array.Parent
local Packages = Collections.Parent
local Set = require(Collections.Set)
local Map = require(Collections.Map.Map)
local isArray = require(Array.isArray)
local instanceof = require(Packages.InstanceOf)
local types = require(Packages.ES7Types)

local fromString = require(script.fromString)
local fromSet = require(script.fromSet)
local fromMap = require(script.fromMap)
local fromArray = require(script.fromArray)

return function(value, mapFn, thisArg)
	if value == nil then
		error("cannot create array from a nil value")
	end
	local valueType = typeof(value)

	if valueType == "table" and isArray(value) then
		return (fromArray(value, mapFn, thisArg))
	elseif instanceof(value, Set) then
		return (fromSet(value, mapFn, thisArg))
	elseif instanceof(value, Map) then
		return (fromMap(value, mapFn, thisArg))
	elseif valueType == "string" then
		return (fromString(value, mapFn, thisArg))
	end
	return {}
end