-- 3 of 4 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local Promise = require(parent3.Promise)
local LuauPolyfill = require(parent3.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object

local ObjMap = require(script.Parent.ObjMap)

local function promiseForObject(object)
	local keys = Object.keys(object)
	local valuesAndPromises = Array.map(keys, function(name)
		local value = object[name]
		if Promise.is(value) then
			return value
		end
		return Promise.resolve(value)
	end)

	return Promise.all(valuesAndPromises):andThen(function(p)
		return Array.reduce(p, function(resolvedObject, value, key)
			resolvedObject[keys[key]] = value
			return resolvedObject
		end, {})
	end)
end

return { promiseForObject = promiseForObject }