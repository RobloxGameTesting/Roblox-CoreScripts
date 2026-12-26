-- 4 of 4 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local exports = {}

local srcWorkspace = script.Parent.Parent.Parent
local rootWorkspace = srcWorkspace.Parent

local LuauPolyfill = require(rootWorkspace.LuauPolyfill)
local Array = LuauPolyfill.Array
local Map = LuauPolyfill.Map
local Object = require(srcWorkspace.luaUtils.Object)
local instanceof = LuauPolyfill.instanceof

local NULL = require(script.Parent.Parent.globals.null).NULL

local cloneDeepHelper

function exports.cloneDeep(val)
	return cloneDeepHelper(val)
end

local basicTypes = {
	LuauPolyfill.Error,
	LuauPolyfill.Map,
	LuauPolyfill.WeakMap,
	LuauPolyfill.Set,
}

function cloneDeepHelper(val, seen)
	if Array.isArray(val) then
		seen = seen or Map.new(nil)
		if seen:has(val) then
			return seen:get(val)
		end
		local copy = Array.slice(val, 1)
		seen:set(val, copy)
		Array.forEach(copy, function(child, key)
			copy[key] = cloneDeepHelper(child, seen)
		end)
		return copy
	end
	if typeof(val) == "table" and val ~= NULL and Array.every(basicTypes, function(basicType)
		return not instanceof(val, basicType)
	end) then
		seen = seen or Map.new(nil)
		if seen:has(val) then
			return seen:get(val)
		end

		local copy = Object.create(Object.getPrototypeOf(val))
		seen:set(val, copy)
		Array.forEach(Object.keys(val), function(key)
			copy[key] = cloneDeepHelper(val[key], seen)
		end)
		return copy
	end
	return val
end

return exports