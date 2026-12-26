-- 2 of 3 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local LuauPolyfill = require(parent3.LuauPolyfill)
local Array = LuauPolyfill.Array

local PromiseOrValue = require(parent.PromiseOrValue)

local isPromise = require(parent.isPromise).isPromise

local function promiseReduce(values, callback, initialValue)
	return Array.reduce(values, function(previous, value)
		if isPromise(previous) then
			return previous:andThen(function(p)
				return callback(p, value)
			end)
		end
		return callback(previous, value)
	end, initialValue)
end

return { promiseReduce = promiseReduce }