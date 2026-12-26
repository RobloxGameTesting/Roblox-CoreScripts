local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean

local Promise = require(Package.Promise)

local asyncMapValue
local iteratorResult

local MapAsyncIterator = {}

function MapAsyncIterator.mapAsyncIterator(object, callback, callback2)
	local fn
	local fn2
	if typeof(object["return"]) == "function" then
		fn = object["return"]
		fn2 = function(err)
			local function rethrow()
				return Promise.reject(err)
			end
			return fn(object)
				:andThen(rethrow, rethrow)
		end
	end

	local function mapResult(p)
		if Boolean.toJSBoolean(p.done) then
			return p
		end

		return (asyncMapValue(p.value, callback):andThen(iteratorResult, fn2))
	end

	local fn3

	if callback2 then
		fn3 = function(p)
			return asyncMapValue(p, callback2):andThen(iteratorResult, fn2)
		end
	end

	return {
		next = function(self)
			return object:next():andThen(mapResult, fn3)
		end,

		["return"] = function(_)
			if Boolean.toJSBoolean(fn) then
				return (fn(object)
					:andThen(mapResult, fn3))
			end
			return (Promise.resolve({ value = nil, done = true }))
		end,
		throw = function(_, err)
			if typeof(object.throw) == "function" then
				return object.throw(object, err):andThen(mapResult, fn3)
			end

			return Promise.reject(err):catch(fn2)
		end,
	}
end

function asyncMapValue(p, callback)
	return Promise.new(function(resolve)
		return resolve(callback(p))
	end)
end

function iteratorResult(value)
	return { value = value, done = false }
end
return MapAsyncIterator