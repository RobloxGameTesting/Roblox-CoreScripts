-- 8 of 8 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent.Parent
local rootWorkspace = srcWorkspace.Parent

local LuauPolyfill = require(rootWorkspace.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean

local Promise = require(rootWorkspace.Promise)

local exports = {}

local ObservableModule = require(script.Parent.Observable)
local Observable = ObservableModule.Observable

function exports.asyncMap(observable, mapFn, catchFn)
	return Observable.new(function(observer)
		local handler

		local next, error_, complete = observer.next, observer.error, observer.complete
		local activeCallbackCount = 0
		local completed = false

		local promiseQueue = {
			andThen = function(self, callback)
				return Promise.new(function(resolve)
					return resolve(callback())
				end)
			end,
		}

		local function makeCallback(examiner, delegate) -- 2 equivalent calls inferred from this helper
			if Boolean.toJSBoolean(examiner) then
				return function(_self, arg)
					activeCallbackCount += 1
					local function both()
						return examiner(arg)
					end
					promiseQueue = promiseQueue:andThen(
						function()
							return Promise.delay(0)
						end
					)
						:andThen(both, both)
						:andThen(function(result)
							activeCallbackCount -= 1
							if Boolean.toJSBoolean(next) then
								next(observer, result)
							end
							if Boolean.toJSBoolean(completed) then
								handler.complete()
							end
						end, function(message)
							activeCallbackCount -= 1
							error(message)
						end)
						:catch(function(caught)
							if Boolean.toJSBoolean(error_) then
								return error_(observer, caught)
							end
						end)
				end
			end
			return function(_self, arg)
				if Boolean.toJSBoolean(delegate) then
					delegate(observer, arg)
				end
			end
		end

		handler = {
			next = makeCallback(mapFn, next), -- inferred equivalent call
			error = makeCallback(catchFn, error_), -- inferred equivalent call
			complete = function()
				completed = true
				if not Boolean.toJSBoolean(activeCallbackCount) and Boolean.toJSBoolean(complete) then
					complete(observer)
				end
			end,
		}

		local sub = observable:subscribe(handler)
		return function()
			return sub:unsubscribe()
		end
	end)
end

return exports