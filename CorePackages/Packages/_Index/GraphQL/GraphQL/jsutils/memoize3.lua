-- 2 of 3 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local LuauPolyfill = require(parent3.LuauPolyfill)

local NULL = {}

local function replaceNil(value) -- 4 equivalent calls inferred from this helper
	if value == nil then
		return NULL
	end
	return value
end

local function newWeakMap() -- 3 equivalent calls inferred from this helper
	return setmetatable({}, { __mode = "kv" })
end

local function memoize3(fn)
	local cache0

	return function(a1, a2, a3)
		local key1 = replaceNil(a1) -- inferred equivalent call
		local key2 = replaceNil(a2) -- inferred equivalent call
		local key3 = replaceNil(a3) -- inferred equivalent call
		if not cache0 then
			cache0 = newWeakMap() -- inferred equivalent call
		end
		local cache1 = cache0[key1]
		local cache2

		if cache1 then
			cache2 = cache1[key2]

			if cache2 then
				local cachedValue = cache2[key3]

				if cachedValue ~= nil then
					if cachedValue == NULL then
						return nil
					end
					return cachedValue
				end
			end
		else
			cache1 = newWeakMap() -- inferred equivalent call

			cache0[key1] = cache1
		end
		if not cache2 then
			cache2 = newWeakMap() -- inferred equivalent call
			cache1[key2] = cache2
		end

		local newValue = fn(a1, a2, a3)

		cache2[key3] = replaceNil(newValue) -- inferred equivalent call

		return newValue
	end
end

return { memoize3 = memoize3 }