local LuauPolyfill = require((nil).LuauPolyfill)
local Boolean = LuauPolyfill.Boolean

local Promise = require((nil).Promise)
local WithCancel = {}
local JestGlobals = require((nil).Dev.JestGlobals)
local expect = JestGlobals.expect
local memoize2 = require(script.Parent["memoize.js"]).memoize2
local function defaultAsyncIteratorReturn(value)
	return Promise.resolve():andThen(function()
		return { value = value, done = true }
	end)
end
local memoize2_2 = memoize2(function(a, b)
	return function(...)
		local args = { ... }
		return Reflect:apply(b, a, args)
	end
end)

local function getAsyncIteratorWithCancel(p, callback)
	return Proxy.new(p, {
		has = function(self, p, kind: string)
			if kind == "return" then
				return true
			end
			return Reflect:has(p, kind)
		end,
		get = function(self, p, kind: string, p2)
			local result = Reflect:get(p, kind, p2)
			if kind == "return" then
				local v = Boolean.toJSBoolean(result) and result or defaultAsyncIteratorReturn

				return function(p3)
					return Promise.resolve():andThen(function()
						local result = callback(p3):expect()
						return Reflect:apply(v, p, { result })
					end)
				end
			end
			if typeof(result) == "function" then
				return memoize2_2(p, result)
			end
			return result
		end,
	})
end
WithCancel.getAsyncIteratorWithCancel = getAsyncIteratorWithCancel

local function getAsyncIterableWithCancel(p, callback)
	return Proxy.new(p, {
		get = function(self, p, p2, p3)
			local result = Reflect:get(p, p2, p3)
			if Symbol.asyncIterator == p2 then
				return function()
					local result2 = Reflect:apply(result, p, {})
					return getAsyncIteratorWithCancel(result2, callback)
				end
			end
			if typeof(result) == "function" then
				return memoize2_2(p, result)
			end
			return result
		end,
	})
end
WithCancel.getAsyncIterableWithCancel = getAsyncIterableWithCancel
WithCancel.withCancel = getAsyncIterableWithCancel
return WithCancel